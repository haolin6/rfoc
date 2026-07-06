function Results = run_src_doppler_scale_sweep_diagnostic(mc_runs)
% RUN_SRC_DOPPLER_SCALE_SWEEP_DIAGNOSTIC Sweep oracle Doppler-only R inflation.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
repo_root = fileparts(script_dir);
addpath(repo_root);

doppler_scales = [1, 2, 4, 9, 16, 25, 49, 81];
scene_opts = struct();
scene_opts.use_loaded_map = true;
scene_opts.num_load = 50;
scene_opts.measurement_scenario = 'outlier_only';
scene_opts.outlier_model = 'variance_burst';
scene_opts.outlier_sigma_scale = 3.0;
scene_opts.outlier_mean_shift = [0; 0];

reference_scene = build_src_scene_15d(1, scene_opts);
scene_opts.loaded_landmarks = reference_scene.landmark_map.centers;
scene_opts.loaded_landmark_selection = reference_scene.landmark_map.selection;
reference_scene = build_src_scene_15d(1, scene_opts);

AlgDefs = build_doppler_scale_algorithms(doppler_scales);
Acc = repmat(init_accumulator(reference_scene.N), 1, numel(AlgDefs));
phase_masks = reference_scene.measurement.phase_masks_full;

fprintf('SRC Doppler-only oracle scale sweep: %d algorithms x %d MC runs.\n', ...
    numel(AlgDefs), mc_runs);
for run_idx = 1:mc_runs
    Scene = build_src_scene_15d(run_idx, scene_opts);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    fprintf('  MC run %d/%d\n', run_idx, mc_runs);
    for alg_idx = 1:numel(AlgDefs)
        FilterCfg = build_src_filter_cfg_15d(AlgDefs(alg_idx).filter_def, LandmarkHistory.full);
        try
            [Estimates, ~] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
            Acc(alg_idx) = collect_run(Acc(alg_idx), Scene, Estimates);
        catch ME
            Acc(alg_idx).failed_runs = Acc(alg_idx).failed_runs + 1;
            if numel(Acc(alg_idx).failure_messages) < 5
                Acc(alg_idx).failure_messages{end + 1} = ...
                    sprintf('run %d: %s', run_idx, ME.message); %#ok<AGROW>
            end
            fprintf('    %s failed on run %d: %s\n', AlgDefs(alg_idx).label, run_idx, ME.message);
        end
    end
end

Metrics = finalize_metrics(Acc, AlgDefs, phase_masks);
Decision = build_decision(Metrics);

Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.mc_runs = mc_runs;
Results.doppler_scales = doppler_scales;
Results.algorithms = AlgDefs;
Results.metrics = Metrics;
Results.decision = Decision;
Results.time_vector = reference_scene.time_vector;
Results.phase_masks_full = phase_masks;
Results.scene_summary = struct( ...
    'measurement_scenario', scene_opts.measurement_scenario, ...
    'outlier_model', scene_opts.outlier_model, ...
    'outlier_sigma_scale', scene_opts.outlier_sigma_scale, ...
    'outlier_mean_shift', scene_opts.outlier_mean_shift, ...
    'loaded_matching_areas', size(reference_scene.landmark_map.centers, 2));

mat_file = fullfile(script_dir, 'src_doppler_scale_sweep_results.mat');
png_file = fullfile(script_dir, 'src_doppler_scale_sweep.png');
md_file = fullfile(script_dir, 'src_doppler_scale_sweep_summary.md');

save(mat_file, 'Results');
plot_sweep(Results, png_file);
write_summary(md_file, Results, png_file, mat_file);
Entry = archive_experiment(md_file, png_file, mat_file, Results);
Results.archive_entry = Entry;
save(mat_file, 'Results');

fprintf('\nSaved: %s\n', mat_file);
fprintf('Saved: %s\n', png_file);
fprintf('Saved: %s\n', md_file);
if ~isempty(Entry)
    fprintf('Archived: %s\n', Entry.entry_dir);
end
end

function AlgDefs = build_doppler_scale_algorithms(doppler_scales)
Candidates = get_candidate_filter_registry_15d();
ckf = Candidates(strcmp({Candidates.id}, 'ckf_15d'));
if isempty(ckf)
    error('run_src_doppler_scale_sweep_diagnostic:MissingCKF', 'Cannot find ckf_15d.');
end
ckf = ckf(1);
AlgDefs = repmat(make_alg_def(ckf, 'CKF', NaN), 1, 0);
AlgDefs(end + 1) = make_alg_def(ckf, 'CKF', NaN);
for i = 1:numel(doppler_scales)
    s = doppler_scales(i);
    FilterDef = ckf;
    FilterDef.id = sprintf('ckf_doppler_scale_%s', scale_key(s));
    FilterDef.display_name = sprintf('Doppler-only R x%.4g', s);
    FilterDef.execution_key = FilterDef.id;
    FilterDef.port_note = 'Oracle known outlier window: only inflate Doppler covariance.';
    FilterDef.overrides.ckf.use_known_sigma_scale = true;
    FilterDef.overrides.ckf.known_sigma_channel_mask = [false; true];
    FilterDef.overrides.ckf.known_sigma_cov_scale_override = s;
    AlgDefs(end + 1) = make_alg_def(FilterDef, FilterDef.display_name, s); %#ok<AGROW>
end
end

function key = scale_key(scale_value)
key = strrep(sprintf('%.4g', scale_value), '.', 'p');
end

function Alg = make_alg_def(filter_def, label, doppler_scale)
Alg = struct();
Alg.id = matlab.lang.makeValidName(lower(strrep(label, ' ', '_')));
Alg.label = label;
Alg.doppler_scale = doppler_scale;
Alg.filter_def = filter_def;
end

function Acc = init_accumulator(N)
Acc = struct();
Acc.valid_runs = 0;
Acc.failed_runs = 0;
Acc.failure_messages = {};
Acc.sse_pos_curve = zeros(1, N);
Acc.sse_vel_curve = zeros(1, N);
end

function Acc = collect_run(Acc, Scene, Estimates)
Acc.valid_runs = Acc.valid_runs + 1;
pos_err = Estimates.pos - Scene.truth.p;
vel_err = Estimates.vel - Scene.truth.v;
Acc.sse_pos_curve = Acc.sse_pos_curve + sum(pos_err.^2, 1);
Acc.sse_vel_curve = Acc.sse_vel_curve + sum(vel_err.^2, 1);
end

function Metrics = finalize_metrics(Acc, AlgDefs, phase_masks)
Metrics = repmat(empty_metric(), 1, numel(AlgDefs));
for i = 1:numel(AlgDefs)
    M = empty_metric();
    M.id = AlgDefs(i).id;
    M.label = AlgDefs(i).label;
    M.doppler_scale = AlgDefs(i).doppler_scale;
    M.valid_runs = Acc(i).valid_runs;
    M.failed_runs = Acc(i).failed_runs;
    M.failure_messages = Acc(i).failure_messages;
    if Acc(i).valid_runs > 0
        pos_curve = Acc(i).sse_pos_curve / Acc(i).valid_runs;
        vel_curve = Acc(i).sse_vel_curve / Acc(i).valid_runs;
        M.whole_pos_rmse = sqrt(mean(pos_curve));
        M.whole_vel_rmse = sqrt(mean(vel_curve));
        M.phase.clean.pos_rmse = phase_rmse(pos_curve, get_phase_mask(phase_masks, 'clean', numel(pos_curve)));
        M.phase.outlier.pos_rmse = phase_rmse(pos_curve, get_phase_mask(phase_masks, 'outlier', numel(pos_curve)));
        M.phase.recovery.pos_rmse = phase_rmse(pos_curve, get_phase_mask(phase_masks, 'recovery', numel(pos_curve)));
        M.phase.clean.vel_rmse = phase_rmse(vel_curve, get_phase_mask(phase_masks, 'clean', numel(vel_curve)));
        M.phase.outlier.vel_rmse = phase_rmse(vel_curve, get_phase_mask(phase_masks, 'outlier', numel(vel_curve)));
        M.phase.recovery.vel_rmse = phase_rmse(vel_curve, get_phase_mask(phase_masks, 'recovery', numel(vel_curve)));
    end
    Metrics(i) = M;
end
end

function M = empty_metric()
phase = struct( ...
    'clean', struct('pos_rmse', NaN, 'vel_rmse', NaN), ...
    'outlier', struct('pos_rmse', NaN, 'vel_rmse', NaN), ...
    'recovery', struct('pos_rmse', NaN, 'vel_rmse', NaN));
M = struct('id', '', 'label', '', 'doppler_scale', NaN, ...
    'valid_runs', 0, 'failed_runs', 0, 'failure_messages', {{}}, ...
    'whole_pos_rmse', NaN, 'whole_vel_rmse', NaN, 'phase', phase);
end

function Decision = build_decision(Metrics)
ckf_rmse = Metrics(1).phase.outlier.pos_rmse;
scale_metrics = Metrics(2:end);
deltas = arrayfun(@(m) m.phase.outlier.pos_rmse - ckf_rmse, scale_metrics);
[best_delta, best_rel_idx] = min(deltas);
best_metric = scale_metrics(best_rel_idx);
Decision = struct();
Decision.ckf_outlier_pos_rmse = ckf_rmse;
Decision.best_scale = best_metric.doppler_scale;
Decision.best_label = best_metric.label;
Decision.best_outlier_pos_rmse = best_metric.phase.outlier.pos_rmse;
Decision.best_delta_vs_ckf = best_delta;
Decision.deltas_vs_ckf = deltas;
if best_delta < 0
    Decision.interpretation = sprintf('Doppler-only窗口软降权存在小幅收益：最佳为%s，相对CKF outlier位置RMSE改善%.6g m。', ...
        best_metric.label, -best_delta);
else
    Decision.interpretation = sprintf('Doppler-only窗口软降权未稳定优于CKF：最佳为%s，相对CKF仍差%.6g m。', ...
        best_metric.label, best_delta);
end
end

function plot_sweep(Results, png_file)
Metrics = Results.metrics;
scale_metrics = Metrics(2:end);
scales = arrayfun(@(m) m.doppler_scale, scale_metrics);
outlier_rmse = arrayfun(@(m) m.phase.outlier.pos_rmse, scale_metrics);
recovery_rmse = arrayfun(@(m) m.phase.recovery.pos_rmse, scale_metrics);
ckf_outlier = Metrics(1).phase.outlier.pos_rmse;
ckf_recovery = Metrics(1).phase.recovery.pos_rmse;

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1150, 520]);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('SRC Doppler-only oracle R scale sweep (%d MC runs)', Results.mc_runs), ...
    'Interpreter', 'none');

nexttile(tl, 1);
semilogx(scales, outlier_rmse, '-o', 'LineWidth', 1.5);
hold on;
yline(ckf_outlier, 'k--', 'CKF');
grid on;
xlabel('Doppler covariance multiplier in outlier window');
ylabel('outlier position RMSE / m');

nexttile(tl, 2);
semilogx(scales, outlier_rmse - ckf_outlier, '-o', 'LineWidth', 1.5, ...
    'DisplayName', 'outlier delta');
hold on;
semilogx(scales, recovery_rmse - ckf_recovery, '-s', 'LineWidth', 1.5, ...
    'DisplayName', 'recovery delta');
yline(0, 'k--');
grid on;
xlabel('Doppler covariance multiplier in outlier window');
ylabel('delta vs CKF / m');
legend('Location', 'best', 'Interpreter', 'none');

saveas(fig, png_file);
close(fig);
end

function write_summary(md_file, Results, png_file, mat_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('run_src_doppler_scale_sweep_diagnostic:OpenFailed', 'Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC Doppler-only窗口R倍率扫描\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- MC次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：`outlier_only` + `variance_burst`，粗差窗口真实量测噪声标准差为名义3倍，均值偏置为0。\n');
fprintf(fid, '- 扫描：只在已知粗差窗口内放大Doppler通道量测协方差，range通道保持名义R。\n');
fprintf(fid, '- MAT数据：`%s`\n\n', file_name_only(mat_file));
fprintf(fid, '![doppler scale sweep](%s)\n\n', file_name_only(png_file));

fprintf(fid, '## 结论\n\n');
fprintf(fid, '- %s\n', Results.decision.interpretation);
fprintf(fid, '- CKF outlier位置RMSE为 `%.6g m`；最佳倍率 `%g` 的outlier位置RMSE为 `%.6g m`。\n\n', ...
    Results.decision.ckf_outlier_pos_rmse, Results.decision.best_scale, ...
    Results.decision.best_outlier_pos_rmse);

fprintf(fid, '## 扫描表\n\n');
fprintf(fid, '| 算法 | Doppler R倍率 | outlier pos RMSE | delta vs CKF | recovery pos RMSE | recovery delta | outlier vel RMSE |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|\n');
ckf_out = Results.metrics(1).phase.outlier.pos_rmse;
ckf_rec = Results.metrics(1).phase.recovery.pos_rmse;
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        M.label, M.doppler_scale, M.phase.outlier.pos_rmse, ...
        M.phase.outlier.pos_rmse - ckf_out, M.phase.recovery.pos_rmse, ...
        M.phase.recovery.pos_rmse - ckf_rec, M.phase.outlier.vel_rmse);
end
end

function Entry = archive_experiment(md_file, png_file, mat_file, Results)
Entry = [];
if isempty(which('utils.record_experiment_entry'))
    warning('run_src_doppler_scale_sweep_diagnostic:NoArchiveHelper', ...
        'Cannot find utils.record_experiment_entry; skip experiment archive.');
    return;
end
note_lines = { ...
    '实验目的：在EXP-173发现Doppler-only known9R略优后，扫描Doppler通道窗口R倍率，判断9R是否只是偶然参数。', ...
    '改动内容：range通道保持名义R，只在已知三sigma粗差窗口内把Doppler协方差放大到1/2/4/9/16/25/49/81倍。', ...
    sprintf('结果结论：%s', Results.decision.interpretation), ...
    sprintf('最佳倍率为%.6g，outlier位置RMSE为%.6g m，相对CKF差值为%.6g m。', ...
        Results.decision.best_scale, Results.decision.best_outlier_pos_rmse, ...
        Results.decision.best_delta_vs_ckf), ...
    '推理链影响：若中等Doppler软降权稳定优于双通道9R和skip，则下一步应做Doppler通道软门控，而不是窗口级统一降权。', ...
    '下一步：把Doppler-only软降权改成由innovation触发的非oracle门控。'};
Entry = utils.record_experiment_entry( ...
    'SRC Doppler-only窗口R倍率扫描', ...
    'SRC/run_src_doppler_scale_sweep_diagnostic.m', ...
    note_lines, ...
    {md_file, png_file, mat_file});
end

function value = phase_rmse(mean_sq_curve, mask)
if any(mask)
    value = sqrt(mean(mean_sq_curve(mask)));
else
    value = NaN;
end
end

function mask = get_phase_mask(phase_masks, field_name, n)
if isfield(phase_masks, field_name)
    mask = logical(phase_masks.(field_name));
else
    mask = false(1, n);
end
mask = mask(:)';
if numel(mask) ~= n
    mask = false(1, n);
end
end

function name = file_name_only(path_value)
[~, base, ext] = fileparts(path_value);
name = [base, ext];
end
