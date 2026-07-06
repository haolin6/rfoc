function Results = run_src_channel_information_diagnostic(mc_runs)
% RUN_SRC_CHANNEL_INFORMATION_DIAGNOSTIC Diagnose why the 3-sigma window still helps.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
repo_root = fileparts(script_dir);
addpath(repo_root);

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

AlgDefs = build_channel_algorithm_defs();
N = reference_scene.N;
phase_masks = reference_scene.measurement.phase_masks_full;
sar_phase_masks = reference_scene.measurement.phase_masks_update;
Acc = repmat(init_accumulator(N), 1, numel(AlgDefs));

fprintf('SRC channel-information diagnostic: %d algorithms x %d MC runs.\n', ...
    numel(AlgDefs), mc_runs);
for run_idx = 1:mc_runs
    SceneBase = build_src_scene_15d(run_idx, scene_opts);
    LandmarkHistory = precompute_fixed_landmark_history(SceneBase);
    fprintf('  MC run %d/%d\n', run_idx, mc_runs);
    for alg_idx = 1:numel(AlgDefs)
        Alg = AlgDefs(alg_idx);
        Scene = SceneBase;
        if Alg.oracle_skip_window
            Scene = apply_oracle_skip_window(Scene);
        end
        FilterCfg = build_src_filter_cfg_15d(Alg.filter_def, LandmarkHistory.full);
        try
            [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
            Acc(alg_idx) = collect_run(Acc(alg_idx), SceneBase, Estimates, Diag, phase_masks);
        catch ME
            Acc(alg_idx).failed_runs = Acc(alg_idx).failed_runs + 1;
            if numel(Acc(alg_idx).failure_messages) < 5
                Acc(alg_idx).failure_messages{end + 1} = ...
                    sprintf('run %d: %s', run_idx, ME.message); %#ok<AGROW>
            end
            fprintf('    %s failed on run %d: %s\n', Alg.label, run_idx, ME.message);
        end
    end
end

Metrics = finalize_metrics(Acc, AlgDefs, phase_masks);
Decision = build_decision(Metrics, AlgDefs);

Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.mc_runs = mc_runs;
Results.algorithms = AlgDefs;
Results.metrics = Metrics;
Results.decision = Decision;
Results.time_vector = reference_scene.time_vector;
Results.phase_masks_full = phase_masks;
Results.sar_phase_masks = sar_phase_masks;
Results.scene_summary = struct( ...
    'measurement_scenario', scene_opts.measurement_scenario, ...
    'outlier_model', scene_opts.outlier_model, ...
    'outlier_sigma_scale', scene_opts.outlier_sigma_scale, ...
    'outlier_mean_shift', scene_opts.outlier_mean_shift, ...
    'loaded_matching_areas', size(reference_scene.landmark_map.centers, 2), ...
    'match_area_selection', reference_scene.landmark_map.selection);

mat_file = fullfile(script_dir, 'src_channel_information_diagnostic_results.mat');
png_file = fullfile(script_dir, 'src_channel_information_diagnostic.png');
md_file = fullfile(script_dir, 'src_channel_information_summary.md');

save(mat_file, 'Results');
plot_channel_information(Results, png_file);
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

function AlgDefs = build_channel_algorithm_defs()
Candidates = get_candidate_filter_registry_15d();
ckf = Candidates(strcmp({Candidates.id}, 'ckf_15d'));
if isempty(ckf)
    error('run_src_channel_information_diagnostic:MissingCKF', 'Cannot find ckf_15d.');
end
ckf = ckf(1);

AlgDefs = repmat(make_alg_def(ckf, '', false), 1, 0);
AlgDefs(end + 1) = make_alg_def(ckf, 'CKF', false);
AlgDefs(end + 1) = make_alg_def(make_known_filter(ckf, [true; true], NaN, ...
    'known9R both'), 'known9R both', false);
AlgDefs(end + 1) = make_alg_def(make_known_filter(ckf, [true; false], NaN, ...
    'known9R range-only'), 'known9R range-only', false);
AlgDefs(end + 1) = make_alg_def(make_known_filter(ckf, [false; true], NaN, ...
    'known9R Doppler-only'), 'known9R Doppler-only', false);
AlgDefs(end + 1) = make_alg_def(make_known_filter(ckf, [true; false], 1e6, ...
    'mute range in window'), 'mute range in window', false);
AlgDefs(end + 1) = make_alg_def(make_known_filter(ckf, [false; true], 1e6, ...
    'mute Doppler in window'), 'mute Doppler in window', false);
AlgDefs(end + 1) = make_alg_def(ckf, 'skip whole window', true);
end

function FilterDef = make_known_filter(ckf, channel_mask, scale_override, display_name)
FilterDef = ckf;
FilterDef.id = matlab.lang.makeValidName(lower(strrep(display_name, ' ', '_')));
FilterDef.display_name = display_name;
FilterDef.execution_key = FilterDef.id;
FilterDef.port_note = 'Oracle known outlier window with channel-specific covariance inflation.';
FilterDef.overrides.ckf.use_known_sigma_scale = true;
FilterDef.overrides.ckf.known_sigma_channel_mask = logical(channel_mask(:));
if isfinite(scale_override)
    FilterDef.overrides.ckf.known_sigma_cov_scale_override = scale_override;
end
end

function Alg = make_alg_def(filter_def, label, oracle_skip_window)
Alg = struct();
Alg.id = matlab.lang.makeValidName(lower(strrep(label, ' ', '_')));
Alg.label = label;
Alg.display_name = label;
Alg.filter_def = filter_def;
Alg.oracle_skip_window = logical(oracle_skip_window);
end

function Scene = apply_oracle_skip_window(Scene)
if ~isfield(Scene.measurement, 'outlier_mask_update') || isempty(Scene.measurement.outlier_mask_update)
    return;
end
skip_idx = Scene.sar_frame_indices(logical(Scene.measurement.outlier_mask_update));
Scene.sar_frame_mask(skip_idx) = false;
if isfield(Scene.measurement, 'outage_mask_update')
    Scene.measurement.outage_mask_update(logical(Scene.measurement.outlier_mask_update)) = true;
end
if isfield(Scene.measurement, 'outage_mask_full')
    Scene.measurement.outage_mask_full(skip_idx) = true;
end
end

function Acc = init_accumulator(N)
Acc = struct();
Acc.valid_runs = 0;
Acc.failed_runs = 0;
Acc.failure_messages = {};
Acc.sse_pos_curve = zeros(1, N);
Acc.sse_vel_curve = zeros(1, N);
Acc.phase = init_phase_accumulator();
end

function Phase = init_phase_accumulator()
phase_names = phase_name_list();
for i = 1:numel(phase_names)
    name = phase_names{i};
    Phase.(name) = struct();
    Phase.(name).update_count = 0;
    Phase.(name).prior_post_count = 0;
    Phase.(name).measurement_error_sq = zeros(2, 1);
    Phase.(name).prediction_error_sq = zeros(2, 1);
    Phase.(name).innovation_sq = zeros(2, 1);
    Phase.(name).k_pos_range_sum = 0;
    Phase.(name).k_vel_range_sum = 0;
    Phase.(name).k_pos_doppler_sum = 0;
    Phase.(name).k_vel_doppler_sum = 0;
    Phase.(name).actual_update_benefit_sum = 0;
    Phase.(name).linear_update_benefit_sum = 0;
    Phase.(name).range_channel_benefit_sum = 0;
    Phase.(name).doppler_channel_benefit_sum = 0;
    Phase.(name).range_update_norm_sum = 0;
    Phase.(name).doppler_update_norm_sum = 0;
end
end

function Acc = collect_run(Acc, Scene, Estimates, Diag, phase_masks)
Acc.valid_runs = Acc.valid_runs + 1;
pos_err = Estimates.pos - Scene.truth.p;
vel_err = Estimates.vel - Scene.truth.v;
Acc.sse_pos_curve = Acc.sse_pos_curve + sum(pos_err.^2, 1);
Acc.sse_vel_curve = Acc.sse_vel_curve + sum(vel_err.^2, 1);

phase_names = phase_name_list();
for p = 1:numel(phase_names)
    phase = phase_names{p};
    mask = get_phase_mask(phase_masks, phase, Scene.N);
    update_mask = mask & Scene.sar_frame_mask(:)';
    idx_list = find(update_mask);
    for idx = idx_list
        z = Diag.measurement_history(:, idx);
        z_true = Diag.true_measurement_history(:, idx);
        innov = Diag.innovation_history(:, idx);
        if all(isfinite(z)) && all(isfinite(z_true)) && all(isfinite(innov))
            meas_err = z - z_true;
            pred_err = innov - meas_err;
            Acc.phase.(phase).measurement_error_sq = Acc.phase.(phase).measurement_error_sq + meas_err.^2;
            Acc.phase.(phase).prediction_error_sq = Acc.phase.(phase).prediction_error_sq + pred_err.^2;
            Acc.phase.(phase).innovation_sq = Acc.phase.(phase).innovation_sq + innov.^2;
            Acc.phase.(phase).update_count = Acc.phase.(phase).update_count + 1;
        end

        prior_p = Diag.prior_pos_history(:, idx);
        post_p = Estimates.pos(:, idx);
        true_p = Scene.truth.p(:, idx);
        if all(isfinite(prior_p)) && all(isfinite(post_p)) && all(isfinite(true_p))
            prior_err = prior_p - true_p;
            post_err = post_p - true_p;
            prior_sse = sum(prior_err.^2);
            Acc.phase.(phase).actual_update_benefit_sum = ...
                Acc.phase.(phase).actual_update_benefit_sum + prior_sse - sum(post_err.^2);
            Acc.phase.(phase).prior_post_count = Acc.phase.(phase).prior_post_count + 1;

            if isfield(Diag, 'K_history') && all(isfinite(innov))
                K = Diag.K_history(:, :, idx);
                if isequal(size(K), [15, 2]) && all(isfinite(K(:)))
                    dx_range = K(1:3, 1) * innov(1);
                    dx_doppler = K(1:3, 2) * innov(2);
                    dx_both = dx_range + dx_doppler;
                    Acc.phase.(phase).linear_update_benefit_sum = ...
                        Acc.phase.(phase).linear_update_benefit_sum + prior_sse - sum((prior_err + dx_both).^2);
                    Acc.phase.(phase).range_channel_benefit_sum = ...
                        Acc.phase.(phase).range_channel_benefit_sum + prior_sse - sum((prior_err + dx_range).^2);
                    Acc.phase.(phase).doppler_channel_benefit_sum = ...
                        Acc.phase.(phase).doppler_channel_benefit_sum + prior_sse - sum((prior_err + dx_doppler).^2);
                    Acc.phase.(phase).range_update_norm_sum = Acc.phase.(phase).range_update_norm_sum + norm(dx_range);
                    Acc.phase.(phase).doppler_update_norm_sum = Acc.phase.(phase).doppler_update_norm_sum + norm(dx_doppler);
                end
            end
        end

        if isfield(Diag, 'K_history')
            K = Diag.K_history(:, :, idx);
            if isequal(size(K), [15, 2]) && all(isfinite(K(:)))
                Acc.phase.(phase).k_pos_range_sum = Acc.phase.(phase).k_pos_range_sum + norm(K(1:3, 1));
                Acc.phase.(phase).k_vel_range_sum = Acc.phase.(phase).k_vel_range_sum + norm(K(4:6, 1));
                Acc.phase.(phase).k_pos_doppler_sum = Acc.phase.(phase).k_pos_doppler_sum + norm(K(1:3, 2));
                Acc.phase.(phase).k_vel_doppler_sum = Acc.phase.(phase).k_vel_doppler_sum + norm(K(4:6, 2));
            end
        end
    end
end
end

function Metrics = finalize_metrics(Acc, AlgDefs, phase_masks)
phase_names = phase_name_list();
Metrics = repmat(empty_metric(), 1, numel(AlgDefs));
for i = 1:numel(AlgDefs)
    M = empty_metric();
    M.id = AlgDefs(i).id;
    M.label = AlgDefs(i).label;
    M.valid_runs = Acc(i).valid_runs;
    M.failed_runs = Acc(i).failed_runs;
    M.failure_messages = Acc(i).failure_messages;
    M.phase = struct();
    if Acc(i).valid_runs == 0
        M.whole_pos_rmse = NaN;
        M.whole_vel_rmse = NaN;
        for p = 1:numel(phase_names)
            M.phase.(phase_names{p}) = empty_phase_metric();
        end
        Metrics(i) = M;
        continue;
    end

    pos_curve = Acc(i).sse_pos_curve / Acc(i).valid_runs;
    vel_curve = Acc(i).sse_vel_curve / Acc(i).valid_runs;
    M.whole_pos_rmse = sqrt(mean(pos_curve));
    M.whole_vel_rmse = sqrt(mean(vel_curve));
    for p = 1:numel(phase_names)
        phase = phase_names{p};
        mask = get_phase_mask(phase_masks, phase, numel(pos_curve));
        P = Acc(i).phase.(phase);
        PM = empty_phase_metric();
        PM.pos_rmse = phase_rmse(pos_curve, mask);
        PM.vel_rmse = phase_rmse(vel_curve, mask);
        if P.update_count > 0
            PM.measurement_error_rms = sqrt(P.measurement_error_sq / P.update_count);
            PM.prediction_error_rms = sqrt(P.prediction_error_sq / P.update_count);
            PM.innovation_rms = sqrt(P.innovation_sq / P.update_count);
            PM.k_pos_range = P.k_pos_range_sum / P.update_count;
            PM.k_vel_range = P.k_vel_range_sum / P.update_count;
            PM.k_pos_doppler = P.k_pos_doppler_sum / P.update_count;
            PM.k_vel_doppler = P.k_vel_doppler_sum / P.update_count;
        end
        if P.prior_post_count > 0
            PM.actual_update_benefit = P.actual_update_benefit_sum / P.prior_post_count;
            PM.linear_update_benefit = P.linear_update_benefit_sum / P.prior_post_count;
            PM.range_channel_benefit = P.range_channel_benefit_sum / P.prior_post_count;
            PM.doppler_channel_benefit = P.doppler_channel_benefit_sum / P.prior_post_count;
            PM.range_update_norm = P.range_update_norm_sum / P.prior_post_count;
            PM.doppler_update_norm = P.doppler_update_norm_sum / P.prior_post_count;
        end
        PM.update_count = P.update_count;
        PM.prior_post_count = P.prior_post_count;
        M.phase.(phase) = PM;
    end
    Metrics(i) = M;
end
end

function M = empty_metric()
M = struct();
M.id = '';
M.label = '';
M.valid_runs = 0;
M.failed_runs = 0;
M.failure_messages = {};
M.whole_pos_rmse = NaN;
M.whole_vel_rmse = NaN;
M.phase = struct();
end

function PM = empty_phase_metric()
PM = struct();
PM.pos_rmse = NaN;
PM.vel_rmse = NaN;
PM.measurement_error_rms = [NaN; NaN];
PM.prediction_error_rms = [NaN; NaN];
PM.innovation_rms = [NaN; NaN];
PM.k_pos_range = NaN;
PM.k_vel_range = NaN;
PM.k_pos_doppler = NaN;
PM.k_vel_doppler = NaN;
PM.actual_update_benefit = NaN;
PM.linear_update_benefit = NaN;
PM.range_channel_benefit = NaN;
PM.doppler_channel_benefit = NaN;
PM.range_update_norm = NaN;
PM.doppler_update_norm = NaN;
PM.update_count = 0;
PM.prior_post_count = 0;
end

function Decision = build_decision(Metrics, AlgDefs)
ckf = Metrics(1);
outlier_ckf = ckf.phase.outlier;
pos = arrayfun(@(m) m.phase.outlier.pos_rmse, Metrics);
delta = pos - pos(1);
[best_delta, best_idx] = min(delta(2:end));
best_idx = best_idx + 1;

range_benefit = outlier_ckf.range_channel_benefit;
doppler_benefit = outlier_ckf.doppler_channel_benefit;
if range_benefit >= doppler_benefit
    stronger_channel = 'range';
else
    stronger_channel = 'doppler';
end

Decision = struct();
Decision.outlier_pos_rmse = pos;
Decision.delta_vs_ckf = delta;
Decision.best_variant_label = AlgDefs(best_idx).label;
Decision.best_variant_delta = best_delta;
Decision.ckf_outlier_actual_update_benefit = outlier_ckf.actual_update_benefit;
Decision.ckf_outlier_range_channel_benefit = range_benefit;
Decision.ckf_outlier_doppler_channel_benefit = doppler_benefit;
Decision.stronger_channel = stronger_channel;
Decision.outlier_measurement_error_rms = outlier_ckf.measurement_error_rms;
Decision.outlier_prediction_error_rms = outlier_ckf.prediction_error_rms;
Decision.outlier_innovation_rms = outlier_ckf.innovation_rms;
if outlier_ckf.actual_update_benefit > 0
    Decision.interpretation = sprintf(['不支持简单丢弃3sigma窗口：CKF在outlier窗口每次SAR更新平均仍降低位置误差平方 %.6g m^2，' ...
        '说明窗口量测虽然变脏但仍含净约束。'], outlier_ckf.actual_update_benefit);
else
    Decision.interpretation = sprintf(['CKF在outlier窗口每次SAR更新平均增加位置误差平方 %.6g m^2，' ...
        '说明该窗口量测整体有害，需要继续看为什么9R仍未改善RMSE。'], -outlier_ckf.actual_update_benefit);
end
end

function plot_channel_information(Results, png_file)
Metrics = Results.metrics;
labels = {Results.algorithms.label};
pos_outlier = arrayfun(@(m) m.phase.outlier.pos_rmse, Metrics);
delta = pos_outlier - pos_outlier(1);
ckf_outlier = Metrics(1).phase.outlier;

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1450, 900]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('SRC channel information diagnostic (%d MC runs)', Results.mc_runs), ...
    'Interpreter', 'none');

nexttile(tl, 1);
bar(pos_outlier);
grid on;
ylabel('outlier position RMSE / m');
set(gca, 'XTick', 1:numel(labels), 'XTickLabel', labels, 'XTickLabelRotation', 25);

nexttile(tl, 2);
bar(delta);
yline(0, 'k--');
grid on;
ylabel('delta vs CKF / m');
set(gca, 'XTick', 1:numel(labels), 'XTickLabel', labels, 'XTickLabelRotation', 25);

nexttile(tl, 3);
data = [ckf_outlier.measurement_error_rms(:), ckf_outlier.prediction_error_rms(:), ...
    ckf_outlier.innovation_rms(:)];
bar(data);
grid on;
ylabel('channel RMS in outlier window');
set(gca, 'XTick', 1:2, 'XTickLabel', {'range', 'Doppler'});
legend({'measurement error', 'prediction/model error', 'innovation'}, ...
    'Location', 'best', 'Interpreter', 'none');

nexttile(tl, 4);
benefits = [ckf_outlier.actual_update_benefit, ckf_outlier.linear_update_benefit, ...
    ckf_outlier.range_channel_benefit, ckf_outlier.doppler_channel_benefit];
bar(benefits);
yline(0, 'k--');
grid on;
ylabel('mean position SSE reduction per update / m^2');
set(gca, 'XTick', 1:4, 'XTickLabel', {'actual', 'K*innov', 'range part', 'Doppler part'}, ...
    'XTickLabelRotation', 20);

saveas(fig, png_file);
close(fig);
end

function write_summary(md_file, Results, png_file, mat_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('run_src_channel_information_diagnostic:OpenFailed', 'Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC 3σ粗差窗口通道信息诊断\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- MC次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：`outlier_only` + `variance_burst`，粗差窗口真实量测噪声标准差为名义3倍，均值偏置为0。\n');
fprintf(fid, '- 对比：CKF、双通道known9R、range-only known9R、Doppler-only known9R、窗口内近似mute range、窗口内近似mute Doppler、整窗口skip。\n');
fprintf(fid, '- 机制量：量测误差 `z-z_true`、预测/模型误差 `z_true-z_pred`、innovation、Kalman gain分块、prior-to-post位置误差平方变化。\n');
fprintf(fid, '- MAT数据：`%s`\n\n', file_name_only(mat_file));
fprintf(fid, '![channel diagnostic](%s)\n\n', file_name_only(png_file));

fprintf(fid, '## 结论\n\n');
fprintf(fid, '- %s\n', Results.decision.interpretation);
fprintf(fid, '- outlier位置RMSE最佳非CKF变体为 `%s`，相对CKF差值 `%.6g m`；若该值为正，表示仍不如CKF。\n', ...
    Results.decision.best_variant_label, Results.decision.best_variant_delta);
fprintf(fid, '- CKF outlier窗口通道贡献近似：range通道平均位置误差平方变化 `%.6g m^2/update`，Doppler通道为 `%.6g m^2/update`；更强净修正通道为 `%s`。\n', ...
    Results.decision.ckf_outlier_range_channel_benefit, ...
    Results.decision.ckf_outlier_doppler_channel_benefit, ...
    Results.decision.stronger_channel);
fprintf(fid, '- CKF outlier窗口RMS：量测误差 `[%.6g, %.6g]`，预测/模型误差 `[%.6g, %.6g]`，innovation `[%.6g, %.6g]`，顺序为 `[range, Doppler]`。\n\n', ...
    Results.decision.outlier_measurement_error_rms(1), Results.decision.outlier_measurement_error_rms(2), ...
    Results.decision.outlier_prediction_error_rms(1), Results.decision.outlier_prediction_error_rms(2), ...
    Results.decision.outlier_innovation_rms(1), Results.decision.outlier_innovation_rms(2));

fprintf(fid, '## 算法对比表\n\n');
fprintf(fid, '| 算法 | outlier pos RMSE | delta vs CKF | recovery pos RMSE | outlier vel RMSE | Kpos-range | Kpos-Doppler | update benefit |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|\n');
ckf_rmse = Results.metrics(1).phase.outlier.pos_rmse;
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        M.label, M.phase.outlier.pos_rmse, M.phase.outlier.pos_rmse - ckf_rmse, ...
        M.phase.recovery.pos_rmse, M.phase.outlier.vel_rmse, ...
        M.phase.outlier.k_pos_range, M.phase.outlier.k_pos_doppler, ...
        M.phase.outlier.actual_update_benefit);
end

fprintf(fid, '\n## CKF通道机制表\n\n');
fprintf(fid, '| 阶段 | meas err range | meas err Doppler | pred err range | pred err Doppler | innovation range | innovation Doppler | actual benefit | range benefit | Doppler benefit |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
phase_names = phase_name_list();
for p = 1:numel(phase_names)
    phase = phase_names{p};
    P = Results.metrics(1).phase.(phase);
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        phase, P.measurement_error_rms(1), P.measurement_error_rms(2), ...
        P.prediction_error_rms(1), P.prediction_error_rms(2), ...
        P.innovation_rms(1), P.innovation_rms(2), ...
        P.actual_update_benefit, P.range_channel_benefit, P.doppler_channel_benefit);
end
end

function Entry = archive_experiment(md_file, png_file, mat_file, Results)
Entry = [];
if isempty(which('utils.record_experiment_entry'))
    warning('run_src_channel_information_diagnostic:NoArchiveHelper', ...
        'Cannot find utils.record_experiment_entry; skip experiment archive.');
    return;
end
note_lines = { ...
    '实验目的：继续排查三sigma方差突增窗口为什么known9R/skip-window不优于CKF，重点看range与Doppler通道是否仍提供净约束。', ...
    '改动内容：新增通道级known-sigma滤波配置，并在同一批SRC outlier_only variance_burst场景中比较双通道9R、range-only 9R、Doppler-only 9R、单通道近似mute和整窗口skip。', ...
    sprintf('结果结论：%s', Results.decision.interpretation), ...
    sprintf('最佳非CKF变体为%s，相对CKF outlier位置RMSE差值为%.6g m。', ...
        Results.decision.best_variant_label, Results.decision.best_variant_delta), ...
    sprintf('通道近似贡献：range %.6g m^2/update，Doppler %.6g m^2/update，较强净修正通道为%s。', ...
        Results.decision.ckf_outlier_range_channel_benefit, ...
        Results.decision.ckf_outlier_doppler_channel_benefit, ...
        Results.decision.stronger_channel), ...
    '推理链影响：若CKF在粗差窗口更新仍降低误差平方，则known9R无收益更应解释为窗口量测仍有净信息，而不是Q过小或真实IMU太干净。', ...
    '下一步：围绕较强净修正通道设计软门控，而不是整窗口统一放大R或跳过量测。'};
Entry = utils.record_experiment_entry( ...
    'SRC 3sigma粗差窗口通道信息诊断', ...
    'SRC/run_src_channel_information_diagnostic.m', ...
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

function names = phase_name_list()
names = {'clean', 'outlier', 'recovery'};
end

function name = file_name_only(path_value)
[~, base, ext] = fileparts(path_value);
name = [base, ext];
end
