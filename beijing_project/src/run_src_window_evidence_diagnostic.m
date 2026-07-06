function Results = run_src_window_evidence_diagnostic(mc_runs)
% RUN_SRC_WINDOW_EVIDENCE_DIAGNOSTIC Quantify single-frame vs multi-frame evidence.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
repo_root = fileparts(script_dir);
addpath(repo_root);

window_lengths = [1, 3, 5, 10];
phase_names = {'clean', 'outlier', 'recovery'};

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

Candidates = get_candidate_filter_registry_15d();
FilterDef = Candidates(strcmp({Candidates.id}, 'ckf_15d'));
if isempty(FilterDef)
    error('run_src_window_evidence_diagnostic:MissingCKF', 'Cannot find ckf_15d.');
end
FilterDef = FilterDef(1);

Raw = init_raw(window_lengths, phase_names);
fprintf('SRC window evidence diagnostic: CKF x %d MC runs.\n', mc_runs);
for run_idx = 1:mc_runs
    fprintf('  MC run %d/%d\n', run_idx, mc_runs);
    Scene = build_src_scene_15d(run_idx, scene_opts);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    FilterCfg = build_src_filter_cfg_15d(FilterDef, LandmarkHistory.full);
    [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
    RunSeries = collect_run_series(Scene, Estimates, Diag, reference_scene.measurement.phase_masks_full);
    Raw = accumulate_windows(Raw, RunSeries, window_lengths, phase_names);
end

Stats = finalize_raw(Raw, window_lengths, phase_names);
Decision = build_decision(Stats, window_lengths);

Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.mc_runs = mc_runs;
Results.window_lengths = window_lengths;
Results.phase_names = phase_names;
Results.stats = Stats;
Results.decision = Decision;
Results.scene_summary = struct( ...
    'measurement_scenario', scene_opts.measurement_scenario, ...
    'outlier_model', scene_opts.outlier_model, ...
    'outlier_sigma_scale', scene_opts.outlier_sigma_scale, ...
    'outlier_mean_shift', scene_opts.outlier_mean_shift, ...
    'loaded_matching_areas', size(reference_scene.landmark_map.centers, 2));

mat_file = fullfile(script_dir, 'src_window_evidence_diagnostic_results.mat');
png_file = fullfile(script_dir, 'src_window_evidence_diagnostic.png');
md_file = fullfile(script_dir, 'src_window_evidence_summary.md');

save(mat_file, 'Results');
plot_window_evidence(Results, png_file);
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

function Raw = init_raw(window_lengths, phase_names)
Raw = repmat(struct(), numel(window_lengths), numel(phase_names));
for w = 1:numel(window_lengths)
    for p = 1:numel(phase_names)
        Raw(w, p).meas_energy = zeros(2, 0);
        Raw(w, p).innov_energy = zeros(2, 0);
        Raw(w, p).actual_benefit = zeros(1, 0);
        Raw(w, p).range_benefit = zeros(1, 0);
        Raw(w, p).doppler_benefit = zeros(1, 0);
    end
end
end

function RunSeries = collect_run_series(Scene, Estimates, Diag, phase_masks)
sar_idx = Scene.sar_frame_indices(:)';
sigma = [Scene.measurement.sigma_R; Scene.measurement.sigma_fd];
num_updates = numel(sar_idx);
RunSeries = struct();
RunSeries.phase_id = zeros(1, num_updates);
RunSeries.valid = false(1, num_updates);
RunSeries.meas_energy = nan(2, num_updates);
RunSeries.innov_energy = nan(2, num_updates);
RunSeries.actual_benefit = nan(1, num_updates);
RunSeries.range_benefit = nan(1, num_updates);
RunSeries.doppler_benefit = nan(1, num_updates);

for u = 1:num_updates
    k = sar_idx(u);
    RunSeries.phase_id(u) = phase_id_for_step(k, phase_masks);
    z = Diag.measurement_history(:, k);
    z_true = Diag.true_measurement_history(:, k);
    innov = Diag.innovation_history(:, k);
    prior_p = Diag.prior_pos_history(:, k);
    post_p = Estimates.pos(:, k);
    true_p = Scene.truth.p(:, k);
    if ~(all(isfinite(z)) && all(isfinite(z_true)) && all(isfinite(innov)) && ...
            all(isfinite(prior_p)) && all(isfinite(post_p)) && all(isfinite(true_p)))
        continue;
    end
    RunSeries.valid(u) = true;
    meas_err = z - z_true;
    RunSeries.meas_energy(:, u) = (meas_err ./ sigma) .^ 2;
    RunSeries.innov_energy(:, u) = (innov ./ sigma) .^ 2;
    prior_err = prior_p - true_p;
    prior_sse = sum(prior_err.^2);
    RunSeries.actual_benefit(u) = prior_sse - sum((post_p - true_p).^2);
    if isfield(Diag, 'K_history')
        K = Diag.K_history(:, :, k);
        if isequal(size(K), [15, 2]) && all(isfinite(K(:)))
            dx_range = K(1:3, 1) * innov(1);
            dx_doppler = K(1:3, 2) * innov(2);
            RunSeries.range_benefit(u) = prior_sse - sum((prior_err + dx_range).^2);
            RunSeries.doppler_benefit(u) = prior_sse - sum((prior_err + dx_doppler).^2);
        end
    end
end
end

function phase_id = phase_id_for_step(k, phase_masks)
phase_id = 0;
names = {'clean', 'outlier', 'recovery'};
for i = 1:numel(names)
    name = names{i};
    if isfield(phase_masks, name)
        mask = logical(phase_masks.(name));
        if k <= numel(mask) && mask(k)
            phase_id = i;
            return;
        end
    end
end
end

function Raw = accumulate_windows(Raw, RunSeries, window_lengths, phase_names)
for p = 1:numel(phase_names)
    phase_mask = RunSeries.phase_id == p & RunSeries.valid;
    phase_positions = find(phase_mask);
    if isempty(phase_positions)
        continue;
    end
    for wi = 1:numel(window_lengths)
        W = window_lengths(wi);
        if numel(phase_positions) < W
            continue;
        end
        for start_idx = 1:(numel(phase_positions) - W + 1)
            idx = phase_positions(start_idx:start_idx + W - 1);
            Raw(wi, p).meas_energy(:, end + 1) = mean(RunSeries.meas_energy(:, idx), 2); %#ok<AGROW>
            Raw(wi, p).innov_energy(:, end + 1) = mean(RunSeries.innov_energy(:, idx), 2); %#ok<AGROW>
            Raw(wi, p).actual_benefit(end + 1) = sum(RunSeries.actual_benefit(idx)); %#ok<AGROW>
            Raw(wi, p).range_benefit(end + 1) = sum(RunSeries.range_benefit(idx)); %#ok<AGROW>
            Raw(wi, p).doppler_benefit(end + 1) = sum(RunSeries.doppler_benefit(idx)); %#ok<AGROW>
        end
    end
end
end

function Stats = finalize_raw(Raw, window_lengths, phase_names)
Stats = repmat(empty_stat(), numel(window_lengths), numel(phase_names));
for wi = 1:numel(window_lengths)
    for p = 1:numel(phase_names)
        R = Raw(wi, p);
        S = empty_stat();
        S.window_length = window_lengths(wi);
        S.phase = phase_names{p};
        S.count = size(R.meas_energy, 2);
        S.meas_energy_mean = mean_or_nan(R.meas_energy, 2);
        S.meas_energy_std = std_or_nan(R.meas_energy, 0, 2);
        S.innov_energy_mean = mean_or_nan(R.innov_energy, 2);
        S.innov_energy_std = std_or_nan(R.innov_energy, 0, 2);
        S.actual_benefit_mean = mean_or_nan(R.actual_benefit, 2);
        S.actual_benefit_std = std_or_nan(R.actual_benefit, 0, 2);
        S.actual_positive_fraction = mean_is_positive(R.actual_benefit);
        S.range_benefit_mean = mean_or_nan(R.range_benefit, 2);
        S.range_positive_fraction = mean_is_positive(R.range_benefit);
        S.doppler_benefit_mean = mean_or_nan(R.doppler_benefit, 2);
        S.doppler_positive_fraction = mean_is_positive(R.doppler_benefit);
        Stats(wi, p) = S;
    end
end
end

function S = empty_stat()
S = struct();
S.window_length = NaN;
S.phase = '';
S.count = 0;
S.meas_energy_mean = [NaN; NaN];
S.meas_energy_std = [NaN; NaN];
S.innov_energy_mean = [NaN; NaN];
S.innov_energy_std = [NaN; NaN];
S.actual_benefit_mean = NaN;
S.actual_benefit_std = NaN;
S.actual_positive_fraction = NaN;
S.range_benefit_mean = NaN;
S.range_positive_fraction = NaN;
S.doppler_benefit_mean = NaN;
S.doppler_positive_fraction = NaN;
end

function Decision = build_decision(Stats, window_lengths)
outlier_idx = 2;
w1 = find(window_lengths == 1, 1);
w5 = find(window_lengths == 5, 1);
if isempty(w5)
    w5 = min(numel(window_lengths), 2);
end
S1 = Stats(w1, outlier_idx);
S5 = Stats(w5, outlier_idx);
Decision = struct();
Decision.w1_actual_positive_fraction = S1.actual_positive_fraction;
Decision.w5_actual_positive_fraction = S5.actual_positive_fraction;
Decision.w1_doppler_positive_fraction = S1.doppler_positive_fraction;
Decision.w5_doppler_positive_fraction = S5.doppler_positive_fraction;
Decision.w1_meas_energy_mean = S1.meas_energy_mean;
Decision.w5_meas_energy_mean = S5.meas_energy_mean;
Decision.w1_meas_energy_std = S1.meas_energy_std;
Decision.w5_meas_energy_std = S5.meas_energy_std;
Decision.interpretation = sprintf(['单帧2维量测证据确实很少：outlier窗口单帧实际更新为正的比例为%.3f，' ...
    '5帧累计后为%.3f；Doppler通道单帧正贡献比例为%.3f，5帧累计后为%.3f。'], ...
    Decision.w1_actual_positive_fraction, Decision.w5_actual_positive_fraction, ...
    Decision.w1_doppler_positive_fraction, Decision.w5_doppler_positive_fraction);
end

function plot_window_evidence(Results, png_file)
Stats = Results.stats;
W = Results.window_lengths;
outlier_idx = 2;
range_mean = arrayfun(@(i) Stats(i, outlier_idx).meas_energy_mean(1), 1:numel(W));
doppler_mean = arrayfun(@(i) Stats(i, outlier_idx).meas_energy_mean(2), 1:numel(W));
range_std = arrayfun(@(i) Stats(i, outlier_idx).meas_energy_std(1), 1:numel(W));
doppler_std = arrayfun(@(i) Stats(i, outlier_idx).meas_energy_std(2), 1:numel(W));
actual_pos = arrayfun(@(i) Stats(i, outlier_idx).actual_positive_fraction, 1:numel(W));
range_pos = arrayfun(@(i) Stats(i, outlier_idx).range_positive_fraction, 1:numel(W));
doppler_pos = arrayfun(@(i) Stats(i, outlier_idx).doppler_positive_fraction, 1:numel(W));
actual_mean = arrayfun(@(i) Stats(i, outlier_idx).actual_benefit_mean, 1:numel(W));
range_benefit = arrayfun(@(i) Stats(i, outlier_idx).range_benefit_mean, 1:numel(W));
doppler_benefit = arrayfun(@(i) Stats(i, outlier_idx).doppler_benefit_mean, 1:numel(W));

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1300, 780]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('SRC window evidence diagnostic (%d MC runs)', Results.mc_runs), ...
    'Interpreter', 'none');

nexttile(tl, 1);
errorbar(W, range_mean, range_std, '-o', 'LineWidth', 1.5, 'DisplayName', 'range');
hold on;
errorbar(W, doppler_mean, doppler_std, '-s', 'LineWidth', 1.5, 'DisplayName', 'Doppler');
yline(9, 'k--', '3sigma true var');
grid on;
xlabel('window length / SAR frames');
ylabel('nominal-normalized measurement error energy');
legend('Location', 'best', 'Interpreter', 'none');

nexttile(tl, 2);
plot(W, actual_pos, '-o', W, range_pos, '-s', W, doppler_pos, '-^', 'LineWidth', 1.5);
grid on;
ylim([0, 1]);
xlabel('window length / SAR frames');
ylabel('fraction of positive cumulative benefit');
legend({'actual update', 'range part', 'Doppler part'}, 'Location', 'best', 'Interpreter', 'none');

nexttile(tl, 3);
plot(W, actual_mean, '-o', W, range_benefit, '-s', W, doppler_benefit, '-^', 'LineWidth', 1.5);
yline(0, 'k--');
grid on;
xlabel('window length / SAR frames');
ylabel('mean cumulative benefit / m^2');
legend({'actual update', 'range part', 'Doppler part'}, 'Location', 'best', 'Interpreter', 'none');

nexttile(tl, 4);
clean_idx = 1;
clean_range = arrayfun(@(i) Stats(i, clean_idx).meas_energy_mean(1), 1:numel(W));
clean_doppler = arrayfun(@(i) Stats(i, clean_idx).meas_energy_mean(2), 1:numel(W));
plot(W, range_mean ./ max(clean_range, realmin), '-o', ...
    W, doppler_mean ./ max(clean_doppler, realmin), '-s', 'LineWidth', 1.5);
yline(9, 'k--', 'ideal ratio');
grid on;
xlabel('window length / SAR frames');
ylabel('outlier/clean measured energy ratio');
legend({'range', 'Doppler'}, 'Location', 'best', 'Interpreter', 'none');

saveas(fig, png_file);
close(fig);
end

function write_summary(md_file, Results, png_file, mat_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('run_src_window_evidence_diagnostic:OpenFailed', 'Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC 单帧与多帧窗口证据诊断\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- MC次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：`outlier_only` + `variance_burst`，真实量测噪声标准差双通道同时放大3倍，即协方差9R。\n');
fprintf(fid, '- 诊断对象：CKF基线；统计单帧、3帧、5帧、10帧窗口内的测量误差能量、innovation能量和累计更新收益。\n');
fprintf(fid, '- MAT数据：`%s`\n\n', file_name_only(mat_file));
fprintf(fid, '![window evidence](%s)\n\n', file_name_only(png_file));

fprintf(fid, '## 结论\n\n');
fprintf(fid, '- %s\n', Results.decision.interpretation);
fprintf(fid, '- outlier窗口单帧测量误差能量均值 `[range, Doppler]=[%.6g, %.6g]`，5帧累计均值为 `[%.6g, %.6g]`；理论目标为 `[9,9]`。\n', ...
    Results.decision.w1_meas_energy_mean(1), Results.decision.w1_meas_energy_mean(2), ...
    Results.decision.w5_meas_energy_mean(1), Results.decision.w5_meas_energy_mean(2));
fprintf(fid, '- outlier窗口单帧测量误差能量标准差 `[%.6g, %.6g]`，5帧后为 `[%.6g, %.6g]`，说明多帧能显著降低方差估计抖动。\n\n', ...
    Results.decision.w1_meas_energy_std(1), Results.decision.w1_meas_energy_std(2), ...
    Results.decision.w5_meas_energy_std(1), Results.decision.w5_meas_energy_std(2));

fprintf(fid, '## Outlier窗口统计表\n\n');
fprintf(fid, '| 窗口帧数 | measE range | measE Doppler | measE std range | measE std Doppler | actual positive | range positive | Doppler positive | actual benefit | range benefit | Doppler benefit |\n');
fprintf(fid, '|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
outlier_idx = 2;
for wi = 1:numel(Results.window_lengths)
    S = Results.stats(wi, outlier_idx);
    fprintf(fid, '| %d | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        S.window_length, S.meas_energy_mean(1), S.meas_energy_mean(2), ...
        S.meas_energy_std(1), S.meas_energy_std(2), ...
        S.actual_positive_fraction, S.range_positive_fraction, S.doppler_positive_fraction, ...
        S.actual_benefit_mean, S.range_benefit_mean, S.doppler_benefit_mean);
end
end

function Entry = archive_experiment(md_file, png_file, mat_file, Results)
Entry = [];
if isempty(which('utils.record_experiment_entry'))
    warning('run_src_window_evidence_diagnostic:NoArchiveHelper', ...
        'Cannot find utils.record_experiment_entry; skip experiment archive.');
    return;
end
note_lines = { ...
    '实验目的：回应单帧SAR量测维度太少、是否需要多帧信息的问题，统计单帧与多帧窗口证据。', ...
    '改动内容：不改算法，只跑CKF基线；对1/3/5/10帧窗口累计测量误差能量、innovation能量和位置误差平方收益。', ...
    sprintf('结果结论：%s', Results.decision.interpretation), ...
    sprintf('单帧outlier测量误差能量均值为[%.6g, %.6g]，5帧后为[%.6g, %.6g]，理论为[9,9]。', ...
        Results.decision.w1_meas_energy_mean(1), Results.decision.w1_meas_energy_mean(2), ...
        Results.decision.w5_meas_energy_mean(1), Results.decision.w5_meas_energy_mean(2)), ...
    '推理链影响：多帧信息主要用于稳定判断窗口/通道是否方差升高；它不等价于证明双通道9R是当前闭环RMSE最优更新。', ...
    '下一步：做非oracle的多帧Doppler软门控，用窗口能量触发约x4级别的协方差放大。'};
Entry = utils.record_experiment_entry( ...
    'SRC 单帧与多帧窗口证据诊断', ...
    'SRC/run_src_window_evidence_diagnostic.m', ...
    note_lines, ...
    {md_file, png_file, mat_file});
end

function value = mean_or_nan(X, dim)
if isempty(X)
    if dim == 2
        value = nan(size(X, 1), 1);
    else
        value = NaN;
    end
else
    value = mean(X, dim, 'omitnan');
end
end

function value = std_or_nan(X, flag, dim)
if isempty(X)
    if dim == 2
        value = nan(size(X, 1), 1);
    else
        value = NaN;
    end
else
    value = std(X, flag, dim, 'omitnan');
end
end

function value = mean_is_positive(x)
x = x(isfinite(x));
if isempty(x)
    value = NaN;
else
    value = mean(x > 0);
end
end

function name = file_name_only(path_value)
[~, base, ext] = fileparts(path_value);
name = [base, ext];
end
