function Results = run_gnss_outage_attitude_bias_comparison(mc_runs)
% RUN_GNSS_OUTAGE_ATTITUDE_BIAS_COMPARISON GNSS outage test with attitude/bias metrics.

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
Config.measurement.measurement_scenario = 'gnss_outage';
Config.measurement.outlier_model = 'none';
Config.measurement.outlier_sigma_scale = 1.0;
Config.measurement.outlier_frame_ranges = [45, 75; 110, 140];
Config.measurement.recovery_length = 15;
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
[outage_mask, recovery_mask] = build_segment_masks(FirstScene, Config.measurement.recovery_length);
Acc = init_accumulators(num_alg, N);

fprintf('GNSS outage attitude/bias comparison: %d filters, %d MC runs, %.1f Hz GNSS.\n', ...
    num_alg, mc_runs, 1 / Config.sim.dt_gnss);

for run_idx = 1:mc_runs
    Scene = generate_zhu_ins_scene(Config, run_idx);
    [outage_mask_run, recovery_mask_run] = build_segment_masks(Scene, Config.measurement.recovery_length);
    for a = 1:num_alg
        FilterCfg = build_filter_cfg_15d(Config, Registry(a), []);
        [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg, outage_mask_run, recovery_mask_run);
        if ok
            Acc(a) = add_run_metrics(Acc(a), RunMetrics);
        else
            Acc(a) = add_failure(Acc(a), run_idx, Failure);
        end
    end
    fprintf('GNSS outage attitude/bias comparison: MC run %d/%d finished.\n', run_idx, mc_runs);
end

Metrics = finalize_metrics(Acc, Registry, mc_runs);
Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.experiment_name = 'gnss_outage_attitude_bias_comparison';
Results.config = Config;
Results.mc_runs = mc_runs;
Results.registry = Registry;
Results.metrics = Metrics;
Results.time_vector = FirstScene.time_vector;
Results.gnss_update_count = numel(FirstScene.sar_frame_indices);
Results.gnss_update_hz = 1 / Config.sim.dt_gnss;
Results.gnss_pos_std = Config.sensor.gnss_pos_std(:);
Results.gnss_vel_std = Config.sensor.gnss_vel_std(:);
Results.outage_update_ranges = Config.measurement.outlier_frame_ranges;
Results.recovery_length_updates = Config.measurement.recovery_length;
Results.outage_mask = outage_mask;
Results.recovery_mask = recovery_mask;
Results.outage_time_ranges = update_ranges_to_time_ranges(FirstScene, Config.measurement.outlier_frame_ranges);
Results.recovery_time_ranges = recovery_ranges_to_time_ranges( ...
    FirstScene, Config.measurement.outlier_frame_ranges, Config.measurement.recovery_length);

mat_file = fullfile(results_latest_dir, 'gnss_outage_attitude_bias_comparison.mat');
plot_file = fullfile(results_latest_dir, 'gnss_outage_attitude_bias_comparison.png');
summary_file = fullfile(results_latest_dir, 'gnss_outage_attitude_bias_comparison.md');
save(mat_file, 'Results');
write_comparison_plot(plot_file, Results);
write_summary(summary_file, Results, '');
[exp_dir, exp_name] = archive_experiment(Results, mat_file, plot_file, summary_file, artifacts_dir);
write_summary(summary_file, Results, exp_name);
copyfile(summary_file, fullfile(exp_dir, 'gnss_outage_attitude_bias_comparison.md'));
append_experiment_log(fullfile(history_dir, 'experiment_log.md'), Results, exp_name);

Results.output_files = struct();
Results.output_files.mat = mat_file;
Results.output_files.plot = plot_file;
Results.output_files.summary = summary_file;
Results.output_files.experiment_dir = exp_dir;
save(mat_file, 'Results');
fprintf('GNSS outage attitude/bias comparison finished. Summary: %s\n', summary_file);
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
rf.execution_key = 'rf_suf_only_gnss_outage';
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
template.sse = empty_sse_struct(N);
template.count = empty_count_struct();
template.max_pos_error_m = 0;
template.max_vel_error_mps = 0;
template.max_att_error_deg = 0;
template.max_heading_error_deg = 0;
template.max_cov_trace = 0;
template.rf_predict_fallback_count = 0;
template.rf_predict_resampled_count = 0;
template.rf_predict_frame_count = 0;
template.rf_post_cov_relerr_max = 0;
template.failure_messages = cell(0, 1);
Acc = repmat(template, 1, num_alg);
end

function S = empty_sse_struct(N)
metric_names = curve_metric_names();
segments = segment_names();
for i = 1:numel(metric_names)
    name = metric_names{i};
    S.curve.(name) = zeros(1, N);
    for j = 1:numel(segments)
        S.segment.(segments{j}).(name) = 0;
    end
end
end

function C = empty_count_struct()
segments = segment_names();
for j = 1:numel(segments)
    C.(segments{j}) = 0;
end
end

function [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg, outage_mask, recovery_mask)
RunMetrics = struct();
Failure = struct('reason', '', 'detail', '');
ok = false;
try
    [Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg);
    validate_estimates(Estimates, Scene);
    Err = compute_error_series(Estimates, Scene);

    RunMetrics.sse = empty_sse_struct(Scene.N);
    RunMetrics.count = empty_count_struct();
    metric_names = curve_metric_names();
    for i = 1:numel(metric_names)
        name = metric_names{i};
        sq = Err.(name) .^ 2;
        RunMetrics.sse.curve.(name) = sq;
        RunMetrics.sse.segment.full.(name) = sum(sq);
        RunMetrics.sse.segment.outage.(name) = sum(sq(outage_mask));
        RunMetrics.sse.segment.recovery.(name) = sum(sq(recovery_mask));
    end
    RunMetrics.count.full = Scene.N;
    RunMetrics.count.outage = nnz(outage_mask);
    RunMetrics.count.recovery = nnz(recovery_mask);
    RunMetrics.max_pos_error_m = max(Err.pos_m);
    RunMetrics.max_vel_error_mps = max(Err.vel_mps);
    RunMetrics.max_att_error_deg = max(Err.att_deg);
    RunMetrics.max_heading_error_deg = max(abs(Err.heading_deg));
    RunMetrics.max_cov_trace = get_max_cov_trace(Estimates);
    [RunMetrics.rf_predict_fallback_count, RunMetrics.rf_predict_resampled_count, ...
        RunMetrics.rf_predict_frame_count, RunMetrics.rf_post_cov_relerr_max] = collect_rf_diag_metrics(Diag);
    ok = true;
catch ME
    Failure.reason = 'runtime_error';
    Failure.detail = ME.message;
end
end

function Err = compute_error_series(Estimates, Scene)
N = Scene.N;
pos_err = Estimates.pos - Scene.truth.p;
vel_err = Estimates.vel - Scene.truth.v;
Err = struct();
Err.pos_m = sqrt(sum(pos_err .^ 2, 1));
Err.vel_mps = sqrt(sum(vel_err .^ 2, 1));

att = zeros(1, N);
heading = zeros(1, N);
for k = 1:N
    R_err = Estimates.R(:, :, k) * Scene.truth.R(:, :, k)';
    att(k) = rotation_angle_deg(R_err);
    heading(k) = wrap_to_pi(local_yaw(Estimates.R(:, :, k)) - ...
        local_yaw(Scene.truth.R(:, :, k))) * 180 / pi;
end
Err.att_deg = att;
Err.heading_deg = heading;

true_ba = true_bias_history(Scene, 'ba');
true_bg = true_bias_history(Scene, 'bg');
ba_err = Estimates.ba - true_ba;
bg_err = Estimates.bg - true_bg;
Err.ba_mg = sqrt(sum(ba_err .^ 2, 1)) / (9.81e-3);
Err.bg_degph = sqrt(sum(bg_err .^ 2, 1)) * 180 / pi * 3600;
end

function true_bias = true_bias_history(Scene, bias_name)
N = Scene.N;
true_bias = zeros(3, N);
switch bias_name
    case 'ba'
        true_bias(:, 1) = Scene.config.noise.true_ba0;
        true_bias(:, 2:N) = Scene.imu_stream.true_ba_hist(:, 1:N-1);
    case 'bg'
        true_bias(:, 1) = Scene.config.noise.true_bg0;
        true_bias(:, 2:N) = Scene.imu_stream.true_bg_hist(:, 1:N-1);
    otherwise
        error('Unknown bias name: %s', bias_name);
end
end

function validate_estimates(Estimates, Scene)
required = {'pos', 'vel', 'R', 'ba', 'bg', 'P_history'};
for i = 1:numel(required)
    if ~isfield(Estimates, required{i})
        error('Estimates must contain %s history.', required{i});
    end
end
if ~isequal(size(Estimates.pos), size(Scene.truth.p)) || ...
        ~isequal(size(Estimates.vel), size(Scene.truth.v))
    error('Estimate and truth history sizes do not match.');
end
if any(~isfinite(Estimates.pos(:))) || any(~isfinite(Estimates.vel(:))) || ...
        any(~isfinite(Estimates.ba(:))) || any(~isfinite(Estimates.bg(:))) || ...
        any(~isfinite(Estimates.P_history(:)))
    error('Estimate contains non-finite values.');
end
end

function max_cov_trace = get_max_cov_trace(Estimates)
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
metric_names = curve_metric_names();
segments = segment_names();
for i = 1:numel(metric_names)
    name = metric_names{i};
    Acc.sse.curve.(name) = Acc.sse.curve.(name) + RunMetrics.sse.curve.(name);
    for j = 1:numel(segments)
        segment = segments{j};
        Acc.sse.segment.(segment).(name) = ...
            Acc.sse.segment.(segment).(name) + RunMetrics.sse.segment.(segment).(name);
    end
end
for j = 1:numel(segments)
    segment = segments{j};
    Acc.count.(segment) = Acc.count.(segment) + RunMetrics.count.(segment);
end
Acc.max_pos_error_m = max(Acc.max_pos_error_m, RunMetrics.max_pos_error_m);
Acc.max_vel_error_mps = max(Acc.max_vel_error_mps, RunMetrics.max_vel_error_mps);
Acc.max_att_error_deg = max(Acc.max_att_error_deg, RunMetrics.max_att_error_deg);
Acc.max_heading_error_deg = max(Acc.max_heading_error_deg, RunMetrics.max_heading_error_deg);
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
template.rmse_curve = struct();
template.segment_rmse = struct();
template.max_pos_error_m = nan;
template.max_vel_error_mps = nan;
template.max_att_error_deg = nan;
template.max_heading_error_deg = nan;
template.max_cov_trace = nan;
template.rf_predict_fallback_count_mean = nan;
template.rf_predict_resampled_count_mean = nan;
template.rf_predict_fallback_fraction = nan;
template.rf_post_cov_relerr_max = nan;
template.failure_messages = cell(0, 1);
Metrics = repmat(template, 1, numel(Registry));
metric_names = curve_metric_names();
segments = segment_names();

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
    for m = 1:numel(metric_names)
        name = metric_names{m};
        if Acc(i).valid_runs > 0
            Metrics(i).rmse_curve.(name) = sqrt(Acc(i).sse.curve.(name) / Acc(i).valid_runs);
        else
            Metrics(i).rmse_curve.(name) = nan(size(Acc(i).sse.curve.(name)));
        end
        for s = 1:numel(segments)
            segment = segments{s};
            if Acc(i).count.(segment) > 0
                Metrics(i).segment_rmse.(segment).(name) = ...
                    sqrt(Acc(i).sse.segment.(segment).(name) / Acc(i).count.(segment));
            else
                Metrics(i).segment_rmse.(segment).(name) = nan;
            end
        end
    end
    if Acc(i).valid_runs > 0
        Metrics(i).rf_predict_fallback_count_mean = Acc(i).rf_predict_fallback_count / Acc(i).valid_runs;
        Metrics(i).rf_predict_resampled_count_mean = Acc(i).rf_predict_resampled_count / Acc(i).valid_runs;
    end
    if Acc(i).rf_predict_frame_count > 0
        Metrics(i).rf_predict_fallback_fraction = Acc(i).rf_predict_fallback_count / Acc(i).rf_predict_frame_count;
    end
    Metrics(i).max_pos_error_m = Acc(i).max_pos_error_m;
    Metrics(i).max_vel_error_mps = Acc(i).max_vel_error_mps;
    Metrics(i).max_att_error_deg = Acc(i).max_att_error_deg;
    Metrics(i).max_heading_error_deg = Acc(i).max_heading_error_deg;
    Metrics(i).max_cov_trace = Acc(i).max_cov_trace;
    Metrics(i).rf_post_cov_relerr_max = Acc(i).rf_post_cov_relerr_max;
    Metrics(i).failure_messages = Acc(i).failure_messages;
end
end

function write_comparison_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1350, 900]);
colors = lines(numel(Results.metrics));
plot_defs = {
    'pos_m', 'Position RMSE norm / m';
    'vel_mps', 'Velocity RMSE norm / m/s';
    'att_deg', 'Attitude RMSE angle / deg';
    'heading_deg', 'Heading RMSE / deg';
    'ba_mg', 'Accel bias RMSE / mg';
    'bg_degph', 'Gyro bias RMSE / deg/h'};

for p = 1:size(plot_defs, 1)
    ax = subplot(3, 2, p);
    hold(ax, 'on');
    for i = 1:numel(Results.metrics)
        metric_name = plot_defs{p, 1};
        plot(ax, Results.time_vector, Results.metrics(i).rmse_curve.(metric_name), ...
            'LineWidth', 1.5, 'Color', colors(i, :));
    end
    shade_segments(ax, Results.time_vector, Results.outage_mask, [0.75, 0.75, 0.75], 0.35);
    shade_segments(ax, Results.time_vector, Results.recovery_mask, [0.72, 0.84, 1.00], 0.25);
    ylabel(ax, plot_defs{p, 2});
    grid(ax, 'on');
    if p > 4
        xlabel(ax, 'Time / s');
    end
    if p == 1
        legend(ax, {Results.metrics.display_name}, 'Interpreter', 'none', 'Location', 'best');
    end
end
exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_summary(summary_file, Results, exp_name)
fid = fopen(summary_file, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot open summary file: %s', summary_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# GNSS outage 场景 RF-SUF vs CKF 姿态/零偏对比\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- 蒙特卡洛次数：%d\n', Results.mc_runs);
fprintf(fid, '- IMU 频率：%.1f Hz\n', 1 / Results.config.sim.dt_imu);
fprintf(fid, '- GNSS 频率：%.1f Hz，更新次数：%d\n', Results.gnss_update_hz, Results.gnss_update_count);
fprintf(fid, '- GNSS 构造：真值位置/速度 + 零均值白噪声，无量测偏差、无粗差。\n');
fprintf(fid, '- GNSS 位置噪声标准差：[%g, %g, %g] m\n', Results.gnss_pos_std);
fprintf(fid, '- GNSS 速度噪声标准差：[%g, %g, %g] m/s\n', Results.gnss_vel_std);
fprintf(fid, '- outage 更新帧区间：%s；恢复段长度：%d 个 GNSS 更新。\n', ...
    format_ranges(Results.outage_update_ranges), Results.recovery_length_updates);
fprintf(fid, '- RF-SUF-only 设置：关闭 VB，关闭 OC，只保留无重采样点云继承。\n');
if ~isempty(exp_name)
    fprintf(fid, '- 归档编号：[%s](../../experiment_history/artifacts/%s)\n', exp_name, exp_name);
end

write_segment_table(fid, Results, 'full', '全程 RMSE');
write_segment_table(fid, Results, 'outage', 'outage 段 RMSE');
write_segment_table(fid, Results, 'recovery', '恢复段 RMSE');

fprintf(fid, '\n## RF 诊断\n\n');
fprintf(fid, '| 滤波器 | 平均RF fallback帧 | fallback比例 | 平均重采样帧 | 后验协方差相对误差max |\n');
fprintf(fid, '|---|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.3g | %.3g | %.3g | %.6g |\n', ...
        M.display_name, M.rf_predict_fallback_count_mean, M.rf_predict_fallback_fraction, ...
        M.rf_predict_resampled_count_mean, M.rf_post_cov_relerr_max);
end

fprintf(fid, '\n## 结论\n\n');
write_gain_lines(fid, Results, 'full', '全程');
write_gain_lines(fid, Results, 'outage', 'outage 段');
write_gain_lines(fid, Results, 'recovery', '恢复段');
if metric_gain(Results, 'recovery', 'heading_deg') > 0 || ...
        metric_gain(Results, 'recovery', 'att_deg') > 0
    fprintf(fid, '- RF-SUF-only 在恢复段的姿态/heading 指标至少有一项优于 CKF。\n');
else
    fprintf(fid, '- RF-SUF-only 在恢复段姿态/heading 指标没有优于 CKF。\n');
end
fprintf(fid, '- fallback 统计用于确认 RF-SUF-only 是否真正走了无重采样链条。\n');

fprintf(fid, '\n## 图\n\n');
fprintf(fid, '- [gnss_outage_attitude_bias_comparison.png](gnss_outage_attitude_bias_comparison.png)\n');
end

function write_segment_table(fid, Results, segment, title_text)
fprintf(fid, '\n## %s\n\n', title_text);
fprintf(fid, '| 滤波器 | 状态 | 位置(m) | 速度(m/s) | 姿态角(deg) | heading(deg) | 加计零偏(mg) | 陀螺零偏(deg/h) |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    R = M.segment_rmse.(segment);
    fprintf(fid, '| %s | %s | %.6f | %.6f | %.6f | %.6f | %.6f | %.6f |\n', ...
        M.display_name, M.status, R.pos_m, R.vel_mps, R.att_deg, ...
        R.heading_deg, R.ba_mg, R.bg_degph);
end
end

function write_gain_lines(fid, Results, segment, label)
metric_info = {
    'pos_m', '位置';
    'vel_mps', '速度';
    'att_deg', '姿态角';
    'heading_deg', 'heading';
    'ba_mg', '加计零偏';
    'bg_degph', '陀螺零偏'};
parts = cell(1, size(metric_info, 1));
for i = 1:size(metric_info, 1)
    gain = metric_gain(Results, segment, metric_info{i, 1});
    parts{i} = sprintf('%s %.3f%%', metric_info{i, 2}, gain);
end
fprintf(fid, '- %s RF-SUF-only 相对 CKF 的 RMSE 改善率：%s。\n', label, strjoin(parts, '，'));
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
copyfile(mat_file, fullfile(exp_dir, 'gnss_outage_attitude_bias_comparison.mat'));
copyfile(plot_file, fullfile(exp_dir, 'gnss_outage_attitude_bias_comparison.png'));
copyfile(summary_file, fullfile(exp_dir, 'gnss_outage_attitude_bias_comparison.md'));
save(fullfile(exp_dir, 'gnss_outage_attitude_bias_comparison_results.mat'), 'Results');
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

fprintf(fid, '## %s：GNSS outage 场景 RF-SUF-only 姿态/零偏对比 CKF\n\n', exp_name);
fprintf(fid, '- 实验目的：在直接 GNSS 位置/速度修正中加入失锁窗口，检查 RF-SUF-only 是否主要在姿态、heading 和 IMU 零偏这类弱可观状态上体现优势。\n');
fprintf(fid, '- 改动内容：GNSS 量测仍为真值位置/速度加零均值白噪声；加入两个 outage 窗口 %s，恢复段长度 %d 个 GNSS 更新；统计全程、outage 段和恢复段的 p/v、姿态角、heading、加计零偏、陀螺零偏 RMSE。\n', ...
    format_ranges(Results.outage_update_ranges), Results.recovery_length_updates);
fprintf(fid, '- 结果归档：[%s](artifacts/%s)，摘要为 [gnss_outage_attitude_bias_comparison.md](artifacts/%s/gnss_outage_attitude_bias_comparison.md)。\n', ...
    exp_name, exp_name, exp_name);
fprintf(fid, '  - 图：[gnss_outage_attitude_bias_comparison.png](artifacts/%s/gnss_outage_attitude_bias_comparison.png)\n', exp_name);
fprintf(fid, '- 结论：');
write_log_gain_sentence(fid, Results, 'full', '全程');
write_log_gain_sentence(fid, Results, 'outage', 'outage 段');
write_log_gain_sentence(fid, Results, 'recovery', '恢复段');
fprintf(fid, '\n');
if all([Results.metrics.failed_runs] == 0)
    fprintf(fid, '- 发散检查：两种滤波器均未出现运行失败或非有限状态。\n');
else
    fprintf(fid, '- 发散检查：存在失败运行，需查看 MAT 结果中的 failure_messages。\n');
end
fprintf(fid, '- 对推理链的影响：这个实验将“RF 可能在失锁恢复和弱可观状态上获益”的假设转化为可量化指标；若恢复段姿态/零偏仍无优势，则需要考虑非线性伪距/伪距率而不是直接 p/v GNSS。\n');
fprintf(fid, '- 建议下一步：如果 RF-only 仍不占优，下一轮改用伪距/伪距率或启用 OC 做三组对比。\n\n');
end

function write_log_gain_sentence(fid, Results, segment, label)
fprintf(fid, '%s：位置 %.3f%%、速度 %.3f%%、姿态 %.3f%%、heading %.3f%%、加计零偏 %.3f%%、陀螺零偏 %.3f%%；', ...
    label, metric_gain(Results, segment, 'pos_m'), metric_gain(Results, segment, 'vel_mps'), ...
    metric_gain(Results, segment, 'att_deg'), metric_gain(Results, segment, 'heading_deg'), ...
    metric_gain(Results, segment, 'ba_mg'), metric_gain(Results, segment, 'bg_degph'));
end

function gain = metric_gain(Results, segment, metric_name)
names = {Results.metrics.display_name};
ckf_idx = find(strcmp(names, 'CKF-15D'), 1);
rf_idx = find(strcmp(names, 'RF-SUF-only-15D'), 1);
if isempty(ckf_idx) || isempty(rf_idx)
    gain = NaN;
    return;
end
ckf = Results.metrics(ckf_idx).segment_rmse.(segment).(metric_name);
rf = Results.metrics(rf_idx).segment_rmse.(segment).(metric_name);
gain = 100 * (ckf - rf) / ckf;
end

function [outage_mask, recovery_mask] = build_segment_masks(Scene, recovery_length)
N = Scene.N;
outage_mask = false(1, N);
recovery_mask = false(1, N);
ranges = Scene.measurement.outlier_frame_ranges;
for i = 1:size(ranges, 1)
    start_update = max(1, min(numel(Scene.sar_frame_indices), ranges(i, 1)));
    end_update = max(1, min(numel(Scene.sar_frame_indices), ranges(i, 2)));
    start_idx = Scene.sar_frame_indices(start_update);
    end_idx = Scene.sar_frame_indices(end_update);
    outage_mask(start_idx:end_idx) = true;
    rec_start_update = end_update + 1;
    rec_end_update = min(numel(Scene.sar_frame_indices), end_update + recovery_length);
    if rec_start_update <= rec_end_update
        rec_start_idx = Scene.sar_frame_indices(rec_start_update);
        rec_end_idx = Scene.sar_frame_indices(rec_end_update);
        recovery_mask(rec_start_idx:rec_end_idx) = true;
    end
end
recovery_mask(outage_mask) = false;
end

function ranges = update_ranges_to_time_ranges(Scene, update_ranges)
ranges = zeros(size(update_ranges));
for i = 1:size(update_ranges, 1)
    start_update = max(1, min(numel(Scene.sar_frame_indices), update_ranges(i, 1)));
    end_update = max(1, min(numel(Scene.sar_frame_indices), update_ranges(i, 2)));
    ranges(i, :) = [Scene.time_vector(Scene.sar_frame_indices(start_update)), ...
        Scene.time_vector(Scene.sar_frame_indices(end_update))];
end
end

function ranges = recovery_ranges_to_time_ranges(Scene, update_ranges, recovery_length)
ranges = zeros(size(update_ranges));
for i = 1:size(update_ranges, 1)
    end_update = max(1, min(numel(Scene.sar_frame_indices), update_ranges(i, 2)));
    rec_start_update = end_update + 1;
    rec_end_update = min(numel(Scene.sar_frame_indices), end_update + recovery_length);
    if rec_start_update <= rec_end_update
        ranges(i, :) = [Scene.time_vector(Scene.sar_frame_indices(rec_start_update)), ...
            Scene.time_vector(Scene.sar_frame_indices(rec_end_update))];
    else
        ranges(i, :) = [NaN, NaN];
    end
end
end

function shade_segments(ax, time_vector, mask, color, alpha)
if ~any(mask)
    return;
end
yl = ylim(ax);
runs = contiguous_time_runs(time_vector, find(mask));
for r = 1:size(runs, 1)
    patch(ax, [runs(r, 1), runs(r, 2), runs(r, 2), runs(r, 1)], ...
        [yl(1), yl(1), yl(2), yl(2)], color, 'FaceAlpha', alpha, ...
        'EdgeColor', 'none', 'HandleVisibility', 'off');
end
children = get(ax, 'Children');
set(ax, 'Children', flipud(children));
ylim(ax, yl);
end

function runs = contiguous_time_runs(time_vector, idx)
idx = unique(idx(:)');
dt = median(diff(time_vector));
breaks = [1, find(diff(idx) > 1) + 1, numel(idx) + 1];
runs = zeros(numel(breaks) - 1, 2);
for i = 1:numel(breaks) - 1
    a = breaks(i);
    b = breaks(i + 1) - 1;
    runs(i, :) = [time_vector(idx(a)) - 0.5 * dt, time_vector(idx(b)) + 0.5 * dt];
end
end

function angle_deg = rotation_angle_deg(R)
c = max(min((trace(R) - 1) / 2, 1), -1);
angle_deg = acos(c) * 180 / pi;
end

function yaw = local_yaw(R)
yaw = atan2(R(2, 1), R(1, 1));
end

function y = wrap_to_pi(x)
y = mod(x + pi, 2 * pi) - pi;
end

function names = curve_metric_names()
names = {'pos_m', 'vel_mps', 'att_deg', 'heading_deg', 'ba_mg', 'bg_degph'};
end

function names = segment_names()
names = {'full', 'outage', 'recovery'};
end

function text = format_ranges(ranges)
parts = cell(1, size(ranges, 1));
for i = 1:size(ranges, 1)
    parts{i} = sprintf('[%d,%d]', ranges(i, 1), ranges(i, 2));
end
text = strjoin(parts, ', ');
end

function ensure_dir(path_name)
if exist(path_name, 'dir') ~= 7
    mkdir(path_name);
end
end
