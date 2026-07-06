function Results = run_sar_rf_oc_weight_validation(mc_runs)
% RUN_SAR_RF_OC_WEIGHT_VALIDATION Validate SAR RF-SUF OC weight designs.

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

Registry = build_validation_registry();
num_alg = numel(Registry);
FirstScene = generate_zhu_ins_scene(Config, 1);
Acc = init_accumulators(num_alg, FirstScene.N);
SwitchAcc = init_switch_accumulator();

fprintf('SAR RF OC weight validation: %d filters, %d MC runs.\n', num_alg, mc_runs);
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
    fprintf('SAR RF OC weight validation: MC run %d/%d finished.\n', run_idx, mc_runs);
end

Metrics = finalize_metrics(Acc, Registry, mc_runs);
Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.experiment_name = 'sar_rf_oc_weight_validation';
Results.config = Config;
Results.mc_runs = mc_runs;
Results.registry = Registry;
Results.metrics = Metrics;
Results.time_vector = FirstScene.time_vector;
Results.sar_update_count = numel(FirstScene.sar_frame_indices);
Results.switch_summary = finalize_switch_summary(SwitchAcc, mc_runs);
Results.selected_oc_weights = [zeros(3, 1); ones(3, 1); zeros(9, 1)];
Results.geometry_oc_note = 'GeomOC uses block-normalized diag(H^T R_used^{-1} H) over position and velocity blocks.';

mat_file = fullfile(results_latest_dir, 'sar_rf_oc_weight_validation.mat');
plot_file = fullfile(results_latest_dir, 'sar_rf_oc_weight_validation.png');
full_rmse_plot_file = fullfile(results_latest_dir, 'sar_rf_oc_weight_validation_full_rmse.png');
summary_file = fullfile(results_latest_dir, 'sar_rf_oc_weight_validation.md');
save(mat_file, 'Results');
write_validation_plot(plot_file, Results);
write_full_rmse_plot(full_rmse_plot_file, Results);
write_summary(summary_file, Results, '');
[exp_dir, exp_name] = archive_experiment(Results, mat_file, plot_file, full_rmse_plot_file, summary_file, artifacts_dir);
write_summary(summary_file, Results, exp_name);
copyfile(summary_file, fullfile(exp_dir, 'sar_rf_oc_weight_validation.md'));
append_experiment_log(fullfile(history_dir, 'experiment_log.md'), Results, exp_name);

Results.output_files = struct();
Results.output_files.mat = mat_file;
Results.output_files.plot = plot_file;
Results.output_files.full_rmse_plot = full_rmse_plot_file;
Results.output_files.summary = summary_file;
Results.output_files.experiment_dir = exp_dir;
save(mat_file, 'Results');
fprintf('SAR RF OC weight validation finished. Summary: %s\n', summary_file);
end

function Registry = build_validation_registry()
All = get_candidate_filter_registry_15d();
ckf = All(strcmp({All.id}, 'ckf_15d'));
rf = All(strcmp({All.id}, 'rckf_rfoc_15d'));
if isempty(ckf) || isempty(rf)
    error('Required CKF or RCKF registry entries were not found.');
end

rf_only = rf;
rf_only.id = 'rf_suf_only_15d';
rf_only.display_name = 'RF-SUF-only-15D';
rf_only.execution_key = 'rf_suf_only_sar';
rf_only.port_note = 'RCKF sigma inheritance with VB and OC disabled.';
rf_only.required_baseline = false;
rf_only.overrides = base_rf_overrides(false, []);

rf_vel_oc = rf;
rf_vel_oc.id = 'rf_suf_veloc_15d';
rf_vel_oc.display_name = 'RF-SUF+VelOC-15D';
rf_vel_oc.execution_key = 'rf_suf_veloc_sar';
rf_vel_oc.port_note = 'RCKF sigma inheritance with velocity-only OC weights.';
rf_vel_oc.required_baseline = false;
rf_vel_oc.overrides = base_rf_overrides(true, [zeros(3, 1); ones(3, 1); zeros(9, 1)], 'fixed');

rf_geom_oc = rf;
rf_geom_oc.id = 'rf_suf_geomoc_15d';
rf_geom_oc.display_name = 'RF-SUF+GeomOC-15D';
rf_geom_oc.execution_key = 'rf_suf_geomoc_sar';
rf_geom_oc.port_note = 'RCKF sigma inheritance with Jacobian geometry-adaptive PV OC weights.';
rf_geom_oc.required_baseline = false;
rf_geom_oc.overrides = base_rf_overrides(true, [], 'sar_geometry_jacobian');

Registry = [ckf, rf_only, rf_vel_oc, rf_geom_oc];
end

function overrides = base_rf_overrides(use_oc, obs_weights, obs_weight_mode)
if nargin < 3 || isempty(obs_weight_mode)
    obs_weight_mode = 'fixed';
end
overrides = struct();
overrides.rocrckf = struct();
overrides.rocrckf.force_resampling_free = true;
overrides.rocrckf.force_observability_constraint = logical(use_oc);
overrides.rocrckf.force_vb_outlier = false;
overrides.rocrckf.radar_nominal_scale = 1.0;
overrides.rocrckf.geom_scale = 1.0;
overrides.rocrckf.nominal_scale = 1.0;
overrides.rocrckf.obs_weight_mode = obs_weight_mode;
overrides.rocrckf.obs_geometry_max_weight = 1.0;
if ~isempty(obs_weights)
    overrides.rocrckf.obs_weights = obs_weights(:);
end
end

function Acc = init_accumulators(num_alg, N)
template = struct();
template.valid_runs = 0;
template.failed_runs = 0;
template.full_sse_pos = 0;
template.full_sse_vel = 0;
template.full_count = 0;
template.time_sse_pos = zeros(1, N);
template.time_sse_vel = zeros(1, N);
template.time_count = zeros(1, N);
template.group_sse = empty_group_sse();
template.group_count = empty_group_counts();
template.gain_sum = empty_gain_stats();
template.gain_sumsq = empty_gain_stats();
template.gain_count = empty_group_counts();
template.rf_predict_fallback_count = 0;
template.rf_predict_resampled_count = 0;
template.rf_predict_frame_count = 0;
template.rf_post_cov_relerr_max = 0;
template.failure_messages = cell(0, 1);
Acc = repmat(template, 1, num_alg);
end

function S = empty_group_sse()
groups = group_names();
metrics = group_metric_names();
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
end

function [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg, selected_update, GroupMasks)
RunMetrics = struct();
Failure = struct('reason', '', 'detail', '');
ok = false;
try
    [Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg);
    validate_estimates(Estimates, Scene, Diag);

    pos_err = Estimates.pos - Scene.truth.p;
    vel_err = Estimates.vel - Scene.truth.v;
    RunMetrics.time_sse_pos = sum(pos_err .^ 2, 1);
    RunMetrics.time_sse_vel = sum(vel_err .^ 2, 1);
    RunMetrics.time_count = ones(1, Scene.N);
    RunMetrics.full_sse_pos = sum(sum(pos_err .^ 2, 1));
    RunMetrics.full_sse_vel = sum(sum(vel_err .^ 2, 1));
    RunMetrics.full_count = Scene.N;

    UpdateErrors = compute_update_errors(Scene, Estimates, selected_update);
    GainSeries = compute_gain_series(Diag, Scene);
    RunMetrics.group_sse = empty_group_sse();
    RunMetrics.group_count = empty_group_counts();
    RunMetrics.gain_sum = empty_gain_stats();
    RunMetrics.gain_sumsq = empty_gain_stats();
    RunMetrics.gain_count = empty_group_counts();

    groups = group_names();
    group_metrics = group_metric_names();
    gain_metrics = gain_metric_names();
    for g = 1:numel(groups)
        group = groups{g};
        mask = GroupMasks.(group);
        RunMetrics.group_count.(group) = nnz(mask);
        RunMetrics.gain_count.(group) = nnz(mask & GainSeries.valid);
        for m = 1:numel(group_metrics)
            metric = group_metrics{m};
            vals = UpdateErrors.(metric)(mask);
            RunMetrics.group_sse.(group).(metric) = sum(vals .^ 2);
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
        RunMetrics.rf_predict_frame_count, RunMetrics.rf_post_cov_relerr_max] = collect_rf_diag_metrics(Diag);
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
metrics = group_metric_names();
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

function [fallback_count, resampled_count, frame_count, post_cov_relerr_max] = collect_rf_diag_metrics(Diag)
fallback_count = 0;
resampled_count = 0;
frame_count = 0;
post_cov_relerr_max = 0;
if isfield(Diag, 'rf_predict_fallback_history')
    fallback_count = sum(logical(Diag.rf_predict_fallback_history(:)));
    frame_count = numel(Diag.rf_predict_fallback_history);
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
Acc.full_sse_pos = Acc.full_sse_pos + RunMetrics.full_sse_pos;
Acc.full_sse_vel = Acc.full_sse_vel + RunMetrics.full_sse_vel;
Acc.full_count = Acc.full_count + RunMetrics.full_count;
Acc.time_sse_pos = Acc.time_sse_pos + RunMetrics.time_sse_pos;
Acc.time_sse_vel = Acc.time_sse_vel + RunMetrics.time_sse_vel;
Acc.time_count = Acc.time_count + RunMetrics.time_count;

groups = group_names();
group_metrics = group_metric_names();
gain_metrics = gain_metric_names();
for g = 1:numel(groups)
    group = groups{g};
    Acc.group_count.(group) = Acc.group_count.(group) + RunMetrics.group_count.(group);
    Acc.gain_count.(group) = Acc.gain_count.(group) + RunMetrics.gain_count.(group);
    for m = 1:numel(group_metrics)
        metric = group_metrics{m};
        Acc.group_sse.(group).(metric) = ...
            Acc.group_sse.(group).(metric) + RunMetrics.group_sse.(group).(metric);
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
template.time_pos_rmse = [];
template.time_vel_rmse = [];
template.error_rmse = struct();
template.gain_mean = struct();
template.gain_std = struct();
template.rf_predict_fallback_count_mean = nan;
template.rf_predict_resampled_count_mean = nan;
template.rf_predict_fallback_fraction = nan;
template.rf_post_cov_relerr_max = nan;
template.failure_messages = cell(0, 1);
Metrics = repmat(template, 1, numel(Registry));
groups = group_names();
group_metrics = group_metric_names();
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
    if Acc(i).full_count > 0
        Metrics(i).whole_pos_rmse = sqrt(Acc(i).full_sse_pos / Acc(i).full_count);
        Metrics(i).whole_vel_rmse = sqrt(Acc(i).full_sse_vel / Acc(i).full_count);
        Metrics(i).time_pos_rmse = sqrt(Acc(i).time_sse_pos ./ max(Acc(i).time_count, 1));
        Metrics(i).time_vel_rmse = sqrt(Acc(i).time_sse_vel ./ max(Acc(i).time_count, 1));
    end
    for g = 1:numel(groups)
        group = groups{g};
        for m = 1:numel(group_metrics)
            metric = group_metrics{m};
            Metrics(i).error_rmse.(group).(metric) = ...
                sqrt(Acc(i).group_sse.(group).(metric) / max(Acc(i).group_count.(group), 1));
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
    Metrics(i).rf_post_cov_relerr_max = Acc(i).rf_post_cov_relerr_max;
    Metrics(i).failure_messages = Acc(i).failure_messages;
end
end

function write_validation_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1350, 920]);
names = {Results.metrics.display_name};

subplot(2, 2, 1);
bar(categorical(names), [[Results.metrics.whole_pos_rmse]' [Results.metrics.whole_vel_rmse]']);
ylabel('RMSE');
title('Full-course position/velocity RMSE');
legend({'position / m', 'velocity / m/s'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 2);
bar(categorical(names), [
    metric_vector(Results, 'full', 'vel_radial_abs'), ...
    metric_vector(Results, 'full', 'vel_trans_norm')]);
ylabel('Velocity RMSE / m/s');
title('SAR update velocity decomposition');
legend({'radial', 'transverse'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 3);
bar(categorical(names), [
    metric_vector(Results, 'switch', 'pos_norm'), ...
    metric_vector(Results, 'switch', 'vel_norm')]);
ylabel('RMSE');
title('Matching-area switch frames');
legend({'position / m', 'velocity / m/s'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 4);
bar(categorical(names), [
    gain_vector(Results, 'full', 'K_pos_range'), ...
    gain_vector(Results, 'full', 'K_vel_doppler')]);
ylabel('Mean gain norm');
title('Kalman gain blocks');
legend({'K pos-range', 'K vel-doppler'}, 'Location', 'northwest');
grid on;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_full_rmse_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1380, 900]);
t = Results.time_vector(:);
if isempty(t)
    t = (1:numel(Results.metrics(1).time_pos_rmse))';
end
names = {Results.metrics.display_name};
colors = lines(numel(Results.metrics));

subplot(2, 1, 1);
hold on;
for i = 1:numel(Results.metrics)
    plot(t, Results.metrics(i).time_pos_rmse(:), 'LineWidth', 1.4, 'Color', colors(i, :));
end
ylabel('Position RMSE / m');
title('Full-course position RMSE over time');
legend(names, 'Location', 'northwest', 'Interpreter', 'none');
grid on;
hold off;

subplot(2, 1, 2);
hold on;
for i = 1:numel(Results.metrics)
    plot(t, Results.metrics(i).time_vel_rmse(:), 'LineWidth', 1.4, 'Color', colors(i, :));
end
xlabel('Time / s');
ylabel('Velocity RMSE / m/s');
title('Full-course velocity RMSE over time');
legend(names, 'Location', 'northwest', 'Interpreter', 'none');
grid on;
hold off;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function vals = metric_vector(Results, group, metric)
vals = zeros(numel(Results.metrics), 1);
for i = 1:numel(Results.metrics)
    vals(i) = Results.metrics(i).error_rmse.(group).(metric);
end
end

function vals = gain_vector(Results, group, metric)
vals = zeros(numel(Results.metrics), 1);
for i = 1:numel(Results.metrics)
    vals(i) = Results.metrics(i).gain_mean.(group).(metric);
end
end

function write_summary(summary_file, Results, exp_name)
fid = fopen(summary_file, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot open summary file: %s', summary_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SAR RF-SUF OC 权重验证\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- 蒙特卡洛次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列。\n');
fprintf(fid, '- 匹配区切换比例：%.3f；平均切换数：%.1f / %.1f SAR 更新。\n', ...
    Results.switch_summary.switch_fraction, ...
    Results.switch_summary.mean_switches_per_run, ...
    Results.switch_summary.mean_updates_per_run);
fprintf(fid, '- 固定 OC：`obs_weights = [0 0 0 1 1 1 0 ... 0]^T`，即位置不加 OC，速度三维加 OC。\n');
fprintf(fid, '- 几何自适应 OC：每帧用 `diag(H^T R_used^{-1} H)` 分别在位置块和速度块归一化到 0-1，姿态/零偏不加 OC。\n');
if ~isempty(exp_name)
    fprintf(fid, '- 归档编号：[%s](../../experiment_history/artifacts/%s)\n', exp_name, exp_name);
end

write_full_table(fid, Results);
write_update_table(fid, Results);
write_switch_table(fid, Results);
write_gain_table(fid, Results);
write_rf_table(fid, Results);

fprintf(fid, '\n## 结论\n\n');
fprintf(fid, '- RF+VelOC 相对 RF-only：全程位置 %.3f%%，全程速度 %.3f%%。\n', ...
    whole_gain(Results, 'RF-SUF-only-15D', 'RF-SUF+VelOC-15D', 'pos'), ...
    whole_gain(Results, 'RF-SUF-only-15D', 'RF-SUF+VelOC-15D', 'vel'));
fprintf(fid, '- RF+GeomOC 相对 RF-only：全程位置 %.3f%%，全程速度 %.3f%%。\n', ...
    whole_gain(Results, 'RF-SUF-only-15D', 'RF-SUF+GeomOC-15D', 'pos'), ...
    whole_gain(Results, 'RF-SUF-only-15D', 'RF-SUF+GeomOC-15D', 'vel'));
fprintf(fid, '- RF+GeomOC 相对 RF+VelOC-fixed：全程位置 %.3f%%，全程速度 %.3f%%。\n', ...
    whole_gain(Results, 'RF-SUF+VelOC-15D', 'RF-SUF+GeomOC-15D', 'pos'), ...
    whole_gain(Results, 'RF-SUF+VelOC-15D', 'RF-SUF+GeomOC-15D', 'vel'));
fprintf(fid, '- RF+VelOC 相对 CKF：全程位置 %.3f%%，全程速度 %.3f%%。\n', ...
    whole_gain(Results, 'CKF-15D', 'RF-SUF+VelOC-15D', 'pos'), ...
    whole_gain(Results, 'CKF-15D', 'RF-SUF+VelOC-15D', 'vel'));
fprintf(fid, '- RF+GeomOC 相对 CKF：全程位置 %.3f%%，全程速度 %.3f%%。\n', ...
    whole_gain(Results, 'CKF-15D', 'RF-SUF+GeomOC-15D', 'pos'), ...
    whole_gain(Results, 'CKF-15D', 'RF-SUF+GeomOC-15D', 'vel'));
fprintf(fid, '- 切换帧上 RF+VelOC 相对 RF-only：位置 %.3f%%，速度 %.3f%%。\n', ...
    group_gain(Results, 'RF-SUF-only-15D', 'RF-SUF+VelOC-15D', 'switch', 'pos_norm'), ...
    group_gain(Results, 'RF-SUF-only-15D', 'RF-SUF+VelOC-15D', 'switch', 'vel_norm'));
fprintf(fid, '- 切换帧上 RF+GeomOC 相对 RF+VelOC-fixed：位置 %.3f%%，速度 %.3f%%。\n', ...
    group_gain(Results, 'RF-SUF+VelOC-15D', 'RF-SUF+GeomOC-15D', 'switch', 'pos_norm'), ...
    group_gain(Results, 'RF-SUF+VelOC-15D', 'RF-SUF+GeomOC-15D', 'switch', 'vel_norm'));
if whole_gain(Results, 'RF-SUF+VelOC-15D', 'RF-SUF+GeomOC-15D', 'vel') > 0
    fprintf(fid, '- 几何自适应 OC 的全程速度优于固定 VelOC。\n');
else
    fprintf(fid, '- 几何自适应 OC 的全程速度未优于固定 VelOC。\n');
end
fprintf(fid, '\n## 图\n\n');
fprintf(fid, '- [sar_rf_oc_weight_validation.png](sar_rf_oc_weight_validation.png)\n');
fprintf(fid, '- [sar_rf_oc_weight_validation_full_rmse.png](sar_rf_oc_weight_validation_full_rmse.png)：按时间步统计的全程位置/速度 RMSE 曲线。\n');
end

function write_full_table(fid, Results)
fprintf(fid, '\n## 全程 RMSE\n\n');
fprintf(fid, '| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) |\n');
fprintf(fid, '|---|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %s | %.6f | %.6f |\n', ...
        M.display_name, M.status, M.whole_pos_rmse, M.whole_vel_rmse);
end
end

function write_update_table(fid, Results)
fprintf(fid, '\n## SAR 更新帧速度分解\n\n');
fprintf(fid, '| 算法 | 位置RMSE(m) | 全速度RMSE(m/s) | 径向速度RMSE(m/s) | 横向速度RMSE(m/s) |\n');
fprintf(fid, '|---|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    E = Results.metrics(i).error_rmse.full;
    fprintf(fid, '| %s | %.6f | %.6f | %.6f | %.6f |\n', ...
        Results.metrics(i).display_name, E.pos_norm, E.vel_norm, ...
        E.vel_radial_abs, E.vel_trans_norm);
end
end

function write_switch_table(fid, Results)
fprintf(fid, '\n## 匹配区切换帧\n\n');
fprintf(fid, '| 算法 | 位置RMSE(m) | 全速度RMSE(m/s) | 径向速度RMSE(m/s) | 横向速度RMSE(m/s) |\n');
fprintf(fid, '|---|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    E = Results.metrics(i).error_rmse.switch;
    fprintf(fid, '| %s | %.6f | %.6f | %.6f | %.6f |\n', ...
        Results.metrics(i).display_name, E.pos_norm, E.vel_norm, ...
        E.vel_radial_abs, E.vel_trans_norm);
end
end

function write_gain_table(fid, Results)
fprintf(fid, '\n## Kalman Gain 分块均值\n\n');
fprintf(fid, '| 算法 | K_pos_range | K_vel_range | K_pos_doppler | K_vel_doppler | K_vel_doppler std |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    G = Results.metrics(i).gain_mean.full;
    GS = Results.metrics(i).gain_std.full;
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        Results.metrics(i).display_name, G.K_pos_range, G.K_vel_range, ...
        G.K_pos_doppler, G.K_vel_doppler, GS.K_vel_doppler);
end
end

function write_rf_table(fid, Results)
fprintf(fid, '\n## RF/OC 诊断\n\n');
fprintf(fid, '| 算法 | 平均 fallback 帧 | fallback 比例 | 平均重采样帧 | 后验协方差相对误差 max |\n');
fprintf(fid, '|---|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.3g | %.3g | %.3g | %.6g |\n', ...
        M.display_name, M.rf_predict_fallback_count_mean, ...
        M.rf_predict_fallback_fraction, M.rf_predict_resampled_count_mean, ...
        M.rf_post_cov_relerr_max);
end
end

function g = whole_gain(Results, base_name, test_name, metric)
base = metric_by_name(Results, base_name);
test = metric_by_name(Results, test_name);
switch metric
    case 'pos'
        base_val = base.whole_pos_rmse;
        test_val = test.whole_pos_rmse;
    case 'vel'
        base_val = base.whole_vel_rmse;
        test_val = test.whole_vel_rmse;
    otherwise
        error('Unknown whole metric: %s', metric);
end
g = 100 * (base_val - test_val) / base_val;
end

function g = group_gain(Results, base_name, test_name, group, metric)
base = metric_by_name(Results, base_name);
test = metric_by_name(Results, test_name);
base_val = base.error_rmse.(group).(metric);
test_val = test.error_rmse.(group).(metric);
g = 100 * (base_val - test_val) / base_val;
end

function M = metric_by_name(Results, display_name)
idx = find(strcmp({Results.metrics.display_name}, display_name), 1);
if isempty(idx)
    error('Metric not found: %s', display_name);
end
M = Results.metrics(idx);
end

function [exp_dir, exp_name] = archive_experiment(Results, mat_file, plot_file, full_rmse_plot_file, summary_file, artifacts_dir)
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
copyfile(mat_file, fullfile(exp_dir, 'sar_rf_oc_weight_validation.mat'));
copyfile(plot_file, fullfile(exp_dir, 'sar_rf_oc_weight_validation.png'));
copyfile(full_rmse_plot_file, fullfile(exp_dir, 'sar_rf_oc_weight_validation_full_rmse.png'));
copyfile(summary_file, fullfile(exp_dir, 'sar_rf_oc_weight_validation.md'));
save(fullfile(exp_dir, 'sar_rf_oc_weight_validation_results.mat'), 'Results');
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

fprintf(fid, '## %s：SAR RF-SUF 几何自适应 OC 权重验证\n\n', exp_name);
fprintf(fid, '- 实验目的：验证基于 SAR 雅可比几何信息的动态 OC 权重是否优于固定速度三维 VelOC。\n');
fprintf(fid, '- 改动内容：新增 `obs_weight_mode=sar_geometry_jacobian`，每帧使用 `diag(H^T R_used^{-1} H)` 在位置块和速度块归一化生成动态 OC 权重；比较 CKF、RF-only、RF+VelOC-fixed、RF+GeomOC 四组。\n');
fprintf(fid, '- 结果归档：[%s](artifacts/%s)，摘要为 [sar_rf_oc_weight_validation.md](artifacts/%s/sar_rf_oc_weight_validation.md)。\n', ...
    exp_name, exp_name, exp_name);
fprintf(fid, '  - 图：[sar_rf_oc_weight_validation.png](artifacts/%s/sar_rf_oc_weight_validation.png)\n', exp_name);
    fprintf(fid, '  - 全程时序 RMSE 图：[sar_rf_oc_weight_validation_full_rmse.png](artifacts/%s/sar_rf_oc_weight_validation_full_rmse.png)\n', exp_name);
fprintf(fid, '- 结论：RF+VelOC 相对 RF-only 全程位置 %.3f%%、全程速度 %.3f%%；RF+GeomOC 相对 RF+VelOC-fixed 全程位置 %.3f%%、全程速度 %.3f%%。\n', ...
    whole_gain(Results, 'RF-SUF-only-15D', 'RF-SUF+VelOC-15D', 'pos'), ...
    whole_gain(Results, 'RF-SUF-only-15D', 'RF-SUF+VelOC-15D', 'vel'), ...
    whole_gain(Results, 'RF-SUF+VelOC-15D', 'RF-SUF+GeomOC-15D', 'pos'), ...
    whole_gain(Results, 'RF-SUF+VelOC-15D', 'RF-SUF+GeomOC-15D', 'vel'));
if all([Results.metrics.failed_runs] == 0)
    fprintf(fid, '- 发散检查：三种滤波器均未出现运行失败或非有限状态。\n');
else
    fprintf(fid, '- 发散检查：存在失败运行，需查看 MAT 结果中的 failure_messages。\n');
end
fprintf(fid, '- 对推理链的影响：若 GeomOC 优于固定 VelOC，说明 SAR 几何自适应权重比固定速度子空间更合适；若未优于固定 VelOC，则说明当前块归一化雅可比权重仍需加入滑窗几何或权重上限扫描。\n');
fprintf(fid, '- 建议下一步：根据本轮结果决定是否做 `obs_geometry_max_weight` 扫描或滑窗可观测性 OC。\n\n');
end

function names = group_names()
names = {'full', 'nonswitch', 'switch', 'post_switch3'};
end

function names = group_metric_names()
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
