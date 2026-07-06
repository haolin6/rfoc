function Results = run_src_wrong_match_association_diagnostic(mc_runs, opts)
% RUN_SRC_WRONG_MATCH_ASSOCIATION_DIAGNOSTIC Study SAR wrong association errors.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end
if nargin < 2 || isempty(opts)
    opts = struct();
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
filter_ids = get_opt(opts, 'filter_ids', { ...
    'ckf_15d', ...
    'huber_ckf_15d', ...
    'studentt_ckf_15d', ...
    'vrf_switch_ckf_15d', ...
    'rocrckf_credgate_15d'});
Scenarios = default_scenarios(opts);
Registry = select_registry(filter_ids);

ScenarioResults = repmat(struct(), 1, numel(Scenarios));
for s = 1:numel(Scenarios)
    Scenario = Scenarios(s);
    scene_opts = merge_structs(opts, Scenario.opts);
    scene_opts.use_loaded_map = true;
    scene_opts.num_load = get_opt(scene_opts, 'num_load', 50);

    reference_scene = build_src_scene_15d(1, scene_opts);
    loaded_landmarks = reference_scene.landmark_map.centers;
    selection_meta = reference_scene.landmark_map.selection;
    scene_opts.loaded_landmarks = loaded_landmarks;
    scene_opts.loaded_landmark_selection = selection_meta;
    reference_scene = build_src_scene_15d(1, scene_opts);

    fprintf('\n[%s] %s (%d MC runs)\n', Scenario.id, Scenario.description, mc_runs);
    Geometry = analyze_wrong_match_geometry(reference_scene);
    Metrics = run_mc_for_scenario(mc_runs, scene_opts, Registry, reference_scene);

    ScenarioResults(s).id = Scenario.id;
    ScenarioResults(s).description = Scenario.description;
    ScenarioResults(s).scene_opts = scene_opts;
    ScenarioResults(s).measurement_summary = summarize_measurement(reference_scene);
    ScenarioResults(s).geometry = Geometry;
    ScenarioResults(s).metrics = Metrics;
    ScenarioResults(s).time_vector = reference_scene.time_vector;
    ScenarioResults(s).scene_summary = struct( ...
        'loaded_matching_areas', size(loaded_landmarks, 2), ...
        'match_area_selection', selection_meta);
end

Results = struct();
Results.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Results.mc_runs = mc_runs;
Results.filter_ids = filter_ids;
Results.registry = Registry;
Results.scenarios = ScenarioResults;
Results.summary = synthesize_results(ScenarioResults);
Results.output_files = struct( ...
    'mat', fullfile(script_dir, 'src_wrong_match_association_results.mat'), ...
    'png', fullfile(script_dir, 'src_wrong_match_association_diagnostic.png'), ...
    'md', fullfile(script_dir, 'src_wrong_match_association_report.md'));

save(Results.output_files.mat, 'Results');
plot_wrong_match_diagnostic(Results, Results.output_files.png);
write_wrong_match_report(Results, Results.output_files.md);

fprintf('\nSaved: %s\n', Results.output_files.mat);
fprintf('Saved: %s\n', Results.output_files.png);
fprintf('Saved: %s\n', Results.output_files.md);
end

function Scenarios = default_scenarios(opts)
common = struct();
common.num_load = get_opt(opts, 'num_load', 50);
Scenarios = repmat(struct('id', '', 'description', '', 'opts', struct()), 1, 5);

Scenarios(1).id = 'clean';
Scenarios(1).description = 'clean reference';
Scenarios(1).opts = merge_structs(common, struct( ...
    'measurement_scenario', 'clean', ...
    'outlier_model', 'variance_burst', ...
    'outlier_sigma_scale', 1.0, ...
    'outlier_mean_shift', [0; 0]));

Scenarios(2).id = 'variance_sigma3';
Scenarios(2).description = 'zero-mean variance burst, sigma x3';
Scenarios(2).opts = merge_structs(common, struct( ...
    'measurement_scenario', 'outlier_only', ...
    'outlier_model', 'variance_burst', ...
    'outlier_sigma_scale', 3.0, ...
    'outlier_mean_shift', [0; 0]));

Scenarios(3).id = 'mean_shift_r50_d333';
Scenarios(3).description = 'constant range/doppler mean shift, +50 m and +333 channel units';
Scenarios(3).opts = merge_structs(common, struct( ...
    'measurement_scenario', 'outlier_only', ...
    'outlier_model', 'mean_shift', ...
    'outlier_sigma_scale', 1.0, ...
    'outlier_mean_shift', [50; 333]));

Scenarios(4).id = 'wrong_match_nearest_delay3';
Scenarios(4).description = 'wrong association a->nearest b, switch visible on the third SAR update';
Scenarios(4).opts = merge_structs(common, struct( ...
    'measurement_scenario', 'outlier_only', ...
    'outlier_model', 'wrong_match', ...
    'outlier_sigma_scale', 1.0, ...
    'outlier_mean_shift', [0; 0], ...
    'wrong_match_enable', true, ...
    'wrong_match_neighbor_policy', 'nearest_visible', ...
    'wrong_match_delay_updates', 2, ...
    'wrong_match_neighbor_max_km', 5));

Scenarios(5).id = 'wrong_match_random_neighbor';
Scenarios(5).description = 'wrong association a->random nearby visible b, switch visible on the third SAR update';
Scenarios(5).opts = merge_structs(Scenarios(4).opts, struct( ...
    'wrong_match_neighbor_policy', 'random_neighbor'));
end

function Registry = select_registry(filter_ids)
All = get_src_filter_registry_15d();
Registry = repmat(All(1), 0, 1);
for i = 1:numel(filter_ids)
    idx = find(strcmp({All.id}, filter_ids{i}), 1);
    if isempty(idx)
        error('run_src_wrong_match_association_diagnostic:UnknownFilter', ...
            'Unknown filter id: %s', filter_ids{i});
    end
    Registry(end + 1) = All(idx); %#ok<AGROW>
end
end

function Metrics = run_mc_for_scenario(mc_runs, scene_opts, Registry, reference_scene)
num_filters = numel(Registry);
N = reference_scene.N;
Acc = repmat(acc_template(N), 1, num_filters);
Masks = build_metric_masks(reference_scene);

for run_idx = 1:mc_runs
    Scene = build_src_scene_15d(run_idx, scene_opts);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    fprintf('  MC run %d/%d\n', run_idx, mc_runs);
    for i = 1:num_filters
        FilterDef = Registry(i);
        FilterCfg = build_src_filter_cfg_15d(FilterDef, LandmarkHistory.full);
        try
            [Estimates, Diag] = dispatch_filter(Scene, FilterDef, FilterCfg); %#ok<ASGLU>
            pos_err = Estimates.pos - Scene.truth.p;
            vel_err = Estimates.vel - Scene.truth.v;
            pos_norm_sq = sum(pos_err.^2, 1);
            vel_norm_sq = sum(vel_err.^2, 1);
            Acc(i).valid_runs = Acc(i).valid_runs + 1;
            Acc(i).sse_pos_curve = Acc(i).sse_pos_curve + pos_norm_sq;
            Acc(i).sse_vel_curve = Acc(i).sse_vel_curve + vel_norm_sq;
            Acc(i).max_pos_error = max(Acc(i).max_pos_error, sqrt(max(pos_norm_sq)));
            Acc(i).max_vel_error = max(Acc(i).max_vel_error, sqrt(max(vel_norm_sq)));
        catch ME
            Acc(i).failed_runs = Acc(i).failed_runs + 1;
            if numel(Acc(i).failure_messages) < 5
                Acc(i).failure_messages{end + 1} = sprintf('run %d: %s', run_idx, ME.message); %#ok<AGROW>
            end
            fprintf('    %s failed on run %d: %s\n', ...
                FilterDef.display_name, run_idx, ME.message);
        end
    end
end

Metrics = finalize_metrics(Registry, Acc, mc_runs, Masks);
end

function [Estimates, Diag] = dispatch_filter(Scene, FilterDef, FilterCfg)
if strcmp(FilterDef.filter_mode, 'ieskf')
    [Estimates, Diag] = run_src_ieskf_filter(Scene, FilterCfg);
else
    [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
end
end

function Masks = build_metric_masks(Scene)
Masks = struct();
Masks.whole = true(1, Scene.N);
Masks.clean = Scene.measurement.phase_masks_full.clean;
Masks.event = Scene.measurement.phase_masks_full.outlier;
Masks.recovery = Scene.measurement.phase_masks_full.recovery;
Masks.wrong = false(1, Scene.N);
Masks.switched = false(1, Scene.N);
if isfield(Scene.measurement, 'wrong_match')
    Plan = Scene.measurement.wrong_match;
    Masks.event = Plan.event_mask_full;
    Masks.wrong = Plan.wrong_mask_full;
    Masks.switched = Plan.delay_phase_full == 2;
end
end

function Acc = acc_template(N)
Acc = struct();
Acc.valid_runs = 0;
Acc.failed_runs = 0;
Acc.sse_pos_curve = zeros(1, N);
Acc.sse_vel_curve = zeros(1, N);
Acc.max_pos_error = 0;
Acc.max_vel_error = 0;
Acc.failure_messages = cell(0, 1);
end

function Metrics = finalize_metrics(Registry, Acc, mc_runs, Masks)
Metrics = repmat(metric_template(), 1, numel(Registry));
for i = 1:numel(Registry)
    Metrics(i).id = Registry(i).id;
    Metrics(i).display_name = Registry(i).display_name;
    Metrics(i).filter_mode = Registry(i).filter_mode;
    Metrics(i).valid_runs = Acc(i).valid_runs;
    Metrics(i).failed_runs = Acc(i).failed_runs;
    Metrics(i).failure_messages = Acc(i).failure_messages;
    Metrics(i).status = 'ok';
    if Acc(i).valid_runs < mc_runs
        Metrics(i).status = 'partial';
    end
    if Acc(i).valid_runs == 0
        Metrics(i).status = 'failed';
        continue;
    end
    Metrics(i).rmse_pos_curve = sqrt(Acc(i).sse_pos_curve / Acc(i).valid_runs);
    Metrics(i).rmse_vel_curve = sqrt(Acc(i).sse_vel_curve / Acc(i).valid_runs);
    Metrics(i).whole_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, Acc(i).valid_runs, Masks.whole);
    Metrics(i).whole_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, Acc(i).valid_runs, Masks.whole);
    Metrics(i).clean_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, Acc(i).valid_runs, Masks.clean);
    Metrics(i).clean_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, Acc(i).valid_runs, Masks.clean);
    Metrics(i).event_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, Acc(i).valid_runs, Masks.event);
    Metrics(i).event_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, Acc(i).valid_runs, Masks.event);
    Metrics(i).wrong_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, Acc(i).valid_runs, Masks.wrong);
    Metrics(i).wrong_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, Acc(i).valid_runs, Masks.wrong);
    Metrics(i).switched_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, Acc(i).valid_runs, Masks.switched);
    Metrics(i).switched_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, Acc(i).valid_runs, Masks.switched);
    Metrics(i).recovery_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, Acc(i).valid_runs, Masks.recovery);
    Metrics(i).recovery_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, Acc(i).valid_runs, Masks.recovery);
    Metrics(i).final_pos_rmse = Metrics(i).rmse_pos_curve(end);
    Metrics(i).final_vel_rmse = Metrics(i).rmse_vel_curve(end);
    Metrics(i).max_pos_error = Acc(i).max_pos_error;
    Metrics(i).max_vel_error = Acc(i).max_vel_error;
end
end

function value = phase_rmse(sse_curve, valid_runs, mask)
mask = logical(mask);
if valid_runs <= 0 || ~any(mask)
    value = nan;
    return;
end
value = sqrt(sum(sse_curve(mask)) / (valid_runs * nnz(mask)));
end

function M = metric_template()
M = struct();
M.id = '';
M.display_name = '';
M.filter_mode = '';
M.status = '';
M.valid_runs = 0;
M.failed_runs = 0;
M.failure_messages = cell(0, 1);
M.rmse_pos_curve = [];
M.rmse_vel_curve = [];
M.whole_pos_rmse = nan;
M.whole_vel_rmse = nan;
M.clean_pos_rmse = nan;
M.clean_vel_rmse = nan;
M.event_pos_rmse = nan;
M.event_vel_rmse = nan;
M.wrong_pos_rmse = nan;
M.wrong_vel_rmse = nan;
M.switched_pos_rmse = nan;
M.switched_vel_rmse = nan;
M.recovery_pos_rmse = nan;
M.recovery_vel_rmse = nan;
M.final_pos_rmse = nan;
M.final_vel_rmse = nan;
M.max_pos_error = nan;
M.max_vel_error = nan;
end

function Geometry = analyze_wrong_match_geometry(Scene)
Geometry = struct();
Geometry.available = false;
Geometry.classification = 'not_applicable';
Geometry.event_update_count = 0;
Geometry.mismatch_update_count = 0;
Geometry.third_frame_switch_occurred = false;
Geometry.delta_z = nan(2, numel(Scene.sar_frame_indices));
Geometry.delta_z_nominal = nan(2, numel(Scene.sar_frame_indices));
Geometry.nis = nan(1, numel(Scene.sar_frame_indices));
Geometry.whitened_norm = nan(1, numel(Scene.sar_frame_indices));
Geometry.assumed_idx_update = zeros(1, numel(Scene.sar_frame_indices));
Geometry.actual_idx_update = zeros(1, numel(Scene.sar_frame_indices));
Geometry.delay_phase_update = zeros(1, numel(Scene.sar_frame_indices));
Geometry.stats = empty_geometry_stats();

if ~isfield(Scene.measurement, 'wrong_match')
    return;
end

Plan = Scene.measurement.wrong_match;
Geometry.available = true;
Geometry.policy = Plan.policy;
Geometry.episode_ranges = Plan.episode_ranges;
Geometry.event_update_count = nnz(Plan.event_mask_update);
Geometry.mismatch_update_count = nnz(Plan.wrong_mask_update);
Geometry.third_frame_switch_occurred = Plan.third_frame_switch_occurred;
Geometry.assumed_idx_update = Plan.assumed_idx_update;
Geometry.actual_idx_update = Plan.actual_idx_update;
Geometry.delay_phase_update = Plan.delay_phase_update;
Geometry.neighbor_distance_m = Plan.actual_neighbor_distance_m;

for u = 1:numel(Scene.sar_frame_indices)
    assumed_idx = Plan.assumed_idx_update(u);
    actual_idx = Plan.actual_idx_update(u);
    if assumed_idx <= 0 || actual_idx <= 0
        continue;
    end
    k = Scene.sar_frame_indices(u);
    true_p = Scene.truth.p(:, k);
    true_v = Scene.truth.v(:, k);
    assumed_nominal = Scene.landmark_map.centers(:, assumed_idx);
    actual_nominal = Scene.landmark_map.centers(:, actual_idx);
    assumed_actual = assumed_nominal + ...
        Scene.landmark_map.landmark_std * Scene.measurement.landmark_noise_draws(:, assumed_idx, u);
    actual_actual = actual_nominal + ...
        Scene.landmark_map.landmark_std * Scene.measurement.landmark_noise_draws(:, actual_idx, u);
    z_assumed = sar_measurement_from_landmark(true_p, true_v, assumed_actual, Scene.measurement.lambda);
    z_actual = sar_measurement_from_landmark(true_p, true_v, actual_actual, Scene.measurement.lambda);
    z_assumed_nom = sar_measurement_from_landmark(true_p, true_v, assumed_nominal, Scene.measurement.lambda);
    z_actual_nom = sar_measurement_from_landmark(true_p, true_v, actual_nominal, Scene.measurement.lambda);
    dz = z_actual - z_assumed;
    dz_nom = z_actual_nom - z_assumed_nom;
    R_eq = nominal_sar_cov(true_p, true_v, assumed_nominal, Scene);
    Geometry.delta_z(:, u) = dz;
    Geometry.delta_z_nominal(:, u) = dz_nom;
    Geometry.nis(u) = dz' / R_eq * dz;
    Geometry.whitened_norm(u) = sqrt(max(Geometry.nis(u), 0));
end

Geometry.stats = summarize_geometry_stats(Geometry, Plan.wrong_mask_update);
Geometry.classification = classify_geometry(Geometry);
end

function Stats = summarize_geometry_stats(Geometry, mask)
Stats = empty_geometry_stats();
mask = logical(mask) & all(isfinite(Geometry.delta_z), 1);
if ~any(mask)
    return;
end
dz = Geometry.delta_z(:, mask);
nis = Geometry.nis(mask);
wn = Geometry.whitened_norm(mask);
Stats.mean_delta = mean(dz, 2);
Stats.std_delta = std(dz, 0, 2);
Stats.mean_abs_delta = mean(abs(dz), 2);
Stats.mean_nis = mean(nis);
Stats.median_nis = median(nis);
Stats.max_nis = max(nis);
Stats.mean_whitened_norm = mean(wn);
Stats.p95_whitened_norm = percentile_value(wn, 95);
Stats.lag1_corr_range = lag1_corr(dz(1, :));
Stats.lag1_corr_doppler = lag1_corr(dz(2, :));
end

function Stats = empty_geometry_stats()
Stats = struct();
Stats.mean_delta = [nan; nan];
Stats.std_delta = [nan; nan];
Stats.mean_abs_delta = [nan; nan];
Stats.mean_nis = nan;
Stats.median_nis = nan;
Stats.max_nis = nan;
Stats.mean_whitened_norm = nan;
Stats.p95_whitened_norm = nan;
Stats.lag1_corr_range = nan;
Stats.lag1_corr_doppler = nan;
end

function label = classify_geometry(Geometry)
if ~Geometry.available || Geometry.mismatch_update_count == 0
    label = 'not_applicable';
    return;
end
if contains(Geometry.policy, 'random')
    label = 'discrete_association_mixture';
else
    label = 'conditional_time_varying_mean_shift';
end
end

function z = sar_measurement_from_landmark(true_p, true_v, landmark_pos, lambda)
r = landmark_pos - true_p;
rho = max(norm(r), 1e-8);
u = r / rho;
z = [rho; (2 / lambda) * (true_v' * u)];
end

function R_eq = nominal_sar_cov(p, v, landmark, Scene)
r = landmark - p;
rho = max(norm(r), 1e-8);
u = r / rho;
v_r = v' * u;
H_fd_p = (2 / (Scene.measurement.lambda * rho)) * (v_r * u' - v');
J_lm = [u'; -H_fd_p];
R_eq = diag([Scene.measurement.sigma_R^2, Scene.measurement.sigma_fd^2]) + ...
    (Scene.landmark_map.landmark_std^2) * (J_lm * J_lm');
R_eq = 0.5 * (R_eq + R_eq') + 1e-9 * eye(2);
end

function summary = summarize_measurement(Scene)
m = Scene.measurement;
summary = struct();
summary.measurement_scenario = m.measurement_scenario;
summary.outlier_model = m.outlier_model;
summary.outlier_sigma_scale = m.outlier_sigma_scale;
summary.outlier_mean_shift = m.outlier_mean_shift;
summary.outlier_frame_ranges = m.outlier_frame_ranges;
summary.num_clean_updates = nnz(m.phase_masks_update.clean);
summary.num_event_updates = nnz(m.phase_masks_update.outlier);
summary.num_recovery_updates = nnz(m.phase_masks_update.recovery);
summary.wrong_match_enabled = isfield(m, 'wrong_match');
if isfield(m, 'wrong_match')
    summary.wrong_mismatch_updates = nnz(m.wrong_match.wrong_mask_update);
    summary.third_frame_switch_occurred = m.wrong_match.third_frame_switch_occurred;
end
end

function Synthesis = synthesize_results(ScenarioResults)
Synthesis = struct();
Synthesis.primary_conclusion = ['Wrong SAR association is not just large R. ', ...
    'A fixed a-to-b episode is best read as conditional time-varying mean shift; ', ...
    'random nearby identity errors can look variance-like only after marginalizing over discrete associations.'];
Synthesis.model_recommendation = ['Use explicit association-state or fixed-lag multi-hypothesis modeling ', ...
    'for identity errors; per-area bias augmentation only models fixed map-point bias, not mistaken identity.'];
Synthesis.all_runs_valid = true;
for s = 1:numel(ScenarioResults)
    valid = [ScenarioResults(s).metrics.valid_runs];
    Synthesis.all_runs_valid = Synthesis.all_runs_valid && all(valid == valid(1));
end
end

function plot_wrong_match_diagnostic(Results, png_file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1280, 840]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('SRC wrong-match association diagnostic (%d MC runs)', Results.mc_runs), ...
    'Interpreter', 'none');

idx_near = find(strcmp({Results.scenarios.id}, 'wrong_match_nearest_delay3'), 1);
if isempty(idx_near)
    idx_near = numel(Results.scenarios);
end
Near = Results.scenarios(idx_near);
G = Near.geometry;
updates = 1:size(G.delta_z, 2);

nexttile;
plot(updates, G.delta_z(1, :), '-o', 'LineWidth', 1.0);
hold on;
plot(updates, G.delta_z(2, :), '-s', 'LineWidth', 1.0);
xlabel('SAR update');
ylabel('delta z');
title('Wrong-match measurement offset');
legend({'range', 'doppler'}, 'Location', 'best');
grid on;

nexttile;
stem(updates, G.whitened_norm, 'filled');
xlabel('SAR update');
ylabel('sqrt(NIS)');
title('Whitened offset magnitude');
grid on;

nexttile;
plot_filter_curves(Near.time_vector, Near.metrics, 'rmse_pos_curve');
title('Nearest wrong-match position RMSE');
ylabel('position RMSE / m');
grid on;

nexttile;
ckf_event = nan(1, numel(Results.scenarios));
ckf_recovery = nan(1, numel(Results.scenarios));
labels = cell(1, numel(Results.scenarios));
for s = 1:numel(Results.scenarios)
    labels{s} = Results.scenarios(s).id;
    idx = find(strcmp({Results.scenarios(s).metrics.id}, 'ckf_15d'), 1);
    if ~isempty(idx)
        ckf_event(s) = Results.scenarios(s).metrics(idx).event_pos_rmse;
        ckf_recovery(s) = Results.scenarios(s).metrics(idx).recovery_pos_rmse;
    end
end
bar([ckf_event(:), ckf_recovery(:)]);
set(gca, 'XTick', 1:numel(labels), 'XTickLabel', labels, 'XTickLabelRotation', 25);
ylabel('CKF position RMSE / m');
title('CKF event vs recovery');
legend({'event', 'recovery'}, 'Location', 'best');
grid on;

exportgraphics(fig, png_file, 'Resolution', 160);
close(fig);
end

function plot_filter_curves(time_vector, Metrics, curve_field)
hold on;
for i = 1:numel(Metrics)
    if isfield(Metrics(i), curve_field) && ~isempty(Metrics(i).(curve_field))
        plot(time_vector, Metrics(i).(curve_field), 'LineWidth', 1.1, ...
            'DisplayName', Metrics(i).display_name);
    end
end
xlabel('time / s');
legend('Location', 'best', 'Interpreter', 'none');
end

function write_wrong_match_report(Results, md_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('run_src_wrong_match_association_diagnostic:OpenReportFailed', ...
        'Cannot open report file: %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC 错匹配建模诊断\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- MC 次数：%d\n', Results.mc_runs);
fprintf(fid, '- 对比滤波器：`%s`\n', strjoin(Results.filter_ids, '`, `'));
fprintf(fid, '- 图：`%s`\n\n', Results.output_files.png);

fprintf(fid, '## 结论摘要\n\n');
fprintf(fid, '1. 错匹配不是单纯的 `R` 放大：固定 `a -> b` 时，条件在具体匹配对和帧上看是确定的 `h(x,s_b)-h(x,s_a)` 偏移。\n');
fprintf(fid, '2. 因而单次固定错配更接近“时变均值偏移”；只有把随机邻居身份混合后，总体统计才可能伪装成方差放大或厚尾。\n');
fprintf(fid, '3. 第三帧切换对应 hidden association / fixed-lag 多假设问题；per-area bias 增广只能解释地图点固定偏差，不能完整解释身份错配。\n\n');

fprintf(fid, '## 几何一致性检查\n\n');
fprintf(fid, '| Scenario | mismatch updates | third-frame switch | class | mean dR | mean dD | std dR | std dD | mean NIS | p95 sqrt(NIS) |\n');
fprintf(fid, '|---|---:|---|---|---:|---:|---:|---:|---:|---:|\n');
for s = 1:numel(Results.scenarios)
    R = Results.scenarios(s);
    G = R.geometry;
    fprintf(fid, '| %s | %d | %s | %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        R.id, G.mismatch_update_count, bool_text(G.third_frame_switch_occurred), ...
        G.classification, G.stats.mean_delta(1), G.stats.mean_delta(2), ...
        G.stats.std_delta(1), G.stats.std_delta(2), G.stats.mean_nis, ...
        G.stats.p95_whitened_norm);
end

fprintf(fid, '\n## 滤波 RMSE 对照\n\n');
for s = 1:numel(Results.scenarios)
    R = Results.scenarios(s);
    fprintf(fid, '### %s\n\n', R.id);
    fprintf(fid, '- %s\n', R.description);
    fprintf(fid, '- event updates: %d, recovery updates: %d\n\n', ...
        R.measurement_summary.num_event_updates, R.measurement_summary.num_recovery_updates);
    fprintf(fid, '| Filter | valid | whole pos | event pos | wrong pos | switched pos | recovery pos | final pos | whole vel | event vel | recovery vel |\n');
    fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
    for i = 1:numel(R.metrics)
        M = R.metrics(i);
        fprintf(fid, '| %s | %d | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
            M.display_name, M.valid_runs, M.whole_pos_rmse, M.event_pos_rmse, ...
            M.wrong_pos_rmse, M.switched_pos_rmse, M.recovery_pos_rmse, ...
            M.final_pos_rmse, M.whole_vel_rmse, M.event_vel_rmse, M.recovery_vel_rmse);
    end
    fprintf(fid, '\n');
end

fprintf(fid, '## 建模建议\n\n');
fprintf(fid, '- 如果实验目标是“错把 a 当成 b”，优先用离散关联状态或 fixed-lag multi-hypothesis 表达，而不是只调 `R`。\n');
fprintf(fid, '- 如果只想做鲁棒滤波压力测试，可把固定 `a -> b` 近似成均值偏移控制，把 random neighbor 近似成离散混合/厚尾控制。\n');
fprintf(fid, '- 如果研究的是每个匹配区自己的固定位置误差，才对应 per-area latent bias 增广；这和身份错配是相邻但不同的问题。\n');
end

function out = bool_text(tf)
if tf
    out = 'yes';
else
    out = 'no';
end
end

function p = percentile_value(x, pct)
x = sort(x(isfinite(x)));
if isempty(x)
    p = nan;
    return;
end
idx = max(1, min(numel(x), ceil((pct / 100) * numel(x))));
p = x(idx);
end

function c = lag1_corr(x)
x = x(:);
x = x(isfinite(x));
if numel(x) < 3 || std(x(1:end-1)) < 1e-12 || std(x(2:end)) < 1e-12
    c = nan;
    return;
end
C = corrcoef(x(1:end-1), x(2:end));
c = C(1, 2);
end

function merged = merge_structs(a, b)
merged = a;
if isempty(merged)
    merged = struct();
end
if isempty(b)
    return;
end
names = fieldnames(b);
for i = 1:numel(names)
    merged.(names{i}) = b.(names{i});
end
end

function value = get_opt(opts, name, default_value)
value = default_value;
if isstruct(opts) && isfield(opts, name) && ~isempty(opts.(name))
    value = opts.(name);
end
end
