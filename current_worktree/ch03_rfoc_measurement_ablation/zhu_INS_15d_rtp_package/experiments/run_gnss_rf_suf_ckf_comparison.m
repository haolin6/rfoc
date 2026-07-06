function Results = run_gnss_rf_suf_ckf_comparison(mc_runs)
% RUN_GNSS_RF_SUF_CKF_COMPARISON Compare CKF and RF-SUF-only on clean GNSS/INS.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

package_root = fileparts(fileparts(mfilename('fullpath')));
src_root = fullfile(package_root, 'src');
if exist(src_root, 'dir') == 7
    addpath(src_root, '-begin');
end

Config = default_zhu_ins_config();
Config.paths.zhu_root = package_root;
Config.paths.src_root = src_root;
Config.paths.results_latest_dir = fullfile(package_root, 'results', 'latest');
Config.sim.num_runs = mc_runs;
Config.sim.dt_imu = 0.005;
Config.sim.dt_gnss = 0.2;
Config.measurement.measurement_type = 'gnss';
Config.measurement.measurement_scenario = 'gnss_clean';
Config.measurement.outlier_model = 'none';
Config.measurement.outlier_frame_ranges = zeros(0, 2);
Config.measurement.outlier_sigma_scale = 1.0;
Config.sensor.gnss_pos_std = [5; 5; 5];
Config.sensor.gnss_vel_std = [0.1; 0.1; 0.1];

results_latest_dir = fullfile(package_root, 'results', 'latest');
history_dir = fullfile(package_root, 'experiment_history');
artifacts_dir = fullfile(history_dir, 'artifacts');
ensure_dir(results_latest_dir);
ensure_dir(history_dir);
ensure_dir(artifacts_dir);

Registry = build_gnss_comparison_registry();
num_alg = numel(Registry);

FirstScene = generate_zhu_ins_scene(Config, 1);
N = FirstScene.N;
Acc = init_accumulators(num_alg, N);

fprintf('GNSS RF-SUF comparison: %d filters, %d MC runs, %.1f Hz GNSS.\n', ...
    num_alg, mc_runs, 1 / Config.sim.dt_gnss);

for run_idx = 1:mc_runs
    Scene = generate_zhu_ins_scene(Config, run_idx);
    for a = 1:num_alg
        FilterCfg = build_filter_cfg_15d(Config, Registry(a), []);
        [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg);
        if ok
            Acc(a) = add_run_metrics(Acc(a), RunMetrics);
        else
            Acc(a) = add_failure(Acc(a), run_idx, Failure);
        end
    end
    fprintf('GNSS RF-SUF comparison: MC run %d/%d finished.\n', run_idx, mc_runs);
end

Metrics = finalize_metrics(Acc, Registry, mc_runs);
Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.experiment_name = 'gnss_rf_suf_ckf_comparison';
Results.config = Config;
Results.mc_runs = mc_runs;
Results.registry = Registry;
Results.metrics = Metrics;
Results.time_vector = FirstScene.time_vector;
Results.gnss_update_count = numel(FirstScene.sar_frame_indices);
Results.gnss_update_hz = 1 / Config.sim.dt_gnss;
Results.gnss_pos_std = Config.sensor.gnss_pos_std(:);
Results.gnss_vel_std = Config.sensor.gnss_vel_std(:);

mat_file = fullfile(results_latest_dir, 'gnss_rf_suf_ckf_comparison.mat');
plot_file = fullfile(results_latest_dir, 'gnss_rf_suf_ckf_comparison.png');
summary_file = fullfile(results_latest_dir, 'gnss_rf_suf_ckf_comparison.md');
save(mat_file, 'Results');
write_comparison_plot(plot_file, Results);
write_summary(summary_file, Results, '');
[exp_dir, exp_name] = archive_experiment(Results, mat_file, plot_file, summary_file, artifacts_dir);
write_summary(summary_file, Results, exp_name);
copyfile(summary_file, fullfile(exp_dir, 'gnss_rf_suf_ckf_comparison.md'));
append_experiment_log(fullfile(history_dir, 'experiment_log.md'), Results, exp_name);

Results.output_files = struct();
Results.output_files.mat = mat_file;
Results.output_files.plot = plot_file;
Results.output_files.summary = summary_file;
Results.output_files.experiment_dir = exp_dir;
save(mat_file, 'Results');
fprintf('GNSS RF-SUF comparison finished. Summary: %s\n', summary_file);
end

function Registry = build_gnss_comparison_registry()
All = get_candidate_filter_registry_15d();
ckf = All(strcmp({All.id}, 'ckf_15d'));
rf = All(strcmp({All.id}, 'rckf_rfoc_15d'));
if isempty(ckf) || isempty(rf)
    error('Required CKF or RCKF registry entries were not found.');
end

rf.id = 'rf_suf_only_15d';
rf.display_name = 'RF-SUF-only-15D';
rf.execution_key = 'rf_suf_only_gnss';
rf.port_note = 'RCKF propagation/posterior sigma inheritance with VB and OC disabled.';
rf.required_baseline = false;
rf.overrides = struct();
rf.overrides.rocrckf = struct();
rf.overrides.rocrckf.force_resampling_free = true;
rf.overrides.rocrckf.force_observability_constraint = false;
rf.overrides.rocrckf.force_vb_outlier = false;
rf.overrides.rocrckf.radar_nominal_scale = 1.0;
rf.overrides.rocrckf.geom_scale = 1.0;
rf.overrides.rocrckf.nominal_scale = 1.0;

Registry = [ckf, rf];
end

function Acc = init_accumulators(num_alg, N)
template = struct();
template.valid_runs = 0;
template.failed_runs = 0;
template.sse_pos_curve = zeros(1, N);
template.sse_vel_curve = zeros(1, N);
template.sse_pos_full = 0;
template.sse_vel_full = 0;
template.count_full = 0;
template.max_pos_error_m = 0;
template.max_vel_error_mps = 0;
template.max_cov_trace = 0;
template.rf_predict_fallback_count = 0;
template.rf_predict_resampled_count = 0;
template.rf_predict_frame_count = 0;
template.rf_post_cov_relerr_max = 0;
template.failure_messages = cell(0, 1);
Acc = repmat(template, 1, num_alg);
end

function [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg)
RunMetrics = struct();
Failure = struct('reason', '', 'detail', '');
ok = false;
try
    [Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg);
    validate_estimates(Estimates, Scene);
    pos_err = Estimates.pos - Scene.truth.p;
    vel_err = Estimates.vel - Scene.truth.v;
    pos_norm_sq = sum(pos_err.^2, 1);
    vel_norm_sq = sum(vel_err.^2, 1);

    RunMetrics.pos_sq_curve = pos_norm_sq;
    RunMetrics.vel_sq_curve = vel_norm_sq;
    RunMetrics.sse_pos_full = sum(pos_norm_sq);
    RunMetrics.sse_vel_full = sum(vel_norm_sq);
    RunMetrics.count_full = numel(pos_norm_sq);
    RunMetrics.max_pos_error_m = sqrt(max(pos_norm_sq));
    RunMetrics.max_vel_error_mps = sqrt(max(vel_norm_sq));
    RunMetrics.max_cov_trace = get_max_cov_trace(Estimates);
    [RunMetrics.rf_predict_fallback_count, RunMetrics.rf_predict_resampled_count, ...
        RunMetrics.rf_predict_frame_count, RunMetrics.rf_post_cov_relerr_max] = collect_rf_diag_metrics(Diag);
    ok = true;
catch ME
    Failure.reason = 'runtime_error';
    Failure.detail = ME.message;
end
end

function validate_estimates(Estimates, Scene)
if ~isfield(Estimates, 'pos') || ~isfield(Estimates, 'vel')
    error('Estimates must contain pos and vel histories.');
end
if ~isequal(size(Estimates.pos), size(Scene.truth.p)) || ...
        ~isequal(size(Estimates.vel), size(Scene.truth.v))
    error('Estimate and truth history sizes do not match.');
end
if any(~isfinite(Estimates.pos(:))) || any(~isfinite(Estimates.vel(:)))
    error('Estimate contains non-finite position or velocity values.');
end
if isfield(Estimates, 'P_history') && any(~isfinite(Estimates.P_history(:)))
    error('Estimate covariance history contains non-finite values.');
end
end

function max_cov_trace = get_max_cov_trace(Estimates)
max_cov_trace = 0;
if ~isfield(Estimates, 'P_history') || isempty(Estimates.P_history)
    return;
end
N = size(Estimates.P_history, 3);
trace_history = zeros(1, N);
for k = 1:N
    trace_history(k) = trace(Estimates.P_history(:, :, k));
end
max_cov_trace = max(trace_history);
end

function [fallback_count, resampled_count, frame_count, post_cov_relerr_max] = collect_rf_diag_metrics(Diag)
fallback_count = 0;
resampled_count = 0;
frame_count = 0;
post_cov_relerr_max = 0;
if isfield(Diag, 'rf_predict_fallback_history')
    fallback = logical(Diag.rf_predict_fallback_history(:));
    fallback_count = sum(fallback);
    frame_count = numel(fallback);
end
if isfield(Diag, 'rf_predict_resampled_history')
    resampled_count = sum(logical(Diag.rf_predict_resampled_history(:)));
end
if isfield(Diag, 'rf_post_cov_relerr_history')
    vals = Diag.rf_post_cov_relerr_history(:);
    vals = vals(isfinite(vals));
    if ~isempty(vals)
        post_cov_relerr_max = max(vals);
    end
end
end

function Acc = add_run_metrics(Acc, RunMetrics)
Acc.valid_runs = Acc.valid_runs + 1;
Acc.sse_pos_curve = Acc.sse_pos_curve + RunMetrics.pos_sq_curve;
Acc.sse_vel_curve = Acc.sse_vel_curve + RunMetrics.vel_sq_curve;
Acc.sse_pos_full = Acc.sse_pos_full + RunMetrics.sse_pos_full;
Acc.sse_vel_full = Acc.sse_vel_full + RunMetrics.sse_vel_full;
Acc.count_full = Acc.count_full + RunMetrics.count_full;
Acc.max_pos_error_m = max(Acc.max_pos_error_m, RunMetrics.max_pos_error_m);
Acc.max_vel_error_mps = max(Acc.max_vel_error_mps, RunMetrics.max_vel_error_mps);
Acc.max_cov_trace = max(Acc.max_cov_trace, RunMetrics.max_cov_trace);
Acc.rf_predict_fallback_count = Acc.rf_predict_fallback_count + RunMetrics.rf_predict_fallback_count;
Acc.rf_predict_resampled_count = Acc.rf_predict_resampled_count + RunMetrics.rf_predict_resampled_count;
Acc.rf_predict_frame_count = Acc.rf_predict_frame_count + RunMetrics.rf_predict_frame_count;
Acc.rf_post_cov_relerr_max = max(Acc.rf_post_cov_relerr_max, RunMetrics.rf_post_cov_relerr_max);
end

function Acc = add_failure(Acc, run_idx, Failure)
Acc.failed_runs = Acc.failed_runs + 1;
if numel(Acc.failure_messages) < 5
    Acc.failure_messages{end + 1, 1} = sprintf('run %d: %s (%s)', ...
        run_idx, Failure.reason, Failure.detail);
end
end

function Metrics = finalize_metrics(Acc, Registry, mc_runs)
template = struct();
template.id = '';
template.display_name = '';
template.valid_runs = 0;
template.failed_runs = 0;
template.status = '';
template.whole_pos_rmse = nan;
template.whole_vel_rmse = nan;
template.rmse_pos_curve = [];
template.rmse_vel_curve = [];
template.max_pos_error_m = nan;
template.max_vel_error_mps = nan;
template.max_cov_trace = nan;
template.rf_predict_fallback_count_mean = nan;
template.rf_predict_resampled_count_mean = nan;
template.rf_predict_fallback_fraction = nan;
template.rf_post_cov_relerr_max = nan;
template.failure_messages = cell(0, 1);
Metrics = repmat(template, 1, numel(Registry));

for i = 1:numel(Registry)
    Metrics(i).id = Registry(i).id;
    Metrics(i).display_name = Registry(i).display_name;
    Metrics(i).valid_runs = Acc(i).valid_runs;
    Metrics(i).failed_runs = Acc(i).failed_runs;
    if Acc(i).failed_runs == 0 && Acc(i).valid_runs == mc_runs
        Metrics(i).status = 'ok';
    elseif Acc(i).valid_runs > 0
        Metrics(i).status = 'partial';
    else
        Metrics(i).status = 'failed';
    end
    if Acc(i).valid_runs > 0
        Metrics(i).rmse_pos_curve = sqrt(Acc(i).sse_pos_curve / Acc(i).valid_runs);
        Metrics(i).rmse_vel_curve = sqrt(Acc(i).sse_vel_curve / Acc(i).valid_runs);
        Metrics(i).rf_predict_fallback_count_mean = Acc(i).rf_predict_fallback_count / Acc(i).valid_runs;
        Metrics(i).rf_predict_resampled_count_mean = Acc(i).rf_predict_resampled_count / Acc(i).valid_runs;
    end
    if Acc(i).count_full > 0
        Metrics(i).whole_pos_rmse = sqrt(Acc(i).sse_pos_full / Acc(i).count_full);
        Metrics(i).whole_vel_rmse = sqrt(Acc(i).sse_vel_full / Acc(i).count_full);
    end
    if Acc(i).rf_predict_frame_count > 0
        Metrics(i).rf_predict_fallback_fraction = Acc(i).rf_predict_fallback_count / Acc(i).rf_predict_frame_count;
    end
    Metrics(i).max_pos_error_m = Acc(i).max_pos_error_m;
    Metrics(i).max_vel_error_mps = Acc(i).max_vel_error_mps;
    Metrics(i).max_cov_trace = Acc(i).max_cov_trace;
    Metrics(i).rf_post_cov_relerr_max = Acc(i).rf_post_cov_relerr_max;
    Metrics(i).failure_messages = Acc(i).failure_messages;
end
end

function write_comparison_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1150, 720]);
colors = lines(numel(Results.metrics));

ax1 = subplot(2, 1, 1);
hold(ax1, 'on');
for i = 1:numel(Results.metrics)
    plot(ax1, Results.time_vector, Results.metrics(i).rmse_pos_curve, ...
        'LineWidth', 1.7, 'Color', colors(i, :));
end
ylabel(ax1, 'Position RMSE norm / m');
title(ax1, 'Clean GNSS/INS position RMSE', 'Interpreter', 'none');
grid(ax1, 'on');

ax2 = subplot(2, 1, 2);
hold(ax2, 'on');
for i = 1:numel(Results.metrics)
    plot(ax2, Results.time_vector, Results.metrics(i).rmse_vel_curve, ...
        'LineWidth', 1.7, 'Color', colors(i, :));
end
xlabel(ax2, 'Time / s');
ylabel(ax2, 'Velocity RMSE norm / m/s');
title(ax2, 'Clean GNSS/INS velocity RMSE', 'Interpreter', 'none');
grid(ax2, 'on');

labels = {Results.metrics.display_name};
legend(ax1, labels, 'Interpreter', 'none', 'Location', 'eastoutside');
legend(ax2, labels, 'Interpreter', 'none', 'Location', 'eastoutside');
exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_summary(summary_file, Results, exp_name)
fid = fopen(summary_file, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot open summary file: %s', summary_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# GNSS/INS clean 场景 RF-SUF vs CKF 对比\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- 蒙特卡洛次数：%d\n', Results.mc_runs);
fprintf(fid, '- IMU 频率：%.1f Hz\n', 1 / Results.config.sim.dt_imu);
fprintf(fid, '- GNSS 频率：%.1f Hz，更新次数：%d\n', Results.gnss_update_hz, Results.gnss_update_count);
fprintf(fid, '- GNSS 构造：真值位置/速度 + 零均值白噪声，无量测偏差、无粗差、无 outage。\n');
fprintf(fid, '- GNSS 位置噪声标准差：[%g, %g, %g] m\n', Results.gnss_pos_std);
fprintf(fid, '- GNSS 速度噪声标准差：[%g, %g, %g] m/s\n', Results.gnss_vel_std);
fprintf(fid, '- RF-SUF-only 设置：关闭 VB，关闭 OC，测量协方差与 CKF 保持同一标称 GNSS R。\n');
if ~isempty(exp_name)
    fprintf(fid, '- 归档编号：[%s](../../experiment_history/artifacts/%s)\n', exp_name, exp_name);
end
fprintf(fid, '\n## RMSE 汇总\n\n');
fprintf(fid, '| 滤波器 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) | 平均RF fallback帧 | fallback比例 | 平均重采样帧 | 后验协方差相对误差max |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %s | %.6f | %.6f | %.3g | %.3g | %.3g | %.6g |\n', ...
        M.display_name, M.status, M.whole_pos_rmse, M.whole_vel_rmse, ...
        M.rf_predict_fallback_count_mean, M.rf_predict_fallback_fraction, ...
        M.rf_predict_resampled_count_mean, M.rf_post_cov_relerr_max);
end

[pos_gain, vel_gain] = rf_gain(Results);
fprintf(fid, '\n## 结论\n\n');
fprintf(fid, '- RF-SUF-only 相对 CKF 的位置 RMSE 变化：%.3f%%。\n', pos_gain);
fprintf(fid, '- RF-SUF-only 相对 CKF 的速度 RMSE 变化：%.3f%%。\n', vel_gain);
if pos_gain > 0
    fprintf(fid, '- 在这个无偏 GNSS clean 场景中，RF-SUF-only 对位置有正收益。\n');
else
    fprintf(fid, '- 在这个无偏 GNSS clean 场景中，RF-SUF-only 没有显示位置正收益。\n');
end
fprintf(fid, '- RF-SUF-only 的 fallback 统计用于确认是否真正走了无重采样链条。\n');
fprintf(fid, '\n## 图\n\n');
fprintf(fid, '- [gnss_rf_suf_ckf_comparison.png](gnss_rf_suf_ckf_comparison.png)\n');
end

function [exp_dir, exp_name] = archive_experiment(Results, mat_file, plot_file, summary_file, artifacts_dir)
listing = dir(fullfile(artifacts_dir, 'EXP-*'));
max_id = 0;
for i = 1:numel(listing)
    tokens = regexp(listing(i).name, '^EXP-(\d+)$', 'tokens', 'once');
    if ~isempty(tokens)
        max_id = max(max_id, str2double(tokens{1}));
    end
end
exp_name = sprintf('EXP-%03d', max_id + 1);
exp_dir = fullfile(artifacts_dir, exp_name);
ensure_dir(exp_dir);
copyfile(mat_file, fullfile(exp_dir, 'gnss_rf_suf_ckf_comparison.mat'));
copyfile(plot_file, fullfile(exp_dir, 'gnss_rf_suf_ckf_comparison.png'));
copyfile(summary_file, fullfile(exp_dir, 'gnss_rf_suf_ckf_comparison.md'));
save(fullfile(exp_dir, 'gnss_rf_suf_ckf_comparison_results.mat'), 'Results');
end

function append_experiment_log(log_file, Results, exp_name)
if exist(log_file, 'file') ~= 2
    fid0 = fopen(log_file, 'w', 'n', 'UTF-8');
    fprintf(fid0, '# 实验记录\n\n');
    fclose(fid0);
end
fid = fopen(log_file, 'a', 'n', 'UTF-8');
if fid < 0
    error('Cannot open experiment log: %s', log_file);
end
cleanup = onCleanup(@() fclose(fid));
[pos_gain, vel_gain] = rf_gain(Results);

fprintf(fid, '## %s：GNSS/INS clean 场景 RF-SUF-only 对比 CKF\n\n', exp_name);
fprintf(fid, '- 实验目的：仿照论文式 GNSS/INS 位置速度修正场景，隔离验证无重采样 RF-SUF 相对普通 CKF 是否有收益。\n');
fprintf(fid, '- 改动内容：构造 GNSS 量测为真值位置/速度加零均值白噪声，位置标准差 5 m，速度标准差 0.1 m/s；无 GNSS 偏差、无粗差、无 outage；RF-SUF-only 强制关闭 VB 与 OC。\n');
fprintf(fid, '- 结果归档：[%s](artifacts/%s)，摘要为 [gnss_rf_suf_ckf_comparison.md](artifacts/%s/gnss_rf_suf_ckf_comparison.md)。\n', ...
    exp_name, exp_name, exp_name);
fprintf(fid, '  - 图：[gnss_rf_suf_ckf_comparison.png](artifacts/%s/gnss_rf_suf_ckf_comparison.png)\n', exp_name);
fprintf(fid, '- 结论：');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '%s 位置 RMSE %.3f m、速度 RMSE %.3f m/s；', ...
        M.display_name, M.whole_pos_rmse, M.whole_vel_rmse);
end
fprintf(fid, 'RF-SUF-only 相对 CKF 的位置 RMSE 变化 %.3f%%，速度 RMSE 变化 %.3f%%。\n', pos_gain, vel_gain);
fprintf(fid, '- 发散检查：');
if all([Results.metrics.failed_runs] == 0)
    fprintf(fid, '两种滤波器均未出现运行失败或非有限状态。\n');
else
    fprintf(fid, '存在失败运行，需查看 MAT 结果中的 failure_messages。\n');
end
fprintf(fid, '- 对推理链的影响：该实验把匹配区切换和 SAR 几何因素拿掉，用直接位置/速度量测检验 RF-SUF；它更接近论文 GNSS/INS 场景，因此可作为 RF-SUF 是否适合本轨迹动力学的基准。\n');
fprintf(fid, '- 建议下一步：在同一 GNSS 场景加入 outage，但仍保持无粗差，观察 RF-SUF 对失锁后恢复段是否更稳定。\n\n');
end

function [pos_gain, vel_gain] = rf_gain(Results)
names = {Results.metrics.display_name};
ckf_idx = find(strcmp(names, 'CKF-15D'), 1);
rf_idx = find(strcmp(names, 'RF-SUF-only-15D'), 1);
if isempty(ckf_idx) || isempty(rf_idx)
    pos_gain = NaN;
    vel_gain = NaN;
    return;
end
ckf = Results.metrics(ckf_idx);
rf = Results.metrics(rf_idx);
pos_gain = 100 * (ckf.whole_pos_rmse - rf.whole_pos_rmse) / ckf.whole_pos_rmse;
vel_gain = 100 * (ckf.whole_vel_rmse - rf.whole_vel_rmse) / ckf.whole_vel_rmse;
end

function ensure_dir(path_name)
if exist(path_name, 'dir') ~= 7
    mkdir(path_name);
end
end
