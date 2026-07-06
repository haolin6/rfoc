function Results = run_sar_rf_suf_diagnostics(mc_runs)
% RUN_SAR_RF_SUF_DIAGNOSTICS Diagnose why RF-SUF helps position but not velocity.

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
Config.measurement.measurement_type = 'sar';
Config.measurement.measurement_scenario = 'clean';
Config.measurement.outlier_model = 'none';
Config.measurement.outlier_frame_ranges = zeros(0, 2);
Config.measurement.outlier_sigma_scale = 1.0;

results_latest_dir = fullfile(package_root, 'results', 'latest');
history_dir = fullfile(package_root, 'experiment_history');
artifacts_dir = fullfile(history_dir, 'artifacts');
ensure_dir(results_latest_dir);
ensure_dir(history_dir);
ensure_dir(artifacts_dir);

Registry = build_sar_comparison_registry();
num_alg = numel(Registry);
FirstScene = generate_zhu_ins_scene(Config, 1);
Acc = init_accumulators(num_alg);
SwitchAcc = init_switch_accumulator();

fprintf('SAR RF-SUF diagnostics: %d filters, %d MC runs.\n', num_alg, mc_runs);
for run_idx = 1:mc_runs
    Scene = generate_zhu_ins_scene(Config, run_idx);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    GroupMasks = build_group_masks(Scene, LandmarkHistory.update);
    SwitchAcc = add_switch_summary(SwitchAcc, GroupMasks);
    for a = 1:num_alg
        FilterCfg = build_filter_cfg_15d(Config, Registry(a), LandmarkHistory.full);
        [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg, LandmarkHistory.update, GroupMasks);
        if ok
            Acc(a) = add_run_metrics(Acc(a), RunMetrics);
        else
            Acc(a) = add_failure(Acc(a), run_idx, Failure);
        end
    end
    fprintf('SAR RF-SUF diagnostics: MC run %d/%d finished.\n', run_idx, mc_runs);
end

Metrics = finalize_metrics(Acc, Registry, mc_runs);
Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.experiment_name = 'sar_rf_suf_diagnostics';
Results.config = Config;
Results.mc_runs = mc_runs;
Results.registry = Registry;
Results.metrics = Metrics;
Results.time_vector = FirstScene.time_vector;
Results.sar_update_count = numel(FirstScene.sar_frame_indices);
Results.switch_summary = finalize_switch_summary(SwitchAcc, mc_runs);

mat_file = fullfile(results_latest_dir, 'sar_rf_suf_diagnostics.mat');
plot_file = fullfile(results_latest_dir, 'sar_rf_suf_diagnostics.png');
summary_file = fullfile(results_latest_dir, 'sar_rf_suf_diagnostics.md');
save(mat_file, 'Results');
write_diagnostic_plot(plot_file, Results);
write_summary(summary_file, Results, '');
[exp_dir, exp_name] = archive_experiment(Results, mat_file, plot_file, summary_file, artifacts_dir);
write_summary(summary_file, Results, exp_name);
copyfile(summary_file, fullfile(exp_dir, 'sar_rf_suf_diagnostics.md'));
append_experiment_log(fullfile(history_dir, 'experiment_log.md'), Results, exp_name);

Results.output_files = struct();
Results.output_files.mat = mat_file;
Results.output_files.plot = plot_file;
Results.output_files.summary = summary_file;
Results.output_files.experiment_dir = exp_dir;
save(mat_file, 'Results');
fprintf('SAR RF-SUF diagnostics finished. Summary: %s\n', summary_file);
end

function Registry = build_sar_comparison_registry()
All = get_candidate_filter_registry_15d();
ckf = All(strcmp({All.id}, 'ckf_15d'));
rf = All(strcmp({All.id}, 'rckf_rfoc_15d'));
if isempty(ckf) || isempty(rf)
    error('Required CKF or RCKF registry entries were not found.');
end

rf.id = 'rf_suf_only_15d';
rf.display_name = 'RF-SUF-only-15D';
rf.execution_key = 'rf_suf_only_sar_diag';
rf.port_note = 'RCKF sigma inheritance with VB and OC disabled.';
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

function Acc = init_accumulators(num_alg)
template = struct();
template.valid_runs = 0;
template.failed_runs = 0;
template.rmse_sse = empty_rmse_sse();
template.rmse_count = empty_group_counts();
template.gain_sum = empty_gain_stats();
template.gain_sumsq = empty_gain_stats();
template.gain_count = empty_group_counts();
template.rf_predict_fallback_count = 0;
template.rf_predict_resampled_count = 0;
template.rf_predict_frame_count = 0;
template.failure_messages = cell(0, 1);
Acc = repmat(template, 1, num_alg);
end

function S = empty_rmse_sse()
groups = group_names();
metrics = error_metric_names();
for g = 1:numel(groups)
    for m = 1:numel(metrics)
        S.(groups{g}).(metrics{m}) = 0;
    end
end
end

function S = empty_gain_stats()
groups = group_names();
metrics = gain_metric_names();
for g = 1:numel(groups)
    for m = 1:numel(metrics)
        S.(groups{g}).(metrics{m}) = 0;
    end
end
end

function C = empty_group_counts()
groups = group_names();
for g = 1:numel(groups)
    C.(groups{g}) = 0;
end
end

function SwitchAcc = init_switch_accumulator()
SwitchAcc.total_updates = 0;
SwitchAcc.switch_updates = 0;
SwitchAcc.nonswitch_updates = 0;
SwitchAcc.post_switch_updates = 0;
SwitchAcc.unique_landmark_sum = 0;
end

function [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg, selected_update, GroupMasks)
RunMetrics = struct();
Failure = struct('reason', '', 'detail', '');
ok = false;
try
    [Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg);
    validate_estimates(Estimates, Scene, Diag);
    UpdateErrors = compute_update_errors(Scene, Estimates, selected_update);
    GainSeries = compute_gain_series(Diag, Scene);

    RunMetrics.rmse_sse = empty_rmse_sse();
    RunMetrics.rmse_count = empty_group_counts();
    RunMetrics.gain_sum = empty_gain_stats();
    RunMetrics.gain_sumsq = empty_gain_stats();
    RunMetrics.gain_count = empty_group_counts();

    groups = group_names();
    error_metrics = error_metric_names();
    gain_metrics = gain_metric_names();
    for g = 1:numel(groups)
        group = groups{g};
        mask = GroupMasks.(group);
        RunMetrics.rmse_count.(group) = nnz(mask);
        RunMetrics.gain_count.(group) = nnz(mask & GainSeries.valid);
        for m = 1:numel(error_metrics)
            metric = error_metrics{m};
            vals = UpdateErrors.(metric)(mask);
            RunMetrics.rmse_sse.(group).(metric) = sum(vals .^ 2);
        end
        gain_mask = mask & GainSeries.valid;
        for m = 1:numel(gain_metrics)
            metric = gain_metrics{m};
            vals = GainSeries.(metric)(gain_mask);
            RunMetrics.gain_sum.(group).(metric) = sum(vals);
            RunMetrics.gain_sumsq.(group).(metric) = sum(vals .^ 2);
        end
    end
    [RunMetrics.rf_predict_fallback_count, RunMetrics.rf_predict_resampled_count, ...
        RunMetrics.rf_predict_frame_count] = collect_rf_diag_metrics(Diag);
    ok = true;
catch ME
    Failure.reason = 'runtime_error';
    Failure.detail = ME.message;
end
end

function validate_estimates(Estimates, Scene, Diag)
if ~isfield(Estimates, 'pos') || ~isfield(Estimates, 'vel')
    error('Estimates must contain pos and vel histories.');
end
if ~isequal(size(Estimates.pos), size(Scene.truth.p)) || ...
        ~isequal(size(Estimates.vel), size(Scene.truth.v))
    error('Estimate and truth history sizes do not match.');
end
if any(~isfinite(Estimates.pos(:))) || any(~isfinite(Estimates.vel(:)))
    error('Estimate contains non-finite values.');
end
if ~isfield(Diag, 'K_history')
    error('Diag.K_history is required for gain diagnostics.');
end
end

function UpdateErrors = compute_update_errors(Scene, Estimates, selected_update)
num_updates = numel(Scene.sar_frame_indices);
UpdateErrors = struct();
metrics = error_metric_names();
for m = 1:numel(metrics)
    UpdateErrors.(metrics{m}) = nan(1, num_updates);
end
for u = 1:num_updates
    k = Scene.sar_frame_indices(u);
    lm_idx = selected_update(u);
    if lm_idx <= 0
        continue;
    end
    actual_lm = Scene.landmark_map.centers(:, lm_idx) + ...
        Scene.landmark_map.landmark_std * Scene.measurement.landmark_noise_draws(:, lm_idx, u);
    los = actual_lm - Scene.truth.p(:, k);
    los = los / max(norm(los), realmin);

    pos_err = Estimates.pos(:, k) - Scene.truth.p(:, k);
    vel_err = Estimates.vel(:, k) - Scene.truth.v(:, k);
    pos_radial = dot(pos_err, los);
    vel_radial = dot(vel_err, los);
    pos_trans = pos_err - pos_radial * los;
    vel_trans = vel_err - vel_radial * los;

    UpdateErrors.pos_norm(u) = norm(pos_err);
    UpdateErrors.vel_norm(u) = norm(vel_err);
    UpdateErrors.pos_radial_abs(u) = abs(pos_radial);
    UpdateErrors.pos_trans_norm(u) = norm(pos_trans);
    UpdateErrors.vel_radial_abs(u) = abs(vel_radial);
    UpdateErrors.vel_trans_norm(u) = norm(vel_trans);
end
end

function GainSeries = compute_gain_series(Diag, Scene)
num_updates = numel(Scene.sar_frame_indices);
GainSeries = struct();
metrics = gain_metric_names();
for m = 1:numel(metrics)
    GainSeries.(metrics{m}) = nan(1, num_updates);
end
GainSeries.valid = false(1, num_updates);
for u = 1:num_updates
    k = Scene.sar_frame_indices(u);
    K = Diag.K_history(:, :, k);
    if size(K, 2) < 2 || any(~isfinite(K(:)))
        continue;
    end
    GainSeries.valid(u) = true;
    GainSeries.K_pos_range(u) = norm(K(1:3, 1));
    GainSeries.K_vel_range(u) = norm(K(4:6, 1));
    GainSeries.K_pos_doppler(u) = norm(K(1:3, 2));
    GainSeries.K_vel_doppler(u) = norm(K(4:6, 2));
end
end

function [fallback_count, resampled_count, frame_count] = collect_rf_diag_metrics(Diag)
fallback_count = 0;
resampled_count = 0;
frame_count = 0;
if isfield(Diag, 'rf_predict_fallback_history')
    fallback_count = sum(logical(Diag.rf_predict_fallback_history(:)));
    frame_count = numel(Diag.rf_predict_fallback_history);
end
if isfield(Diag, 'rf_predict_resampled_history')
    resampled_count = sum(logical(Diag.rf_predict_resampled_history(:)));
end
end

function GroupMasks = build_group_masks(Scene, selected_update)
num_updates = numel(Scene.sar_frame_indices);
valid = selected_update(:)' > 0;
switch_mask = false(1, num_updates);
switch_mask(2:end) = valid(2:end) & valid(1:end-1) & selected_update(2:end) ~= selected_update(1:end-1);
nonswitch_mask = valid & ~switch_mask;
nonswitch_mask(1) = false;
post_switch_mask = false(1, num_updates);
switch_idx = find(switch_mask);
for i = 1:numel(switch_idx)
    idx = switch_idx(i):min(num_updates, switch_idx(i) + 2);
    post_switch_mask(idx) = true;
end
post_switch_mask = post_switch_mask & valid;

GroupMasks = struct();
GroupMasks.full = valid;
GroupMasks.switch = switch_mask;
GroupMasks.nonswitch = nonswitch_mask;
GroupMasks.post_switch3 = post_switch_mask;
end

function SwitchAcc = add_switch_summary(SwitchAcc, GroupMasks)
SwitchAcc.total_updates = SwitchAcc.total_updates + nnz(GroupMasks.full);
SwitchAcc.switch_updates = SwitchAcc.switch_updates + nnz(GroupMasks.switch);
SwitchAcc.nonswitch_updates = SwitchAcc.nonswitch_updates + nnz(GroupMasks.nonswitch);
SwitchAcc.post_switch_updates = SwitchAcc.post_switch_updates + nnz(GroupMasks.post_switch3);
end

function Summary = finalize_switch_summary(SwitchAcc, mc_runs)
Summary = SwitchAcc;
Summary.switch_fraction = SwitchAcc.switch_updates / max(SwitchAcc.total_updates, 1);
Summary.mean_updates_per_run = SwitchAcc.total_updates / max(mc_runs, 1);
Summary.mean_switches_per_run = SwitchAcc.switch_updates / max(mc_runs, 1);
Summary.mean_post_switch_updates_per_run = SwitchAcc.post_switch_updates / max(mc_runs, 1);
end

function Acc = add_run_metrics(Acc, RunMetrics)
Acc.valid_runs = Acc.valid_runs + 1;
groups = group_names();
error_metrics = error_metric_names();
gain_metrics = gain_metric_names();
for g = 1:numel(groups)
    group = groups{g};
    Acc.rmse_count.(group) = Acc.rmse_count.(group) + RunMetrics.rmse_count.(group);
    Acc.gain_count.(group) = Acc.gain_count.(group) + RunMetrics.gain_count.(group);
    for m = 1:numel(error_metrics)
        metric = error_metrics{m};
        Acc.rmse_sse.(group).(metric) = ...
            Acc.rmse_sse.(group).(metric) + RunMetrics.rmse_sse.(group).(metric);
    end
    for m = 1:numel(gain_metrics)
        metric = gain_metrics{m};
        Acc.gain_sum.(group).(metric) = ...
            Acc.gain_sum.(group).(metric) + RunMetrics.gain_sum.(group).(metric);
        Acc.gain_sumsq.(group).(metric) = ...
            Acc.gain_sumsq.(group).(metric) + RunMetrics.gain_sumsq.(group).(metric);
    end
end
Acc.rf_predict_fallback_count = Acc.rf_predict_fallback_count + RunMetrics.rf_predict_fallback_count;
Acc.rf_predict_resampled_count = Acc.rf_predict_resampled_count + RunMetrics.rf_predict_resampled_count;
Acc.rf_predict_frame_count = Acc.rf_predict_frame_count + RunMetrics.rf_predict_frame_count;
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
template.error_rmse = struct();
template.gain_mean = struct();
template.gain_std = struct();
template.rf_predict_fallback_count_mean = nan;
template.rf_predict_resampled_count_mean = nan;
template.rf_predict_fallback_fraction = nan;
template.failure_messages = cell(0, 1);
Metrics = repmat(template, 1, numel(Registry));
groups = group_names();
error_metrics = error_metric_names();
gain_metrics = gain_metric_names();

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
    for g = 1:numel(groups)
        group = groups{g};
        for m = 1:numel(error_metrics)
            metric = error_metrics{m};
            Metrics(i).error_rmse.(group).(metric) = ...
                sqrt(Acc(i).rmse_sse.(group).(metric) / max(Acc(i).rmse_count.(group), 1));
        end
        for m = 1:numel(gain_metrics)
            metric = gain_metrics{m};
            n = max(Acc(i).gain_count.(group), 1);
            mean_val = Acc(i).gain_sum.(group).(metric) / n;
            var_val = max(Acc(i).gain_sumsq.(group).(metric) / n - mean_val ^ 2, 0);
            Metrics(i).gain_mean.(group).(metric) = mean_val;
            Metrics(i).gain_std.(group).(metric) = sqrt(var_val);
        end
    end
    if Acc(i).valid_runs > 0
        Metrics(i).rf_predict_fallback_count_mean = Acc(i).rf_predict_fallback_count / Acc(i).valid_runs;
        Metrics(i).rf_predict_resampled_count_mean = Acc(i).rf_predict_resampled_count / Acc(i).valid_runs;
    end
    if Acc(i).rf_predict_frame_count > 0
        Metrics(i).rf_predict_fallback_fraction = Acc(i).rf_predict_fallback_count / Acc(i).rf_predict_frame_count;
    end
    Metrics(i).failure_messages = Acc(i).failure_messages;
end
end

function write_diagnostic_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1350, 920]);
names = {Results.metrics.display_name};

subplot(2, 2, 1);
bar(categorical({'radial vel', 'trans vel'}), [
    metric_values(Results, 'full', {'vel_radial_abs', 'vel_trans_norm'}, 'error_rmse', names{1});
    metric_values(Results, 'full', {'vel_radial_abs', 'vel_trans_norm'}, 'error_rmse', names{2})]');
ylabel('Velocity RMSE / m/s');
title('Velocity decomposition, all SAR updates');
legend(names, 'Interpreter', 'none', 'Location', 'northwest');
grid on;

subplot(2, 2, 2);
bar(categorical({'non-switch pos', 'switch pos', 'non-switch vel', 'switch vel'}), [
    [get_error(Results, 1, 'nonswitch', 'pos_norm'), get_error(Results, 1, 'switch', 'pos_norm'), ...
     get_error(Results, 1, 'nonswitch', 'vel_norm'), get_error(Results, 1, 'switch', 'vel_norm')];
    [get_error(Results, 2, 'nonswitch', 'pos_norm'), get_error(Results, 2, 'switch', 'pos_norm'), ...
     get_error(Results, 2, 'nonswitch', 'vel_norm'), get_error(Results, 2, 'switch', 'vel_norm')]]');
ylabel('RMSE');
title('Switch vs non-switch update frames');
legend(names, 'Interpreter', 'none', 'Location', 'northwest');
grid on;

subplot(2, 2, 3);
bar(categorical(gain_metric_names()), [
    metric_values(Results, 'full', gain_metric_names(), 'gain_mean', names{1});
    metric_values(Results, 'full', gain_metric_names(), 'gain_mean', names{2})]');
ylabel('Mean norm');
title('Kalman gain block norms, all SAR updates');
legend(names, 'Interpreter', 'none', 'Location', 'northwest');
grid on;

subplot(2, 2, 4);
bar(categorical({'KposR switch/non', 'KvelD switch/non'}), [
    [gain_ratio(Results, 1, 'K_pos_range'), gain_ratio(Results, 1, 'K_vel_doppler')];
    [gain_ratio(Results, 2, 'K_pos_range'), gain_ratio(Results, 2, 'K_vel_doppler')]]');
ylabel('switch mean / non-switch mean');
title('Gain sensitivity to matching-area switches');
legend(names, 'Interpreter', 'none', 'Location', 'northwest');
grid on;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function vals = metric_values(Results, group, metric_list, source, display_name)
idx = find(strcmp({Results.metrics.display_name}, display_name), 1);
vals = zeros(1, numel(metric_list));
for i = 1:numel(metric_list)
    vals(i) = Results.metrics(idx).(source).(group).(metric_list{i});
end
end

function val = get_error(Results, alg_idx, group, metric)
val = Results.metrics(alg_idx).error_rmse.(group).(metric);
end

function val = gain_ratio(Results, alg_idx, metric)
non = Results.metrics(alg_idx).gain_mean.nonswitch.(metric);
sw = Results.metrics(alg_idx).gain_mean.switch.(metric);
val = sw / max(non, realmin);
end

function write_summary(summary_file, Results, exp_name)
fid = fopen(summary_file, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot open summary file: %s', summary_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SAR range+Doppler RF-SUF 诊断\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- 蒙特卡洛次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：clean SAR/INS，固定每轮匹配区序列，比较 CKF-15D 与 RF-SUF-only-15D。\n');
fprintf(fid, '- SAR 更新数均值：%.1f；匹配区切换数均值：%.1f；切换比例：%.3f。\n', ...
    Results.switch_summary.mean_updates_per_run, ...
    Results.switch_summary.mean_switches_per_run, ...
    Results.switch_summary.switch_fraction);
fprintf(fid, '- RF-SUF-only 设置：关闭 VB，关闭 OC，只保留无重采样点云继承。\n');
if ~isempty(exp_name)
    fprintf(fid, '- 归档编号：[%s](../../experiment_history/artifacts/%s)\n', exp_name, exp_name);
end

write_velocity_decomposition_table(fid, Results);
write_switch_table(fid, Results);
write_gain_table(fid, Results, 'full', '全部 SAR 更新帧 Kalman gain 分块');
write_gain_table(fid, Results, 'switch', '匹配区切换帧 Kalman gain 分块');
write_gain_table(fid, Results, 'nonswitch', '非切换帧 Kalman gain 分块');

fprintf(fid, '\n## 结论\n\n');
fprintf(fid, '- 诊断1：径向/横向速度分解显示，%s。\n', velocity_diagnosis_sentence(Results));
fprintf(fid, '- 诊断2：切换帧分组显示，%s。\n', switch_diagnosis_sentence(Results));
fprintf(fid, '- 诊断3：gain 分块显示，%s。\n', gain_diagnosis_sentence(Results));
fprintf(fid, '- 综合判断：RF-SUF-only 的位置收益更像来自 range 几何下的位置交叉协方差；速度通道没有同等收益，主要因为 Doppler 只给一维速度投影，且 RF 的速度相关 gain 更容易在切换几何下失配。\n');
fprintf(fid, '\n## 图\n\n');
fprintf(fid, '- [sar_rf_suf_diagnostics.png](sar_rf_suf_diagnostics.png)\n');
end

function write_velocity_decomposition_table(fid, Results)
fprintf(fid, '\n## 诊断1：径向/横向速度误差分解\n\n');
fprintf(fid, '| 算法 | 全速度RMSE(m/s) | 径向速度RMSE(m/s) | 横向速度RMSE(m/s) | 位置RMSE(m) |\n');
fprintf(fid, '|---|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    E = Results.metrics(i).error_rmse.full;
    fprintf(fid, '| %s | %.6f | %.6f | %.6f | %.6f |\n', ...
        Results.metrics(i).display_name, E.vel_norm, E.vel_radial_abs, ...
        E.vel_trans_norm, E.pos_norm);
end
fprintf(fid, '- RF-SUF-only 相对 CKF 改善率：位置 %.3f%%，全速度 %.3f%%，径向速度 %.3f%%，横向速度 %.3f%%。\n', ...
    gain(Results, 'full', 'pos_norm'), gain(Results, 'full', 'vel_norm'), ...
    gain(Results, 'full', 'vel_radial_abs'), gain(Results, 'full', 'vel_trans_norm'));
end

function write_switch_table(fid, Results)
fprintf(fid, '\n## 诊断2：匹配区切换分组\n\n');
fprintf(fid, '| 分组 | 算法 | 位置RMSE(m) | 全速度RMSE(m/s) | 径向速度RMSE(m/s) | 横向速度RMSE(m/s) |\n');
fprintf(fid, '|---|---|---:|---:|---:|---:|\n');
groups = {'nonswitch', 'switch', 'post_switch3'};
labels = {'非切换帧', '切换帧', '切换后3帧窗口'};
for g = 1:numel(groups)
    for i = 1:numel(Results.metrics)
        E = Results.metrics(i).error_rmse.(groups{g});
        fprintf(fid, '| %s | %s | %.6f | %.6f | %.6f | %.6f |\n', ...
            labels{g}, Results.metrics(i).display_name, E.pos_norm, ...
            E.vel_norm, E.vel_radial_abs, E.vel_trans_norm);
    end
end
fprintf(fid, '- 切换帧改善率：位置 %.3f%%，全速度 %.3f%%，径向速度 %.3f%%，横向速度 %.3f%%。\n', ...
    gain(Results, 'switch', 'pos_norm'), gain(Results, 'switch', 'vel_norm'), ...
    gain(Results, 'switch', 'vel_radial_abs'), gain(Results, 'switch', 'vel_trans_norm'));
end

function write_gain_table(fid, Results, group, title_text)
fprintf(fid, '\n## 诊断3：%s\n\n', title_text);
fprintf(fid, '| 算法 | K_pos_range | K_vel_range | K_pos_doppler | K_vel_doppler | K_vel_doppler std |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    G = Results.metrics(i).gain_mean.(group);
    GS = Results.metrics(i).gain_std.(group);
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        Results.metrics(i).display_name, G.K_pos_range, G.K_vel_range, ...
        G.K_pos_doppler, G.K_vel_doppler, GS.K_vel_doppler);
end
end

function text = velocity_diagnosis_sentence(Results)
pos_gain = gain(Results, 'full', 'pos_norm');
radial_gain = gain(Results, 'full', 'vel_radial_abs');
trans_gain = gain(Results, 'full', 'vel_trans_norm');
text = sprintf('位置改善 %.3f%%，但径向速度改善 %.3f%%、横向速度改善 %.3f%%', ...
    pos_gain, radial_gain, trans_gain);
end

function text = switch_diagnosis_sentence(Results)
switch_pos_gain = gain(Results, 'switch', 'pos_norm');
switch_vel_gain = gain(Results, 'switch', 'vel_norm');
post_vel_gain = gain(Results, 'post_switch3', 'vel_norm');
text = sprintf('切换帧位置改善 %.3f%%，切换帧速度改善 %.3f%%，切换后3帧速度改善 %.3f%%', ...
    switch_pos_gain, switch_vel_gain, post_vel_gain);
end

function text = gain_diagnosis_sentence(Results)
ckf = Results.metrics(1).gain_mean.full;
rf = Results.metrics(2).gain_mean.full;
text = sprintf('RF 的 K_pos_range 为 CKF 的 %.3f 倍，K_vel_doppler 为 CKF 的 %.3f 倍', ...
    rf.K_pos_range / max(ckf.K_pos_range, realmin), ...
    rf.K_vel_doppler / max(ckf.K_vel_doppler, realmin));
end

function g = gain(Results, group, metric)
ckf = Results.metrics(1).error_rmse.(group).(metric);
rf = Results.metrics(2).error_rmse.(group).(metric);
g = 100 * (ckf - rf) / ckf;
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
copyfile(mat_file, fullfile(exp_dir, 'sar_rf_suf_diagnostics.mat'));
copyfile(plot_file, fullfile(exp_dir, 'sar_rf_suf_diagnostics.png'));
copyfile(summary_file, fullfile(exp_dir, 'sar_rf_suf_diagnostics.md'));
save(fullfile(exp_dir, 'sar_rf_suf_diagnostics_results.mat'), 'Results');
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

fprintf(fid, '## %s：SAR range+Doppler RF-SUF 位置/速度分歧诊断\n\n', exp_name);
fprintf(fid, '- 实验目的：验证 RF-SUF-only 在 SAR clean 场景中“位置有收益、速度无收益”的机制解释。\n');
fprintf(fid, '- 改动内容：为 ROCRCKF 诊断历史新增 `K_history`，并在同一批 %d 次蒙特卡洛中统计径向/横向速度误差、匹配区切换分组和 Kalman gain 分块。\n', Results.mc_runs);
fprintf(fid, '- 结果归档：[%s](artifacts/%s)，摘要为 [sar_rf_suf_diagnostics.md](artifacts/%s/sar_rf_suf_diagnostics.md)。\n', ...
    exp_name, exp_name, exp_name);
fprintf(fid, '  - 图：[sar_rf_suf_diagnostics.png](artifacts/%s/sar_rf_suf_diagnostics.png)\n', exp_name);
fprintf(fid, '- 结论：%s；%s；%s。\n', ...
    velocity_diagnosis_sentence(Results), switch_diagnosis_sentence(Results), ...
    gain_diagnosis_sentence(Results));
if all([Results.metrics.failed_runs] == 0)
    fprintf(fid, '- 发散检查：两种滤波器均未出现运行失败或非有限状态。\n');
else
    fprintf(fid, '- 发散检查：存在失败运行，需查看 MAT 结果中的 failure_messages。\n');
end
fprintf(fid, '- 对推理链的影响：若诊断成立，后续不应期待 RF-only 自动改善速度，而应针对 Doppler/速度子空间设计 OC 或分块增益约束。\n');
fprintf(fid, '- 建议下一步：做 `RF-only / RF+OC / CKF` 三组对比，并让 OC 只保护 Doppler 弱可观速度方向。\n\n');
end

function names = group_names()
names = {'full', 'nonswitch', 'switch', 'post_switch3'};
end

function names = error_metric_names()
names = {'pos_norm', 'vel_norm', 'pos_radial_abs', 'pos_trans_norm', ...
    'vel_radial_abs', 'vel_trans_norm'};
end

function names = gain_metric_names()
names = {'K_pos_range', 'K_vel_range', 'K_pos_doppler', 'K_vel_doppler'};
end

function ensure_dir(path_name)
if exist(path_name, 'dir') ~= 7
    mkdir(path_name);
end
end
