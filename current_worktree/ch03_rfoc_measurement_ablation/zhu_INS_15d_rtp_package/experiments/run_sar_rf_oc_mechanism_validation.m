function Results = run_sar_rf_oc_mechanism_validation(mc_runs, ref_sample_count)
% RUN_SAR_RF_OC_MECHANISM_VALIDATION Validate RF/OC mechanism diagnostics.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end
if nargin < 2 || isempty(ref_sample_count)
    ref_sample_count = 2048;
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
Config.measurement.sar_measurement_model = 'rtp';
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

Registry = build_mechanism_registry();
num_alg = numel(Registry);
FirstScene = generate_zhu_ins_scene(Config, 1);
Acc = init_accumulators(num_alg, FirstScene.N);
SwitchAcc = init_switch_accumulator();

fprintf('SAR RF-OC mechanism validation: %d filters, %d MC runs, %d reference samples.\n', ...
    num_alg, mc_runs, ref_sample_count);
for run_idx = 1:mc_runs
    Scene = generate_zhu_ins_scene(Config, run_idx);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    GroupMasks = build_group_masks(Scene, LandmarkHistory.update);
    SwitchAcc = add_switch_summary(SwitchAcc, GroupMasks);
    for a = 1:num_alg
        FilterCfg = build_filter_cfg_15d(Config, Registry(a), LandmarkHistory.full);
        [ok, RunMetrics, Failure] = run_one_filter( ...
            Scene, FilterCfg, LandmarkHistory.update, GroupMasks, run_idx, ref_sample_count);
        if ok
            Acc(a) = add_run_metrics(Acc(a), RunMetrics);
        else
            Acc(a) = add_failure(Acc(a), run_idx, Failure);
        end
    end
    fprintf('SAR RF-OC mechanism validation: MC run %d/%d finished.\n', run_idx, mc_runs);
end

Metrics = finalize_metrics(Acc, Registry, mc_runs);
Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.experiment_name = 'sar_rtp_rf_oc_measurement_ablation';
Results.config = Config;
Results.mc_runs = mc_runs;
Results.ref_sample_count = ref_sample_count;
Results.registry = Registry;
Results.metrics = Metrics;
Results.time_vector = FirstScene.time_vector;
Results.sar_update_count = numel(FirstScene.sar_frame_indices);
Results.measurement_dim = FirstScene.measurement.dim;
Results.switch_summary = finalize_switch_summary(SwitchAcc, mc_runs);
Results.stat_names = mechanism_stat_names();
Results.stat_note = 'RF diagnostics compare used sigma points and standard CKF cubature points against a high-sample antithetic Gaussian reference under the same P_pred. This ablation keeps the original SAR/INS trajectory and fixed matching-area sequence but changes the SAR measurement to rho/theta/phi.';

mat_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation.mat');
summary_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation.md');
full_rmse_plot_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation_full_rmse.png');
rf_plot_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation_rf_stats.png');
oc_plot_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation_oc_chain.png');
fisher_plot_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png');
rf_reference_plot_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png');
update_truth_plot_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation_update_truth.png');
oc_nees_plot_file = fullfile(results_latest_dir, 'sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png');

save(mat_file, 'Results');
write_full_rmse_plot(full_rmse_plot_file, Results);
write_rf_mechanism_plot(rf_plot_file, Results);
write_oc_chain_plot(oc_plot_file, Results);
write_fisher_plot(fisher_plot_file, Results);
write_rf_reference_plot(rf_reference_plot_file, Results);
write_update_truth_plot(update_truth_plot_file, Results);
write_oc_nees_plot(oc_nees_plot_file, Results);
write_summary(summary_file, Results, '');

[exp_dir, exp_name] = archive_experiment(Results, mat_file, summary_file, ...
    full_rmse_plot_file, rf_plot_file, oc_plot_file, fisher_plot_file, ...
    rf_reference_plot_file, update_truth_plot_file, oc_nees_plot_file, artifacts_dir);
write_summary(summary_file, Results, exp_name);
copyfile(summary_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation.md'));
append_experiment_log(fullfile(history_dir, 'experiment_log.md'), Results, exp_name);

Results.output_files = struct();
Results.output_files.mat = mat_file;
Results.output_files.summary = summary_file;
Results.output_files.full_rmse_plot = full_rmse_plot_file;
Results.output_files.rf_plot = rf_plot_file;
Results.output_files.oc_plot = oc_plot_file;
Results.output_files.fisher_plot = fisher_plot_file;
Results.output_files.rf_reference_plot = rf_reference_plot_file;
Results.output_files.update_truth_plot = update_truth_plot_file;
Results.output_files.oc_nees_plot = oc_nees_plot_file;
Results.output_files.experiment_dir = exp_dir;
save(mat_file, 'Results');
fprintf('SAR RF-OC mechanism validation finished. Summary: %s\n', summary_file);
end

function Registry = build_mechanism_registry()
All = get_candidate_filter_registry_15d();
ckf = All(strcmp({All.id}, 'ckf_15d'));
rf = All(strcmp({All.id}, 'rckf_rfoc_15d'));
if isempty(ckf) || isempty(rf)
    error('Required CKF or RCKF registry entries were not found.');
end

rf_only = rf;
rf_only.id = 'rf_suf_only_15d';
rf_only.display_name = 'RF-SUF-only-15D';
rf_only.execution_key = 'rf_suf_only_mech';
rf_only.port_note = 'RCKF sigma inheritance with VB and OC disabled.';
rf_only.required_baseline = false;
rf_only.overrides = base_rf_overrides(false, [], 'fixed');

rf_vel_oc = rf;
rf_vel_oc.id = 'rf_suf_veloc_15d';
rf_vel_oc.display_name = 'RF-SUF+VelOC-15D';
rf_vel_oc.execution_key = 'rf_suf_veloc_mech';
rf_vel_oc.port_note = 'RCKF sigma inheritance with velocity-only OC weights.';
rf_vel_oc.required_baseline = false;
rf_vel_oc.overrides = base_rf_overrides(true, [zeros(3, 1); ones(3, 1); zeros(9, 1)], 'fixed');

ckf_vel_oc_like = ckf;
ckf_vel_oc_like.id = 'ckf_veloc_like_15d';
ckf_vel_oc_like.display_name = 'CKF+VelOC-like-15D';
ckf_vel_oc_like.execution_key = 'ckf_veloc_like_mech';
ckf_vel_oc_like.port_note = 'Standard CKF update with velocity-only posterior covariance compensation; diagnostic control, not original RF-OC.';
ckf_vel_oc_like.required_baseline = false;
ckf_vel_oc_like.overrides = base_ckf_oc_like_overrides([zeros(3, 1); ones(3, 1); zeros(9, 1)], 'fixed');

rf_geom_oc = rf;
rf_geom_oc.id = 'rf_suf_geomoc_15d';
rf_geom_oc.display_name = 'RF-SUF+GeomOC-15D';
rf_geom_oc.execution_key = 'rf_suf_geomoc_mech';
rf_geom_oc.port_note = 'RCKF sigma inheritance with Jacobian geometry-adaptive PV OC weights.';
rf_geom_oc.required_baseline = false;
rf_geom_oc.overrides = base_rf_overrides(true, [], 'sar_geometry_jacobian');

Registry = [ckf, rf_only, rf_vel_oc, ckf_vel_oc_like, rf_geom_oc];
end

function overrides = base_rf_overrides(use_oc, obs_weights, obs_weight_mode)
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

function overrides = base_ckf_oc_like_overrides(obs_weights, obs_weight_mode)
overrides = struct();
overrides.rocrckf = struct();
overrides.rocrckf.force_resampling_free = false;
overrides.rocrckf.force_observability_constraint = false;
overrides.rocrckf.force_ckf_oc_like_compensation = true;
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
template.stat_sum = empty_stat_stats();
template.stat_count = empty_stat_stats();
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

function S = empty_stat_stats()
groups = group_names();
metrics = mechanism_stat_names();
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

function [ok, RunMetrics, Failure] = run_one_filter( ...
    Scene, FilterCfg, selected_update, GroupMasks, run_idx, ref_sample_count)
RunMetrics = struct();
Failure = struct('reason', '', 'detail', '');
ok = false;
try
    [Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg);
    validate_estimates(Estimates, Scene, Diag);
    UpdateErrors = compute_update_errors(Scene, Estimates, selected_update);
    GainSeries = compute_gain_series(Diag, Scene);
    MechanismSeries = compute_mechanism_series(Diag, Scene);
    InternalSeries = compute_internal_validation_series( ...
        Scene, Estimates, Diag, selected_update, run_idx, ref_sample_count);
    MechanismSeries = merge_mechanism_series(MechanismSeries, InternalSeries);

    pos_err = Estimates.pos - Scene.truth.p;
    vel_err = Estimates.vel - Scene.truth.v;
    RunMetrics.full_sse_pos = sum(sum(pos_err .^ 2, 1));
    RunMetrics.full_sse_vel = sum(sum(vel_err .^ 2, 1));
    RunMetrics.full_count = size(pos_err, 2);
    RunMetrics.time_sse_pos = sum(pos_err .^ 2, 1);
    RunMetrics.time_sse_vel = sum(vel_err .^ 2, 1);
    RunMetrics.time_count = ones(1, size(pos_err, 2));

    RunMetrics.group_sse = empty_group_sse();
    RunMetrics.group_count = empty_group_counts();
    RunMetrics.gain_sum = empty_gain_stats();
    RunMetrics.gain_sumsq = empty_gain_stats();
    RunMetrics.gain_count = empty_group_counts();
    RunMetrics.stat_sum = empty_stat_stats();
    RunMetrics.stat_count = empty_stat_stats();

    groups = group_names();
    error_metrics = group_metric_names();
    gain_metrics = gain_metric_names();
    stat_metrics = mechanism_stat_names();
    for g = 1:numel(groups)
        group = groups{g};
        mask = GroupMasks.(group);
        RunMetrics.group_count.(group) = nnz(mask);
        for m = 1:numel(error_metrics)
            metric = error_metrics{m};
            vals = UpdateErrors.(metric)(mask);
            RunMetrics.group_sse.(group).(metric) = sum(vals .^ 2, 'omitnan');
        end

        gain_mask = mask & GainSeries.valid;
        RunMetrics.gain_count.(group) = nnz(gain_mask);
        for m = 1:numel(gain_metrics)
            metric = gain_metrics{m};
            vals = GainSeries.(metric)(gain_mask);
            RunMetrics.gain_sum.(group).(metric) = sum(vals, 'omitnan');
            RunMetrics.gain_sumsq.(group).(metric) = sum(vals .^ 2, 'omitnan');
        end

        stat_mask = mask & MechanismSeries.valid;
        for m = 1:numel(stat_metrics)
            metric = stat_metrics{m};
            vals = MechanismSeries.(metric)(stat_mask);
            vals = vals(isfinite(vals));
            RunMetrics.stat_sum.(group).(metric) = sum(vals);
            RunMetrics.stat_count.(group).(metric) = numel(vals);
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
UpdateErrors = struct();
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

function MechanismSeries = compute_mechanism_series(Diag, Scene)
num_updates = numel(Scene.sar_frame_indices);
metrics = mechanism_stat_names();
for m = 1:numel(metrics)
    MechanismSeries.(metrics{m}) = nan(1, num_updates);
end
MechanismSeries.valid = false(1, num_updates);
for u = 1:num_updates
    k = Scene.sar_frame_indices(u);
    if ~history_has_value(Diag, 'mech_pzz_relerr_history', k)
        continue;
    end
    MechanismSeries.valid(u) = true;
    MechanismSeries.std_pred_cov_relerr(u) = Diag.mech_std_pred_cov_relerr_history(k);
    MechanismSeries.rf_pred_cov_relerr(u) = Diag.mech_rf_pred_cov_relerr_history(k);
    MechanismSeries.pzz_relerr(u) = Diag.mech_pzz_relerr_history(k);
    MechanismSeries.pxz_relerr(u) = Diag.mech_pxz_relerr_history(k);
    MechanismSeries.k_relerr(u) = Diag.mech_k_relerr_history(k);
    MechanismSeries.zpred_diff_norm(u) = Diag.mech_zpred_diff_norm_history(k);
    MechanismSeries.nonlin_range_rf(u) = Diag.mech_nonlinear_rms_rf_history(1, k);
    MechanismSeries.nonlin_doppler_rf(u) = Diag.mech_nonlinear_rms_rf_history(2, k);
    MechanismSeries.nonlin_range_ckf(u) = Diag.mech_nonlinear_rms_ckf_history(1, k);
    MechanismSeries.nonlin_doppler_ckf(u) = Diag.mech_nonlinear_rms_ckf_history(2, k);
    MechanismSeries.pxz_pos_range_rf(u) = Diag.mech_pxz_rf_block_history(1, k);
    MechanismSeries.pxz_vel_range_rf(u) = Diag.mech_pxz_rf_block_history(2, k);
    MechanismSeries.pxz_pos_doppler_rf(u) = Diag.mech_pxz_rf_block_history(3, k);
    MechanismSeries.pxz_vel_doppler_rf(u) = Diag.mech_pxz_rf_block_history(4, k);
    MechanismSeries.pxz_pos_range_ckf(u) = Diag.mech_pxz_ckf_block_history(1, k);
    MechanismSeries.pxz_vel_range_ckf(u) = Diag.mech_pxz_ckf_block_history(2, k);
    MechanismSeries.pxz_pos_doppler_ckf(u) = Diag.mech_pxz_ckf_block_history(3, k);
    MechanismSeries.pxz_vel_doppler_ckf(u) = Diag.mech_pxz_ckf_block_history(4, k);
    MechanismSeries.k_pos_range_rf(u) = Diag.mech_k_rf_block_history(1, k);
    MechanismSeries.k_vel_range_rf(u) = Diag.mech_k_rf_block_history(2, k);
    MechanismSeries.k_pos_doppler_rf(u) = Diag.mech_k_rf_block_history(3, k);
    MechanismSeries.k_vel_doppler_rf(u) = Diag.mech_k_rf_block_history(4, k);
    MechanismSeries.k_pos_range_ckf(u) = Diag.mech_k_ckf_block_history(1, k);
    MechanismSeries.k_vel_range_ckf(u) = Diag.mech_k_ckf_block_history(2, k);
    MechanismSeries.k_pos_doppler_ckf(u) = Diag.mech_k_ckf_block_history(3, k);
    MechanismSeries.k_vel_doppler_ckf(u) = Diag.mech_k_ckf_block_history(4, k);
    MechanismSeries.fisher_rank_posvel(u) = Diag.mech_fisher_rank_history(1, k);
    MechanismSeries.fisher_rank_pos(u) = Diag.mech_fisher_rank_history(2, k);
    MechanismSeries.fisher_rank_vel(u) = Diag.mech_fisher_rank_history(3, k);
    MechanismSeries.fisher_trace_posvel(u) = Diag.mech_fisher_trace_history(1, k);
    MechanismSeries.fisher_trace_pos(u) = Diag.mech_fisher_trace_history(2, k);
    MechanismSeries.fisher_trace_vel(u) = Diag.mech_fisher_trace_history(3, k);
    MechanismSeries.pseudo_crlb_posvel(u) = Diag.mech_pseudo_crlb_trace_history(1, k);
    MechanismSeries.pseudo_crlb_pos(u) = Diag.mech_pseudo_crlb_trace_history(2, k);
    MechanismSeries.pseudo_crlb_vel(u) = Diag.mech_pseudo_crlb_trace_history(3, k);
    MechanismSeries.oc_delta_pos(u) = Diag.oc_delta_block_trace_history(1, k);
    MechanismSeries.oc_delta_vel(u) = Diag.oc_delta_block_trace_history(2, k);
    MechanismSeries.oc_delta_att(u) = Diag.oc_delta_block_trace_history(3, k);
    MechanismSeries.oc_delta_bg(u) = Diag.oc_delta_block_trace_history(4, k);
    MechanismSeries.oc_delta_ba(u) = Diag.oc_delta_block_trace_history(5, k);
    MechanismSeries.oc_post_shrink_pos(u) = Diag.oc_post_shrink_ratio_history(1, k);
    MechanismSeries.oc_post_shrink_vel(u) = Diag.oc_post_shrink_ratio_history(2, k);
    MechanismSeries.oc_a_plus_shrink_pos(u) = Diag.oc_a_plus_shrink_ratio_history(1, k);
    MechanismSeries.oc_a_plus_shrink_vel(u) = Diag.oc_a_plus_shrink_ratio_history(2, k);
end
end

function MechanismSeries = merge_mechanism_series(MechanismSeries, ExtraSeries)
fields = fieldnames(ExtraSeries);
for i = 1:numel(fields)
    field = fields{i};
    if strcmp(field, 'valid')
        MechanismSeries.valid = MechanismSeries.valid | ExtraSeries.valid;
    else
        MechanismSeries.(field) = ExtraSeries.(field);
    end
end
end

function InternalSeries = compute_internal_validation_series( ...
    Scene, Estimates, Diag, selected_update, run_idx, ref_sample_count)
num_updates = numel(Scene.sar_frame_indices);
new_metrics = internal_validation_stat_names();
for m = 1:numel(new_metrics)
    InternalSeries.(new_metrics{m}) = nan(1, num_updates);
end
InternalSeries.valid = false(1, num_updates);

for u = 1:num_updates
    k = Scene.sar_frame_indices(u);
    lm_idx = selected_update(u);
    if lm_idx <= 0 || ~has_matrix_history(Diag, 'P_pred_history', k) || ...
            ~has_matrix_history(Diag, 'Pzz_prior_history', k) || ...
            ~has_matrix_history(Diag, 'Pxz_history', k) || ...
            ~has_matrix_history(Diag, 'R_used_history', k)
        continue;
    end

    prior_p = vector_history(Diag, 'prior_pos_history', k);
    prior_v = vector_history(Diag, 'prior_vel_history', k);
    if any(~isfinite([prior_p; prior_v]))
        continue;
    end

    P_pred = Diag.P_pred_history(:, :, k);
    R_used = Diag.R_used_history(:, :, k);
    Z_used = vector_history(Diag, 'Z_pred_history', k);
    Pzz_used = Diag.Pzz_prior_history(:, :, k);
    Pxz_used = Diag.Pxz_history(:, :, k);
    K_used = Diag.K_history(:, :, k);
    landmark_pos = Scene.landmark_map.centers(:, lm_idx);
    seed = 20260625 + 100000 * run_idx + u;

    [Z_ref, Pzz_ref, Pxz_ref] = reference_sar_statistics( ...
        P_pred, prior_p, prior_v, landmark_pos, Scene.measurement.lambda, ...
        ref_sample_count, seed, Scene.measurement.sar_measurement_model);
    K_ref = Pxz_ref / stabilize_cov_local(Pzz_ref + R_used);

    SigmaStd = cubature_pts_zero_local(P_pred);
    [Z_std, Pzz_std, Pxz_std] = sar_measurement_statistics_for_sigma( ...
        SigmaStd, prior_p, prior_v, landmark_pos, Scene.measurement.lambda, ...
        Scene.measurement.sar_measurement_model);
    K_std = Pxz_std / stabilize_cov_local(Pzz_std + R_used);

    InternalSeries.valid(u) = true;
    InternalSeries.ref_z_used_err(u) = safe_measurement_relerr_local( ...
        Z_used, Z_ref, Scene.measurement.sar_measurement_model);
    InternalSeries.ref_z_std_err(u) = safe_measurement_relerr_local( ...
        Z_std, Z_ref, Scene.measurement.sar_measurement_model);
    InternalSeries.ref_z_used_gain(u) = relative_gain_local( ...
        InternalSeries.ref_z_used_err(u), InternalSeries.ref_z_std_err(u));
    InternalSeries.ref_z_used_better(u) = better_indicator_local( ...
        InternalSeries.ref_z_used_err(u), InternalSeries.ref_z_std_err(u));

    InternalSeries.ref_pzz_used_err(u) = safe_relerr_local(Pzz_used, Pzz_ref);
    InternalSeries.ref_pzz_std_err(u) = safe_relerr_local(Pzz_std, Pzz_ref);
    InternalSeries.ref_pzz_used_gain(u) = relative_gain_local( ...
        InternalSeries.ref_pzz_used_err(u), InternalSeries.ref_pzz_std_err(u));
    InternalSeries.ref_pzz_used_better(u) = better_indicator_local( ...
        InternalSeries.ref_pzz_used_err(u), InternalSeries.ref_pzz_std_err(u));

    InternalSeries.ref_pxz_used_err(u) = safe_relerr_local(Pxz_used, Pxz_ref);
    InternalSeries.ref_pxz_std_err(u) = safe_relerr_local(Pxz_std, Pxz_ref);
    InternalSeries.ref_pxz_used_gain(u) = relative_gain_local( ...
        InternalSeries.ref_pxz_used_err(u), InternalSeries.ref_pxz_std_err(u));
    InternalSeries.ref_pxz_used_better(u) = better_indicator_local( ...
        InternalSeries.ref_pxz_used_err(u), InternalSeries.ref_pxz_std_err(u));

    InternalSeries.ref_k_used_err(u) = safe_relerr_local(K_used, K_ref);
    InternalSeries.ref_k_std_err(u) = safe_relerr_local(K_std, K_ref);
    InternalSeries.ref_k_used_gain(u) = relative_gain_local( ...
        InternalSeries.ref_k_used_err(u), InternalSeries.ref_k_std_err(u));
    InternalSeries.ref_k_used_better(u) = better_indicator_local( ...
        InternalSeries.ref_k_used_err(u), InternalSeries.ref_k_std_err(u));

    [pos_cos, pos_proj, pos_reduction] = correction_truth_metrics( ...
        prior_p, Estimates.pos(:, k), Scene.truth.p(:, k));
    [vel_cos, vel_proj, vel_reduction] = correction_truth_metrics( ...
        prior_v, Estimates.vel(:, k), Scene.truth.v(:, k));
    InternalSeries.pos_corr_cos(u) = pos_cos;
    InternalSeries.vel_corr_cos(u) = vel_cos;
    InternalSeries.pos_corr_projection(u) = pos_proj;
    InternalSeries.vel_corr_projection(u) = vel_proj;
    InternalSeries.pos_error_reduction(u) = pos_reduction;
    InternalSeries.vel_error_reduction(u) = vel_reduction;

    innovation = vector_history(Diag, 'innovation_history', k);
    if numel(innovation) == size(Pzz_used, 1) && all(isfinite(innovation(:)))
        S_used = stabilize_cov_local(Pzz_used + R_used);
        nis = real(innovation(:)' * (S_used \ innovation(:)));
    else
        nis = scalar_history(Diag, 'maha_history', k);
    end
    InternalSeries.nis(u) = nis;
    InternalSeries.nis_abs_err(u) = abs(nis - 2);
    InternalSeries.nis_95_cover(u) = coverage_indicator_local(nis, 5.991464547);

    P_active = Estimates.P_history(:, :, k);
    [nees_pos, cover_pos] = block_nees_and_cover( ...
        Estimates.pos(:, k) - Scene.truth.p(:, k), P_active(1:3, 1:3), 7.814727903);
    [nees_vel, cover_vel] = block_nees_and_cover( ...
        Estimates.vel(:, k) - Scene.truth.v(:, k), P_active(4:6, 4:6), 7.814727903);
    InternalSeries.nees_pos(u) = nees_pos;
    InternalSeries.nees_vel(u) = nees_vel;
    InternalSeries.nees_pos_abs_err(u) = abs(nees_pos - 3);
    InternalSeries.nees_vel_abs_err(u) = abs(nees_vel - 3);
    InternalSeries.nees_pos_95_cover(u) = cover_pos;
    InternalSeries.nees_vel_95_cover(u) = cover_vel;

    if has_matrix_history(Diag, 'P_kalman_post_history', k)
        P_kalman = Diag.P_kalman_post_history(:, :, k);
    else
        P_kalman = P_active;
    end
    [nees_pos_kalman, cover_pos_kalman] = block_nees_and_cover( ...
        Estimates.pos(:, k) - Scene.truth.p(:, k), P_kalman(1:3, 1:3), 7.814727903);
    [nees_vel_kalman, cover_vel_kalman] = block_nees_and_cover( ...
        Estimates.vel(:, k) - Scene.truth.v(:, k), P_kalman(4:6, 4:6), 7.814727903);
    InternalSeries.nees_pos_kalman(u) = nees_pos_kalman;
    InternalSeries.nees_vel_kalman(u) = nees_vel_kalman;
    InternalSeries.nees_pos_kalman_abs_err(u) = abs(nees_pos_kalman - 3);
    InternalSeries.nees_vel_kalman_abs_err(u) = abs(nees_vel_kalman - 3);
    InternalSeries.nees_pos_kalman_95_cover(u) = cover_pos_kalman;
    InternalSeries.nees_vel_kalman_95_cover(u) = cover_vel_kalman;
end
end

function names = internal_validation_stat_names()
names = {'ref_z_used_err', 'ref_z_std_err', 'ref_z_used_gain', 'ref_z_used_better', ...
    'ref_pzz_used_err', 'ref_pzz_std_err', 'ref_pzz_used_gain', 'ref_pzz_used_better', ...
    'ref_pxz_used_err', 'ref_pxz_std_err', 'ref_pxz_used_gain', 'ref_pxz_used_better', ...
    'ref_k_used_err', 'ref_k_std_err', 'ref_k_used_gain', 'ref_k_used_better', ...
    'pos_corr_cos', 'vel_corr_cos', ...
    'pos_corr_projection', 'vel_corr_projection', ...
    'pos_error_reduction', 'vel_error_reduction', ...
    'nis', 'nis_abs_err', 'nis_95_cover', ...
    'nees_pos', 'nees_vel', ...
    'nees_pos_abs_err', 'nees_vel_abs_err', ...
    'nees_pos_95_cover', 'nees_vel_95_cover', ...
    'nees_pos_kalman', 'nees_vel_kalman', ...
    'nees_pos_kalman_abs_err', 'nees_vel_kalman_abs_err', ...
    'nees_pos_kalman_95_cover', 'nees_vel_kalman_95_cover'};
end

function [Z_pred, Pzz, Pxz] = reference_sar_statistics( ...
    P_pred, prior_p, prior_v, landmark_pos, wavelength, sample_count, seed, measurement_model)
SigmaRef = antithetic_gaussian_sigma(P_pred, sample_count, seed);
[Z_pred, Pzz, Pxz] = sar_measurement_statistics_for_sigma( ...
    SigmaRef, prior_p, prior_v, landmark_pos, wavelength, measurement_model);
end

function Sigma = antithetic_gaussian_sigma(P, sample_count, seed)
n = size(P, 1);
sample_count = max(2 * n, round(sample_count));
half_count = ceil(sample_count / 2);
rng(seed, 'twister');
G = randn(n, half_count);
G = [G, -G];
G = G(:, 1:sample_count);
G = center_columns(G);
sample_cov = (G * G') / size(G, 2);
G = invsqrt_spd_local(sample_cov) * G;
Sigma = sqrt_spd_factor_local(P) * G;
Sigma = center_columns(Sigma);
end

function Sigma = cubature_pts_zero_local(P)
n = size(P, 1);
S = sqrt(n) * sqrt_spd_factor_local(P);
Sigma = [S, -S];
Sigma = center_columns(Sigma);
end

function [Z_pred, Pzz, Pxz] = sar_measurement_statistics_for_sigma( ...
    Sigma, prior_p, prior_v, landmark_pos, wavelength, measurement_model)
Sigma = center_columns(Sigma);
n_pts = size(Sigma, 2);
meas_dim = sar_measurement_dimension_local(measurement_model);
Z_sigma = zeros(meas_dim, n_pts);
for i = 1:n_pts
    model = compute_sar_measurement_model( ...
        landmark_pos, prior_p + Sigma(1:3, i), ...
        prior_v + Sigma(4:6, i), wavelength, measurement_model);
    Z_sigma(:, i) = model.z_pred;
end
Z_pred = measurement_mean_local(Z_sigma, measurement_model);
Z_dev = measurement_deviation_matrix_local(Z_sigma, Z_pred, measurement_model);
Pzz = stabilize_cov_local((Z_dev * Z_dev') / n_pts);
Pxz = (Sigma * Z_dev') / n_pts;
end

function meas_dim = sar_measurement_dimension_local(measurement_model)
switch lower(char(string(measurement_model)))
    case 'range_doppler'
        meas_dim = 2;
    case {'rtp', 'range_angle', 'range_az_el'}
        meas_dim = 3;
    otherwise
        error('run_sar_rf_oc_mechanism_validation:UnknownMeasurementModel', ...
            'Unknown SAR measurement model: %s', measurement_model);
end
end

function z_mean = measurement_mean_local(Z_sigma, measurement_model)
if is_rtp_measurement_model(measurement_model) && size(Z_sigma, 1) >= 3
    z_mean = mean(Z_sigma, 2);
    z_mean(2) = circular_mean_local(Z_sigma(2, :));
    z_mean(3) = circular_mean_local(Z_sigma(3, :));
else
    z_mean = mean(Z_sigma, 2);
end
end

function Z_dev = measurement_deviation_matrix_local(Z_sigma, z_mean, measurement_model)
Z_dev = Z_sigma - z_mean(:);
if is_rtp_measurement_model(measurement_model) && size(Z_dev, 1) >= 3
    Z_dev(2, :) = wrap_to_pi_local(Z_dev(2, :));
    Z_dev(3, :) = wrap_to_pi_local(Z_dev(3, :));
end
end

function tf = is_rtp_measurement_model(measurement_model)
tf = ismember(lower(char(string(measurement_model))), {'rtp', 'range_angle', 'range_az_el'});
end

function mu = circular_mean_local(angle_row)
mu = atan2(mean(sin(angle_row), 'omitnan'), mean(cos(angle_row), 'omitnan'));
end

function angle = wrap_to_pi_local(angle)
angle = mod(angle + pi, 2 * pi) - pi;
end

function [cos_val, projection_ratio, error_reduction] = correction_truth_metrics(prior, posterior, truth)
needed = truth(:) - prior(:);
correction = posterior(:) - prior(:);
prior_err = norm(prior(:) - truth(:));
post_err = norm(posterior(:) - truth(:));
cos_val = safe_cosine_local(correction, needed);
projection_ratio = real(correction' * needed) / max(real(needed' * needed), 1e-12);
error_reduction = (prior_err - post_err) / max(prior_err, 1e-12);
end

function [nees_val, cover_val] = block_nees_and_cover(err, P_block, threshold)
if any(~isfinite(err(:))) || any(~isfinite(P_block(:)))
    nees_val = NaN;
    cover_val = NaN;
    return;
end
P_block = project_spd_local(P_block);
nees_val = real(err(:)' * (P_block \ err(:)));
cover_val = double(isfinite(nees_val) && nees_val <= threshold);
end

function tf = has_matrix_history(Diag, field_name, k)
tf = isfield(Diag, field_name) && ndims(Diag.(field_name)) == 3 && ...
    size(Diag.(field_name), 3) >= k && all(isfinite(Diag.(field_name)(:, :, k)), 'all');
end

function v = vector_history(Diag, field_name, k)
if isfield(Diag, field_name) && size(Diag.(field_name), 2) >= k
    v = Diag.(field_name)(:, k);
else
    v = NaN;
end
end

function v = scalar_history(Diag, field_name, k)
if isfield(Diag, field_name) && numel(Diag.(field_name)) >= k
    v = Diag.(field_name)(k);
else
    v = NaN;
end
end

function relerr = safe_relerr_local(A, B)
if any(~isfinite(A(:))) || any(~isfinite(B(:)))
    relerr = NaN;
    return;
end
relerr = norm(A - B, 'fro') / max(norm(B, 'fro'), 1e-12);
end

function relerr = safe_measurement_relerr_local(A, B, measurement_model)
if any(~isfinite(A(:))) || any(~isfinite(B(:)))
    relerr = NaN;
    return;
end
Diff = A(:) - B(:);
if is_rtp_measurement_model(measurement_model) && numel(Diff) >= 3
    Diff(2) = wrap_to_pi_local(Diff(2));
    Diff(3) = wrap_to_pi_local(Diff(3));
end
relerr = norm(Diff, 'fro') / max(norm(B(:), 'fro'), 1e-12);
end

function gain = relative_gain_local(used_err, std_err)
if ~isfinite(used_err) || ~isfinite(std_err)
    gain = NaN;
else
    gain = 1 - used_err / max(abs(std_err), 1e-12);
end
end

function better = better_indicator_local(used_err, std_err)
better = double(isfinite(used_err) && isfinite(std_err) && used_err < std_err);
end

function cover = coverage_indicator_local(value, threshold)
if isfinite(value)
    cover = double(value <= threshold);
else
    cover = NaN;
end
end

function cos_val = safe_cosine_local(a, b)
denom = norm(a) * norm(b);
if denom <= 1e-12 || any(~isfinite([a(:); b(:)]))
    cos_val = NaN;
else
    cos_val = real(a(:)' * b(:)) / denom;
end
end

function X = center_columns(X)
X = X - mean(X, 2);
end

function P = stabilize_cov_local(P)
P = project_spd_local(P);
end

function P = project_spd_local(P)
P = (P + P') / 2;
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
P = V * diag(d) * V';
P = (P + P') / 2;
end

function S = sqrt_spd_local(P)
P = project_spd_local(P);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
S = V * diag(sqrt(d)) * V';
S = (S + S') / 2;
end

function S = sqrt_spd_factor_local(P)
P = project_spd_local(P);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
S = real(V * diag(sqrt(d)));
end

function S = invsqrt_spd_local(P)
P = project_spd_local(P);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
S = V * diag(1 ./ sqrt(d)) * V';
S = (S + S') / 2;
end

function tf = history_has_value(Diag, field_name, k)
tf = isfield(Diag, field_name) && k <= numel(Diag.(field_name)) && ...
    isfinite(Diag.(field_name)(k));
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
stat_metrics = mechanism_stat_names();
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
    for m = 1:numel(stat_metrics)
        metric = stat_metrics{m};
        Acc.stat_sum.(group).(metric) = ...
            Acc.stat_sum.(group).(metric) + RunMetrics.stat_sum.(group).(metric);
        Acc.stat_count.(group).(metric) = ...
            Acc.stat_count.(group).(metric) + RunMetrics.stat_count.(group).(metric);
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
template.stat_mean = struct();
template.rf_predict_fallback_count_mean = nan;
template.rf_predict_resampled_count_mean = nan;
template.rf_predict_fallback_fraction = nan;
template.rf_post_cov_relerr_max = nan;
template.failure_messages = cell(0, 1);
Metrics = repmat(template, 1, numel(Registry));
groups = group_names();
group_metrics = group_metric_names();
gain_metrics = gain_metric_names();
stat_metrics = mechanism_stat_names();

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
        for m = 1:numel(stat_metrics)
            metric = stat_metrics{m};
            Metrics(i).stat_mean.(group).(metric) = ...
                Acc(i).stat_sum.(group).(metric) / max(Acc(i).stat_count.(group).(metric), 1);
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

function write_full_rmse_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1380, 900]);
t = Results.time_vector(:);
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

function write_rf_mechanism_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1400, 850]);
names = {Results.metrics.display_name};
xcat = categorical(names, names);

subplot(2, 2, 1);
bar(xcat, [
    stat_vector(Results, 'full', 'std_pred_cov_relerr'), ...
    stat_vector(Results, 'full', 'rf_pred_cov_relerr')]);
ylabel('relative error');
title('Same predicted covariance check');
legend({'standard CKF points', 'used prediction points'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 2);
bar(xcat, [
    stat_vector(Results, 'full', 'pzz_relerr'), ...
    stat_vector(Results, 'full', 'pxz_relerr'), ...
    stat_vector(Results, 'full', 'k_relerr')]);
ylabel('relative difference');
title('Measurement statistics: used points vs standard CKF points');
legend({'Pzz', 'Pxz', 'K'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 3);
bar(xcat, [
    stat_vector(Results, 'switch', 'pzz_relerr'), ...
    stat_vector(Results, 'switch', 'pxz_relerr'), ...
    stat_vector(Results, 'switch', 'k_relerr')]);
ylabel('relative difference');
title('Switch-frame measurement statistics');
legend({'Pzz', 'Pxz', 'K'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 4);
bar(xcat, [
    stat_vector(Results, 'full', 'nonlin_range_rf'), ...
    stat_vector(Results, 'full', 'nonlin_range_ckf'), ...
    stat_vector(Results, 'full', 'nonlin_doppler_rf'), ...
    stat_vector(Results, 'full', 'nonlin_doppler_ckf')]);
ylabel('RMS linearization residual');
title('SAR nonlinear residual seen by point cloud');
legend({'RF range', 'CKF range', 'RF theta', 'CKF theta'}, 'Location', 'northwest');
grid on;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_oc_chain_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1400, 800]);
names = {Results.metrics.display_name};
xcat = categorical(names, names);

subplot(1, 2, 1);
bar(xcat, [
    stat_vector(Results, 'full', 'oc_delta_pos'), ...
    stat_vector(Results, 'full', 'oc_delta_vel'), ...
    stat_vector(Results, 'full', 'oc_delta_att'), ...
    stat_vector(Results, 'full', 'oc_delta_bg'), ...
    stat_vector(Results, 'full', 'oc_delta_ba')]);
ylabel('trace(Delta E block)');
title('OC compensation by state block');
legend({'pos', 'vel', 'att', 'bg', 'ba'}, 'Location', 'northwest');
grid on;

subplot(1, 2, 2);
bar(xcat, [
    stat_vector(Results, 'full', 'oc_post_shrink_vel'), ...
    stat_vector(Results, 'full', 'oc_a_plus_shrink_vel'), ...
    stat_vector(Results, 'full', 'oc_post_shrink_pos'), ...
    stat_vector(Results, 'full', 'oc_a_plus_shrink_pos')]);
ylabel('trace ratio vs P_{k|k-1}');
title('Posterior shrinkage before/after OC target');
legend({'Pkk vel', 'A+ vel', 'Pkk pos', 'A+ pos'}, 'Location', 'northwest');
grid on;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_fisher_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1250, 760]);
names = {Results.metrics.display_name};
xcat = categorical(names, names);

subplot(1, 3, 1);
bar(xcat, [
    stat_vector(Results, 'full', 'fisher_rank_pos'), ...
    stat_vector(Results, 'full', 'fisher_rank_vel')]);
ylabel('local rank proxy');
title('Single-frame Fisher rank proxy');
legend({'position', 'velocity'}, 'Location', 'northwest');
grid on;

subplot(1, 3, 2);
bar(xcat, [
    stat_vector(Results, 'full', 'fisher_trace_pos'), ...
    stat_vector(Results, 'full', 'fisher_trace_vel')]);
ylabel('trace(H^T R^{-1} H)');
title('Local geometry information strength');
legend({'position', 'velocity'}, 'Location', 'northwest');
grid on;

subplot(1, 3, 3);
bar(xcat, [
    stat_vector(Results, 'full', 'pseudo_crlb_pos'), ...
    stat_vector(Results, 'full', 'pseudo_crlb_vel')]);
ylabel('trace(pinv information)');
title('Pseudo-CRLB on observed subspace');
legend({'position', 'velocity'}, 'Location', 'northwest');
grid on;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_rf_reference_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1450, 900]);
names = {Results.metrics.display_name};
xcat = categorical(names, names);

subplot(2, 2, 1);
bar(xcat, [
    stat_vector(Results, 'full', 'ref_pzz_used_err'), ...
    stat_vector(Results, 'full', 'ref_pzz_std_err'), ...
    stat_vector(Results, 'full', 'ref_pxz_used_err'), ...
    stat_vector(Results, 'full', 'ref_pxz_std_err')]);
ylabel('relative error to reference');
title('Pzz / Pxz reference accuracy, all SAR updates');
legend({'used Pzz', 'standard Pzz', 'used Pxz', 'standard Pxz'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 2);
bar(xcat, [
    stat_vector(Results, 'full', 'ref_k_used_err'), ...
    stat_vector(Results, 'full', 'ref_k_std_err'), ...
    stat_vector(Results, 'switch', 'ref_k_used_err'), ...
    stat_vector(Results, 'switch', 'ref_k_std_err')]);
ylabel('relative error to reference');
title('Kalman gain reference accuracy');
legend({'used all', 'standard all', 'used switch', 'standard switch'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 3);
bar(xcat, [
    stat_vector(Results, 'full', 'ref_pzz_used_better'), ...
    stat_vector(Results, 'full', 'ref_pxz_used_better'), ...
    stat_vector(Results, 'full', 'ref_k_used_better')]);
ylabel('better fraction');
ylim([0, 1]);
title('Used point cloud closer than standard CKF');
legend({'Pzz', 'Pxz', 'K'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 4);
bar(xcat, [
    stat_vector(Results, 'full', 'ref_pzz_used_gain'), ...
    stat_vector(Results, 'full', 'ref_pxz_used_gain'), ...
    stat_vector(Results, 'full', 'ref_k_used_gain')]);
ylabel('1 - used error / standard error');
title('Relative reference-error gain');
legend({'Pzz', 'Pxz', 'K'}, 'Location', 'northwest');
grid on;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_update_truth_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1380, 820]);
names = {Results.metrics.display_name};
xcat = categorical(names, names);

subplot(2, 2, 1);
bar(xcat, [
    stat_vector(Results, 'full', 'pos_corr_cos'), ...
    stat_vector(Results, 'switch', 'pos_corr_cos'), ...
    stat_vector(Results, 'full', 'vel_corr_cos'), ...
    stat_vector(Results, 'switch', 'vel_corr_cos')]);
ylabel('cosine');
title('Correction alignment with true prior error');
legend({'pos all', 'pos switch', 'vel all', 'vel switch'}, 'Location', 'southwest');
grid on;

subplot(2, 2, 2);
bar(xcat, [
    stat_vector(Results, 'full', 'pos_corr_projection'), ...
    stat_vector(Results, 'switch', 'pos_corr_projection'), ...
    stat_vector(Results, 'full', 'vel_corr_projection'), ...
    stat_vector(Results, 'switch', 'vel_corr_projection')]);
ylabel('projection ratio');
title('Correction projected onto needed update');
legend({'pos all', 'pos switch', 'vel all', 'vel switch'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 3);
bar(xcat, [
    stat_vector(Results, 'full', 'pos_error_reduction'), ...
    stat_vector(Results, 'switch', 'pos_error_reduction')]);
ylabel('fractional error reduction');
title('Position error reduction by update');
legend({'all', 'switch'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 4);
bar(xcat, [
    stat_vector(Results, 'full', 'vel_error_reduction'), ...
    stat_vector(Results, 'switch', 'vel_error_reduction')]);
ylabel('fractional error reduction');
title('Velocity error reduction by update');
legend({'all', 'switch'}, 'Location', 'northwest');
grid on;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_oc_nees_plot(plot_file, Results)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1450, 900]);
names = {Results.metrics.display_name};
xcat = categorical(names, names);

subplot(2, 2, 1);
bar(xcat, [
    stat_vector(Results, 'full', 'nees_pos'), ...
    stat_vector(Results, 'full', 'nees_vel'), ...
    stat_vector(Results, 'full', 'nees_pos_kalman'), ...
    stat_vector(Results, 'full', 'nees_vel_kalman')]);
yline(3, '--k', 'df=3');
ylabel('NEES mean');
title('Position / velocity NEES');
legend({'active pos', 'active vel', 'Pkk pos', 'Pkk vel'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 2);
bar(xcat, [
    stat_vector(Results, 'full', 'nees_pos_95_cover'), ...
    stat_vector(Results, 'full', 'nees_vel_95_cover'), ...
    stat_vector(Results, 'full', 'nees_pos_kalman_95_cover'), ...
    stat_vector(Results, 'full', 'nees_vel_kalman_95_cover')]);
yline(0.95, '--k', '95%');
ylabel('coverage fraction');
ylim([0, 1]);
title('95% ellipsoid coverage');
legend({'active pos', 'active vel', 'Pkk pos', 'Pkk vel'}, 'Location', 'southwest');
grid on;

subplot(2, 2, 3);
bar(xcat, [
    stat_vector(Results, 'full', 'nis'), ...
    stat_vector(Results, 'switch', 'nis')]);
yline(Results.measurement_dim, '--k', sprintf('df=%d', Results.measurement_dim));
ylabel('NIS mean');
title('Measurement consistency');
legend({'all', 'switch'}, 'Location', 'northwest');
grid on;

subplot(2, 2, 4);
bar(xcat, [
    stat_vector(Results, 'full', 'nis_95_cover'), ...
    stat_vector(Results, 'switch', 'nis_95_cover')]);
yline(0.95, '--k', '95%');
ylabel('coverage fraction');
ylim([0, 1]);
title('NIS 95% coverage');
legend({'all', 'switch'}, 'Location', 'southwest');
grid on;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_summary(summary_file, Results, exp_name)
fid = fopen(summary_file, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot open summary file: %s', summary_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SAR RTP RF-OC 量测消融实验\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- 蒙特卡洛次数：%d\n', Results.mc_runs);
fprintf(fid, '- 高采样参考：每个 SAR 更新帧 %d 个反对称 Gaussian 样本，仅作为数值近似 reference。\n', ...
    Results.ref_sample_count);
fprintf(fid, '- 场景：clean SAR/INS，原始轨迹与固定匹配区序列不变，仅将量测由 range + Doppler 改为 rho/theta/phi，无 VB。\n');
fprintf(fid, '- 匹配区切换比例：%.3f；平均切换数：%.1f / %.1f SAR 更新。\n', ...
    Results.switch_summary.switch_fraction, ...
    Results.switch_summary.mean_switches_per_run, ...
    Results.switch_summary.mean_updates_per_run);
fprintf(fid, '- RF 机制验证口径：先看是否同协方差，再比较当前点云/标准 CKF 点云到高采样 reference 的 `Pzz/Pxz/K` 误差，最后看真实先验误差修正方向。\n');
fprintf(fid, '- OC 机制验证口径：先看 `Delta E_k` 是否按子空间补偿，再用 NEES/coverage 检查最终后验协方差是否更一致。\n');
fprintf(fid, '- Fisher/CRLB 口径：`H^T R_used^{-1} H` 只作为单帧局部几何敏感性代理，不作为严格多帧可观性证明。\n');
if ~isempty(exp_name)
    fprintf(fid, '- 归档编号：[%s](../../experiment_history/artifacts/%s)\n', exp_name, exp_name);
end

write_full_table(fid, Results);
write_rf_table(fid, Results, 'full', '全部 SAR 更新帧');
write_rf_table(fid, Results, 'switch', '匹配区切换帧');
write_reference_table(fid, Results, 'full', '全部 SAR 更新帧');
write_reference_table(fid, Results, 'switch', '匹配区切换帧');
write_update_truth_table(fid, Results, 'full', '全部 SAR 更新帧');
write_update_truth_table(fid, Results, 'switch', '匹配区切换帧');
write_oc_table(fid, Results);
write_consistency_table(fid, Results, 'full', '全部 SAR 更新帧');
write_fisher_table(fid, Results);
write_evidence_review_table(fid, Results);
write_conclusion(fid, Results);

fprintf(fid, '\n## 图\n\n');
fprintf(fid, '- [sar_rtp_rf_oc_measurement_ablation_full_rmse.png](sar_rtp_rf_oc_measurement_ablation_full_rmse.png)：全程位置/速度时间 RMSE。\n');
fprintf(fid, '- [sar_rtp_rf_oc_measurement_ablation_rf_stats.png](sar_rtp_rf_oc_measurement_ablation_rf_stats.png)：同协方差下 RF 与标准 CKF 点云的量测统计差异。\n');
fprintf(fid, '- [sar_rtp_rf_oc_measurement_ablation_oc_chain.png](sar_rtp_rf_oc_measurement_ablation_oc_chain.png)：OC 后验补偿链条。\n');
fprintf(fid, '- [sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png](sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png)：Fisher 信息与 pseudo-CRLB 局部几何代理。\n');
fprintf(fid, '- [sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png](sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png)：当前点云/标准 CKF 点云到高采样 reference 的误差。\n');
fprintf(fid, '- [sar_rtp_rf_oc_measurement_ablation_update_truth.png](sar_rtp_rf_oc_measurement_ablation_update_truth.png)：修正量与真实先验误差的方向关系。\n');
fprintf(fid, '- [sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png](sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png)：NIS、NEES 和 95%% coverage 一致性诊断。\n');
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

function write_rf_table(fid, Results, group, title_text)
fprintf(fid, '\n## RF 机制诊断：%s\n\n', title_text);
fprintf(fid, '| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | theta非线性残差RF/CKF |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.3e | %.3e | %.3e | %.3e | %.3e | %.3e / %.3e | %.3e / %.3e |\n', ...
        M.display_name, ...
        M.stat_mean.(group).std_pred_cov_relerr, ...
        M.stat_mean.(group).rf_pred_cov_relerr, ...
        M.stat_mean.(group).pzz_relerr, ...
        M.stat_mean.(group).pxz_relerr, ...
        M.stat_mean.(group).k_relerr, ...
        M.stat_mean.(group).nonlin_range_rf, ...
        M.stat_mean.(group).nonlin_range_ckf, ...
        M.stat_mean.(group).nonlin_doppler_rf, ...
        M.stat_mean.(group).nonlin_doppler_ckf);
end
end

function write_reference_table(fid, Results, group, title_text)
fprintf(fid, '\n## RF 补证：高采样 reference 对照（%s）\n\n', title_text);
fprintf(fid, '指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。\n\n');
fprintf(fid, '| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    G = M.stat_mean.(group);
    fprintf(fid, '| %s | %.3e / %.3e | %.3e / %.3e | %.3e / %.3e | %.3f | %.3f |\n', ...
        M.display_name, ...
        G.ref_pzz_used_err, G.ref_pzz_std_err, ...
        G.ref_pxz_used_err, G.ref_pxz_std_err, ...
        G.ref_k_used_err, G.ref_k_std_err, ...
        G.ref_k_used_better, G.ref_k_used_gain);
end
end

function write_update_truth_table(fid, Results, group, title_text)
fprintf(fid, '\n## 更新方向补证：%s\n\n', title_text);
fprintf(fid, '指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。\n\n');
fprintf(fid, '| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    G = M.stat_mean.(group);
    fprintf(fid, '| %s | %.4f | %.4f | %.4f | %.4f | %.4f | %.4f |\n', ...
        M.display_name, ...
        G.pos_corr_cos, G.pos_corr_projection, G.pos_error_reduction, ...
        G.vel_corr_cos, G.vel_corr_projection, G.vel_error_reduction);
end
end

function write_oc_table(fid, Results)
fprintf(fid, '\n## OC 机制诊断\n\n');
fprintf(fid, '| 算法 | DeltaE_pos | DeltaE_vel | DeltaE_att | DeltaE_bg | DeltaE_ba | Pkk速度收缩比 | A+速度收缩比 | Pkk位置收缩比 | A+位置收缩比 |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    G = M.stat_mean.full;
    fprintf(fid, '| %s | %.3e | %.3e | %.3e | %.3e | %.3e | %.6f | %.6f | %.6f | %.6f |\n', ...
        M.display_name, G.oc_delta_pos, G.oc_delta_vel, G.oc_delta_att, ...
        G.oc_delta_bg, G.oc_delta_ba, G.oc_post_shrink_vel, ...
        G.oc_a_plus_shrink_vel, G.oc_post_shrink_pos, G.oc_a_plus_shrink_pos);
end
end

function write_consistency_table(fid, Results, group, title_text)
fprintf(fid, '\n## OC 补证：NIS / NEES / coverage（%s）\n\n', title_text);
fprintf(fid, '指标含义：NIS 自由度为 %d，位置/速度 NEES 自由度为 3；95%% coverage 越接近 0.95 越说明协方差覆盖与误差更一致。`active` 是实际传入下一帧的后验协方差，`Pkk` 是未加 OC 目标的标准 Kalman 后验协方差。\n\n', Results.measurement_dim);
fprintf(fid, '| 算法 | NIS | NIS 95%% | active NEES pos/vel | active 95%% pos/vel | Pkk NEES pos/vel | Pkk 95%% pos/vel |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    G = M.stat_mean.(group);
    fprintf(fid, '| %s | %.4f | %.3f | %.4f / %.4f | %.3f / %.3f | %.4f / %.4f | %.3f / %.3f |\n', ...
        M.display_name, ...
        G.nis, G.nis_95_cover, ...
        G.nees_pos, G.nees_vel, ...
        G.nees_pos_95_cover, G.nees_vel_95_cover, ...
        G.nees_pos_kalman, G.nees_vel_kalman, ...
        G.nees_pos_kalman_95_cover, G.nees_vel_kalman_95_cover);
end
end

function write_fisher_table(fid, Results)
fprintf(fid, '\n## Fisher / pseudo-CRLB 局部几何代理\n\n');
fprintf(fid, '| 算法 | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    G = M.stat_mean.full;
    fprintf(fid, '| %s | %.3f | %.3f | %.3e | %.3e | %.3e | %.3e |\n', ...
        M.display_name, G.fisher_rank_pos, G.fisher_rank_vel, ...
        G.fisher_trace_pos, G.fisher_trace_vel, ...
        G.pseudo_crlb_pos, G.pseudo_crlb_vel);
end
end

function write_evidence_review_table(fid, Results)
fprintf(fid, '\n## 证据审查表\n\n');
fprintf(fid, '| 逻辑链 | 判定 | 关键数据 | 能证明什么 | 不能证明什么 |\n');
fprintf(fid, '|---|---|---|---|---|\n');

ckf = metric_by_name(Results, 'CKF-15D');
rf = metric_by_name(Results, 'RF-SUF-only-15D');
veloc = metric_by_name(Results, 'RF-SUF+VelOC-15D');
geomoc = metric_by_name(Results, 'RF-SUF+GeomOC-15D');

rf_ref_strong = finite_gt(rf.stat_mean.full.ref_k_used_better, 0.5) && ...
    finite_gt(rf.stat_mean.full.ref_k_used_gain, 0);
rf_ref_partial = any(finite_gt_vec([ ...
    rf.stat_mean.full.ref_pzz_used_gain, ...
    rf.stat_mean.full.ref_pxz_used_gain, ...
    rf.stat_mean.full.ref_k_used_gain], 0));
fprintf(fid, '| RF 点云是否更接近 reference | %s | K better %.3f, K gain %.3f, Pzz gain %.3f, Pxz gain %.3f | 可支撑 RF 是否改善 SAR 非线性统计积分近似 | reference 是数值近似，不是解析真值 |\n', ...
    evidence_label(rf_ref_strong, rf_ref_partial), ...
    rf.stat_mean.full.ref_k_used_better, rf.stat_mean.full.ref_k_used_gain, ...
    rf.stat_mean.full.ref_pzz_used_gain, rf.stat_mean.full.ref_pxz_used_gain);

rf_pos_strong = finite_gt(rf.stat_mean.full.pos_error_reduction, ckf.stat_mean.full.pos_error_reduction) && ...
    finite_gt(rf.stat_mean.full.pos_corr_cos, ckf.stat_mean.full.pos_corr_cos);
rf_pos_partial = finite_gt(rf.stat_mean.full.pos_error_reduction, ckf.stat_mean.full.pos_error_reduction) || ...
    finite_gt(rf.stat_mean.full.pos_corr_cos, ckf.stat_mean.full.pos_corr_cos);
fprintf(fid, '| RF 位置收益是否来自更好的更新方向 | %s | pos reduction CKF/RF %.4f/%.4f, pos cosine CKF/RF %.4f/%.4f | 可支撑 RF 的位置修正更贴近真实先验误差 | 不能单独证明所有位置误差来源都被 RF 修正 |\n', ...
    evidence_label(rf_pos_strong, rf_pos_partial), ...
    ckf.stat_mean.full.pos_error_reduction, rf.stat_mean.full.pos_error_reduction, ...
    ckf.stat_mean.full.pos_corr_cos, rf.stat_mean.full.pos_corr_cos);

rf_vel_strong = ~finite_gt(rf.stat_mean.full.vel_error_reduction, ckf.stat_mean.full.vel_error_reduction) || ...
    ~finite_gt(rf.stat_mean.full.ref_k_used_gain, 0);
rf_vel_partial = ~finite_gt(rf.stat_mean.full.vel_corr_cos, ckf.stat_mean.full.vel_corr_cos);
fprintf(fid, '| RF 速度子空间未稳定受益 | %s | vel reduction CKF/RF %.4f/%.4f, vel cosine CKF/RF %.4f/%.4f, K gain %.3f | 可解释 RF-only 速度 RMSE 不稳定 | 不能证明速度不可观，只说明该点云策略未稳定改善速度更新 |\n', ...
    evidence_label(rf_vel_strong, rf_vel_partial), ...
    ckf.stat_mean.full.vel_error_reduction, rf.stat_mean.full.vel_error_reduction, ...
    ckf.stat_mean.full.vel_corr_cos, rf.stat_mean.full.vel_corr_cos, ...
    rf.stat_mean.full.ref_k_used_gain);

oc_consistency_strong = closer_to_target(veloc.stat_mean.full.nees_vel, rf.stat_mean.full.nees_vel, 3) && ...
    closer_to_target(veloc.stat_mean.full.nees_vel_95_cover, rf.stat_mean.full.nees_vel_95_cover, 0.95);
oc_consistency_partial = closer_to_target(veloc.stat_mean.full.nees_vel, rf.stat_mean.full.nees_vel, 3) || ...
    closer_to_target(veloc.stat_mean.full.nees_vel_95_cover, rf.stat_mean.full.nees_vel_95_cover, 0.95);
fprintf(fid, '| VelOC 是否改善速度后验一致性 | %s | vel NEES RF/VelOC %.4f/%.4f, coverage RF/VelOC %.3f/%.3f | 可支撑 OC 后验覆盖率或 NEES 更合理 | 不能说明固定 VelOC 是全局最优权重 |\n', ...
    evidence_label(oc_consistency_strong, oc_consistency_partial), ...
    rf.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel, ...
    rf.stat_mean.full.nees_vel_95_cover, veloc.stat_mean.full.nees_vel_95_cover);

oc_not_inflate_strong = closer_to_target(veloc.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel_kalman, 3) && ...
    closer_to_target(veloc.stat_mean.full.nees_vel_95_cover, veloc.stat_mean.full.nees_vel_kalman_95_cover, 0.95);
oc_not_inflate_partial = closer_to_target(veloc.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel_kalman, 3) || ...
    closer_to_target(veloc.stat_mean.full.nees_vel_95_cover, veloc.stat_mean.full.nees_vel_kalman_95_cover, 0.95);
fprintf(fid, '| OC 是否不是简单放大 | %s | VelOC active/Pkk vel NEES %.4f/%.4f, coverage %.3f/%.3f | 若 active 比 Pkk 更接近 df=3/0.95，可支撑补偿有一致性收益 | 若只变大但 coverage/NEES 不改善，只能说 RMSE 有效 |\n', ...
    evidence_label(oc_not_inflate_strong, oc_not_inflate_partial), ...
    veloc.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel_kalman, ...
    veloc.stat_mean.full.nees_vel_95_cover, veloc.stat_mean.full.nees_vel_kalman_95_cover);

geom_strong = closer_to_target(geomoc.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel, 3) && ...
    finite_gt(veloc.whole_vel_rmse, geomoc.whole_vel_rmse);
geom_partial = closer_to_target(geomoc.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel, 3) || ...
    finite_gt(veloc.whole_vel_rmse, geomoc.whole_vel_rmse);
fprintf(fid, '| GeomOC 是否可写成更优 | %s | vel RMSE VelOC/GeomOC %.6f/%.6f, vel NEES VelOC/GeomOC %.4f/%.4f | 若 RMSE 与一致性同时更好，才能写成更优 | 否则只能写成几何解释候选 |\n', ...
    evidence_label(geom_strong, geom_partial), ...
    veloc.whole_vel_rmse, geomoc.whole_vel_rmse, ...
    veloc.stat_mean.full.nees_vel, geomoc.stat_mean.full.nees_vel);
end

function write_conclusion(fid, Results)
fprintf(fid, '\n## 结论\n\n');
rf = metric_by_name(Results, 'RF-SUF-only-15D');
ckf = metric_by_name(Results, 'CKF-15D');
veloc = metric_by_name(Results, 'RF-SUF+VelOC-15D');
geomoc = metric_by_name(Results, 'RF-SUF+GeomOC-15D');
rf_ref_status = evidence_label( ...
    finite_gt(rf.stat_mean.full.ref_k_used_better, 0.5) && finite_gt(rf.stat_mean.full.ref_k_used_gain, 0), ...
    any(finite_gt_vec([rf.stat_mean.full.ref_pzz_used_gain, rf.stat_mean.full.ref_pxz_used_gain, ...
        rf.stat_mean.full.ref_k_used_gain], 0)));
rf_pos_status = evidence_label( ...
    finite_gt(rf.stat_mean.full.pos_error_reduction, ckf.stat_mean.full.pos_error_reduction) && ...
    finite_gt(rf.stat_mean.full.pos_corr_cos, ckf.stat_mean.full.pos_corr_cos), ...
    finite_gt(rf.stat_mean.full.pos_error_reduction, ckf.stat_mean.full.pos_error_reduction) || ...
    finite_gt(rf.stat_mean.full.pos_corr_cos, ckf.stat_mean.full.pos_corr_cos));
oc_consistency_status = evidence_label( ...
    closer_to_target(veloc.stat_mean.full.nees_vel, rf.stat_mean.full.nees_vel, 3) && ...
    closer_to_target(veloc.stat_mean.full.nees_vel_95_cover, rf.stat_mean.full.nees_vel_95_cover, 0.95), ...
    closer_to_target(veloc.stat_mean.full.nees_vel, rf.stat_mean.full.nees_vel, 3) || ...
    closer_to_target(veloc.stat_mean.full.nees_vel_95_cover, rf.stat_mean.full.nees_vel_95_cover, 0.95));
fprintf(fid, '- RF-only 相对 CKF：全程位置 %.3f%%，全程速度 %.3f%%。\n', ...
    gain_from_values(ckf.whole_pos_rmse, rf.whole_pos_rmse), ...
    gain_from_values(ckf.whole_vel_rmse, rf.whole_vel_rmse));
fprintf(fid, '- RF-only 的预测点云协方差误差为 %.3e，标准 CKF 点云协方差误差为 %.3e；因此 RF/CKF 差异不是由预测协方差不匹配直接造成。\n', ...
    rf.stat_mean.full.rf_pred_cov_relerr, rf.stat_mean.full.std_pred_cov_relerr);
fprintf(fid, '- RF reference 证据判定：%s。RF-only 到 reference 的 K 误差 %.3e，标准 CKF 点到 reference 的 K 误差 %.3e；K better fraction %.3f，K gain %.3f。\n', ...
    rf_ref_status, rf.stat_mean.full.ref_k_used_err, rf.stat_mean.full.ref_k_std_err, ...
    rf.stat_mean.full.ref_k_used_better, rf.stat_mean.full.ref_k_used_gain);
fprintf(fid, '- RF 更新方向证据判定：%s。CKF/RF 的位置 error reduction 为 %.4f/%.4f，位置 correction cosine 为 %.4f/%.4f。\n', ...
    rf_pos_status, ckf.stat_mean.full.pos_error_reduction, rf.stat_mean.full.pos_error_reduction, ...
    ckf.stat_mean.full.pos_corr_cos, rf.stat_mean.full.pos_corr_cos);
fprintf(fid, '- RF-only 相对标准 CKF 点云的原始量测统计差异仍需保留：Pzz %.3e、Pxz %.3e、K %.3e；切换帧为 Pzz %.3e、Pxz %.3e、K %.3e。\n', ...
    rf.stat_mean.full.pzz_relerr, rf.stat_mean.full.pxz_relerr, rf.stat_mean.full.k_relerr, ...
    rf.stat_mean.switch.pzz_relerr, rf.stat_mean.switch.pxz_relerr, rf.stat_mean.switch.k_relerr);
fprintf(fid, '- VelOC 相对 RF-only：全程位置 %.3f%%，全程速度 %.3f%%；其 DeltaE_vel 为 %.3e，A+速度收缩比从 %.6f 调整到 %.6f。\n', ...
    gain_from_values(rf.whole_pos_rmse, veloc.whole_pos_rmse), ...
    gain_from_values(rf.whole_vel_rmse, veloc.whole_vel_rmse), ...
    veloc.stat_mean.full.oc_delta_vel, ...
    veloc.stat_mean.full.oc_post_shrink_vel, ...
    veloc.stat_mean.full.oc_a_plus_shrink_vel);
fprintf(fid, '- OC 一致性证据判定：%s。RF-only/VelOC 的速度 NEES 为 %.4f/%.4f，速度 95%% coverage 为 %.3f/%.3f；VelOC active/Pkk 的速度 NEES 为 %.4f/%.4f。\n', ...
    oc_consistency_status, rf.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel, ...
    rf.stat_mean.full.nees_vel_95_cover, veloc.stat_mean.full.nees_vel_95_cover, ...
    veloc.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel_kalman);
fprintf(fid, '- GeomOC 相对 VelOC：全程位置 %.3f%%，全程速度 %.3f%%；只有当 RMSE 与 NEES/coverage 同时占优时，才可写成“更优”，否则只能写成“几何自适应解释候选”。\n', ...
    gain_from_values(veloc.whole_pos_rmse, geomoc.whole_pos_rmse), ...
    gain_from_values(veloc.whole_vel_rmse, geomoc.whole_vel_rmse));
fprintf(fid, '- Fisher 代理显示单帧 rho/theta/phi 对位置直接敏感、对速度无直接量测雅可比；因此速度收益只能来自多帧位置约束与 INS 状态传播的间接耦合，不能写成单帧速度可观。\n');
end

function vals = stat_vector(Results, group, metric)
vals = zeros(numel(Results.metrics), 1);
for i = 1:numel(Results.metrics)
    vals(i) = Results.metrics(i).stat_mean.(group).(metric);
end
end

function g = gain_from_values(base_val, test_val)
g = 100 * (base_val - test_val) / max(abs(base_val), 1e-12);
end

function label = evidence_label(strong, partial)
if strong
    label = '支持';
elseif partial
    label = '部分支持';
else
    label = '不支持';
end
end

function tf = finite_gt(a, b)
tf = isfinite(a) && isfinite(b) && a > b;
end

function tf = finite_gt_vec(a, b)
tf = isfinite(a) & isfinite(b) & a > b;
end

function tf = closer_to_target(candidate, baseline, target)
tf = isfinite(candidate) && isfinite(baseline) && ...
    abs(candidate - target) < abs(baseline - target);
end

function M = metric_by_name(Results, display_name)
idx = find(strcmp({Results.metrics.display_name}, display_name), 1);
if isempty(idx)
    error('Metric not found: %s', display_name);
end
M = Results.metrics(idx);
end

function [exp_dir, exp_name] = archive_experiment(Results, mat_file, summary_file, ...
    full_rmse_plot_file, rf_plot_file, oc_plot_file, fisher_plot_file, ...
    rf_reference_plot_file, update_truth_plot_file, oc_nees_plot_file, artifacts_dir)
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
copyfile(mat_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation.mat'));
copyfile(summary_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation.md'));
copyfile(full_rmse_plot_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation_full_rmse.png'));
copyfile(rf_plot_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation_rf_stats.png'));
copyfile(oc_plot_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation_oc_chain.png'));
copyfile(fisher_plot_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png'));
copyfile(rf_reference_plot_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png'));
copyfile(update_truth_plot_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation_update_truth.png'));
copyfile(oc_nees_plot_file, fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png'));
save(fullfile(exp_dir, 'sar_rtp_rf_oc_measurement_ablation_results.mat'), 'Results');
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

rf = metric_by_name(Results, 'RF-SUF-only-15D');
ckf = metric_by_name(Results, 'CKF-15D');
veloc = metric_by_name(Results, 'RF-SUF+VelOC-15D');
geomoc = metric_by_name(Results, 'RF-SUF+GeomOC-15D');

fprintf(fid, '\n## %s：SAR RTP RF-OC 量测消融实验\n\n', exp_name);
fprintf(fid, '- 实验目的：在原始 SAR/INS 轨迹和匹配区切换不变的前提下，仅把量测由 range+Doppler 改成 rho/theta/phi，检验 RF/OC 能否继续体现机制与性能收益。\n');
fprintf(fid, '- 改动内容：新增 rho/theta/phi 量测模型、角度 residual wrap 和 3 维 reference 统计；保留原始轨迹、INS 编排、匹配区切换、CKF/RF-only/VelOC/GeomOC 四组对比。\n');
fprintf(fid, '- 结果归档：[%s](artifacts/%s)，摘要为 [sar_rtp_rf_oc_measurement_ablation.md](artifacts/%s/sar_rtp_rf_oc_measurement_ablation.md)。\n', ...
    exp_name, exp_name, exp_name);
fprintf(fid, '  - 全程时序 RMSE 图：[sar_rtp_rf_oc_measurement_ablation_full_rmse.png](artifacts/%s/sar_rtp_rf_oc_measurement_ablation_full_rmse.png)\n', exp_name);
fprintf(fid, '  - RF 量测统计图：[sar_rtp_rf_oc_measurement_ablation_rf_stats.png](artifacts/%s/sar_rtp_rf_oc_measurement_ablation_rf_stats.png)\n', exp_name);
fprintf(fid, '  - OC 补偿链条图：[sar_rtp_rf_oc_measurement_ablation_oc_chain.png](artifacts/%s/sar_rtp_rf_oc_measurement_ablation_oc_chain.png)\n', exp_name);
fprintf(fid, '  - Fisher/CRLB 图：[sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png](artifacts/%s/sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png)\n', exp_name);
fprintf(fid, '  - RF reference 图：[sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png](artifacts/%s/sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png)\n', exp_name);
fprintf(fid, '  - 更新方向图：[sar_rtp_rf_oc_measurement_ablation_update_truth.png](artifacts/%s/sar_rtp_rf_oc_measurement_ablation_update_truth.png)\n', exp_name);
fprintf(fid, '  - 一致性图：[sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png](artifacts/%s/sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png)\n', exp_name);

rf_ref_status = evidence_label( ...
    finite_gt(rf.stat_mean.full.ref_k_used_better, 0.5) && finite_gt(rf.stat_mean.full.ref_k_used_gain, 0), ...
    any(finite_gt_vec([rf.stat_mean.full.ref_pzz_used_gain, rf.stat_mean.full.ref_pxz_used_gain, ...
        rf.stat_mean.full.ref_k_used_gain], 0)));
rf_pos_status = evidence_label( ...
    finite_gt(rf.stat_mean.full.pos_error_reduction, ckf.stat_mean.full.pos_error_reduction) && ...
    finite_gt(rf.stat_mean.full.pos_corr_cos, ckf.stat_mean.full.pos_corr_cos), ...
    finite_gt(rf.stat_mean.full.pos_error_reduction, ckf.stat_mean.full.pos_error_reduction) || ...
    finite_gt(rf.stat_mean.full.pos_corr_cos, ckf.stat_mean.full.pos_corr_cos));
oc_consistency_status = evidence_label( ...
    closer_to_target(veloc.stat_mean.full.nees_vel, rf.stat_mean.full.nees_vel, 3) && ...
    closer_to_target(veloc.stat_mean.full.nees_vel_95_cover, rf.stat_mean.full.nees_vel_95_cover, 0.95), ...
    closer_to_target(veloc.stat_mean.full.nees_vel, rf.stat_mean.full.nees_vel, 3) || ...
    closer_to_target(veloc.stat_mean.full.nees_vel_95_cover, rf.stat_mean.full.nees_vel_95_cover, 0.95));

fprintf(fid, '- 结论：RF-only 相对 CKF 全程位置 %.3f%%、速度 %.3f%%；RF reference 证据判定为“%s”，K 到 reference 的 used/std 误差为 %.3e/%.3e，K better fraction %.3f。\n', ...
    gain_from_values(ckf.whole_pos_rmse, rf.whole_pos_rmse), ...
    gain_from_values(ckf.whole_vel_rmse, rf.whole_vel_rmse), ...
    rf_ref_status, rf.stat_mean.full.ref_k_used_err, rf.stat_mean.full.ref_k_std_err, ...
    rf.stat_mean.full.ref_k_used_better);
fprintf(fid, '- 对推理链的影响：RF 更新方向证据判定为“%s”，CKF/RF 的位置 error reduction 为 %.4f/%.4f；VelOC 相对 RF-only 速度 %.3f%%，OC 一致性证据判定为“%s”，RF/VelOC 的速度 NEES 为 %.4f/%.4f，coverage 为 %.3f/%.3f。\n', ...
    rf_pos_status, ckf.stat_mean.full.pos_error_reduction, rf.stat_mean.full.pos_error_reduction, ...
    gain_from_values(rf.whole_vel_rmse, veloc.whole_vel_rmse), ...
    oc_consistency_status, rf.stat_mean.full.nees_vel, veloc.stat_mean.full.nees_vel, ...
    rf.stat_mean.full.nees_vel_95_cover, veloc.stat_mean.full.nees_vel_95_cover);
fprintf(fid, '- GeomOC 解释：GeomOC 相对 VelOC 位置 %.3f%%、速度 %.3f%%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。\n', ...
    gain_from_values(veloc.whole_pos_rmse, geomoc.whole_pos_rmse), ...
    gain_from_values(veloc.whole_vel_rmse, geomoc.whole_vel_rmse));
fprintf(fid, '- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。\n');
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

function names = mechanism_stat_names()
names = {'std_pred_cov_relerr', 'rf_pred_cov_relerr', ...
    'pzz_relerr', 'pxz_relerr', 'k_relerr', 'zpred_diff_norm', ...
    'nonlin_range_rf', 'nonlin_doppler_rf', ...
    'nonlin_range_ckf', 'nonlin_doppler_ckf', ...
    'pxz_pos_range_rf', 'pxz_vel_range_rf', ...
    'pxz_pos_doppler_rf', 'pxz_vel_doppler_rf', ...
    'pxz_pos_range_ckf', 'pxz_vel_range_ckf', ...
    'pxz_pos_doppler_ckf', 'pxz_vel_doppler_ckf', ...
    'k_pos_range_rf', 'k_vel_range_rf', ...
    'k_pos_doppler_rf', 'k_vel_doppler_rf', ...
    'k_pos_range_ckf', 'k_vel_range_ckf', ...
    'k_pos_doppler_ckf', 'k_vel_doppler_ckf', ...
    'fisher_rank_posvel', 'fisher_rank_pos', 'fisher_rank_vel', ...
    'fisher_trace_posvel', 'fisher_trace_pos', 'fisher_trace_vel', ...
    'pseudo_crlb_posvel', 'pseudo_crlb_pos', 'pseudo_crlb_vel', ...
    'oc_delta_pos', 'oc_delta_vel', 'oc_delta_att', 'oc_delta_bg', 'oc_delta_ba', ...
    'oc_post_shrink_pos', 'oc_post_shrink_vel', ...
    'oc_a_plus_shrink_pos', 'oc_a_plus_shrink_vel', ...
    'ref_z_used_err', 'ref_z_std_err', 'ref_z_used_gain', 'ref_z_used_better', ...
    'ref_pzz_used_err', 'ref_pzz_std_err', 'ref_pzz_used_gain', 'ref_pzz_used_better', ...
    'ref_pxz_used_err', 'ref_pxz_std_err', 'ref_pxz_used_gain', 'ref_pxz_used_better', ...
    'ref_k_used_err', 'ref_k_std_err', 'ref_k_used_gain', 'ref_k_used_better', ...
    'pos_corr_cos', 'vel_corr_cos', ...
    'pos_corr_projection', 'vel_corr_projection', ...
    'pos_error_reduction', 'vel_error_reduction', ...
    'nis', 'nis_abs_err', 'nis_95_cover', ...
    'nees_pos', 'nees_vel', ...
    'nees_pos_abs_err', 'nees_vel_abs_err', ...
    'nees_pos_95_cover', 'nees_vel_95_cover', ...
    'nees_pos_kalman', 'nees_vel_kalman', ...
    'nees_pos_kalman_abs_err', 'nees_vel_kalman_abs_err', ...
    'nees_pos_kalman_95_cover', 'nees_vel_kalman_95_cover'};
end

function ensure_dir(path_name)
if exist(path_name, 'dir') ~= 7
    mkdir(path_name);
end
end
