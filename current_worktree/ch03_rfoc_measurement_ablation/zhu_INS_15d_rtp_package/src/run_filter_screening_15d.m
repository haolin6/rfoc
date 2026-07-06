function Results = run_filter_screening_15d(PackageCfg, Registry)
% RUN_FILTER_SCREENING_15D Run fair Monte Carlo screening for 15D filters.

if nargin < 1 || isempty(PackageCfg)
    PackageCfg = default_15d_package_config();
end
if nargin < 2 || isempty(Registry)
    Registry = get_candidate_filter_registry_15d();
end

ensure_dir(PackageCfg.results_latest_dir);
ensure_dir(PackageCfg.docs_dir);
ensure_dir(PackageCfg.experiment_history_dir);
ensure_dir(PackageCfg.artifacts_dir);

BaseConfig = PackageCfg.base_config;
BaseConfig.sim.num_runs = PackageCfg.mc_runs;
BaseConfig.paths.results_latest_dir = PackageCfg.results_latest_dir;

[ExecRegistry, ExecMap] = unique_execution_registry(Registry);
num_exec = numel(ExecRegistry);
num_alg = numel(Registry);
num_scenarios = numel(PackageCfg.measurement_scenarios);

ScenarioResults = repmat(struct(), 1, num_scenarios);
fprintf('15D filter screening: %d listed filters, %d unique 15D mechanisms, %d MC runs.\n', ...
    num_alg, num_exec, PackageCfg.mc_runs);

for s = 1:num_scenarios
    scenario_name = PackageCfg.measurement_scenarios{s};
    ScenarioConfig = BaseConfig;
    ScenarioConfig.measurement.measurement_scenario = scenario_name;
    ScenarioConfig.measurement.outlier_model = BaseConfig.measurement.outlier_model;
    ScenarioConfig.measurement.outlier_sigma_scale = BaseConfig.measurement.outlier_sigma_scale;
    fprintf('Scenario %s: starting.\n', scenario_name);

    FirstScene = generate_zhu_ins_scene(ScenarioConfig, 1);
    N = FirstScene.N;
    Acc = init_accumulators(num_exec, N);
    plot_outlier_idx = get_outlier_full_indices(FirstScene);

    for run_idx = 1:PackageCfg.mc_runs
        Scene = generate_zhu_ins_scene(ScenarioConfig, run_idx);
        LandmarkHistory = precompute_fixed_landmark_history(Scene);
        outlier_idx = get_outlier_full_indices(Scene);

        for e = 1:num_exec
            FilterCfg = build_filter_cfg_15d(ScenarioConfig, ExecRegistry(e), LandmarkHistory.full);
            [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg, outlier_idx, PackageCfg.divergence);
            if ok
                Acc(e) = add_run_metrics(Acc(e), RunMetrics);
            else
                Acc(e) = add_failure(Acc(e), run_idx, Failure);
            end
        end
        fprintf('Scenario %s: MC run %d/%d finished.\n', ...
            scenario_name, run_idx, PackageCfg.mc_runs);
        Checkpoint = struct();
        Checkpoint.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
        Checkpoint.scenario_index = s;
        Checkpoint.scenario_name = scenario_name;
        Checkpoint.run_idx = run_idx;
        Checkpoint.package_cfg = PackageCfg;
        Checkpoint.exec_registry = ExecRegistry;
        Checkpoint.accumulators = Acc;
        save(fullfile(PackageCfg.results_latest_dir, 'filter_screening_15d_checkpoint.mat'), 'Checkpoint');
    end

    ExecMetrics = finalize_metrics(Acc, ExecRegistry, PackageCfg.mc_runs);
    AlgoMetrics = ExecMetrics(ExecMap);
    ScenarioResults(s).name = scenario_name;
    ScenarioResults(s).config = ScenarioConfig;
    ScenarioResults(s).time_vector = FirstScene.time_vector;
    ScenarioResults(s).outlier_full_indices = plot_outlier_idx;
    ScenarioResults(s).exec_registry = ExecRegistry;
    ScenarioResults(s).exec_metrics = ExecMetrics;
    ScenarioResults(s).registry = Registry;
    ScenarioResults(s).algorithm_metrics = AlgoMetrics;
end

Results = struct();
Results.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Results.package_cfg = PackageCfg;
Results.registry = Registry;
Results.exec_registry = ExecRegistry;
Results.exec_map = ExecMap;
Results.scenarios = ScenarioResults;
Results.selection = select_final_filters(Results);

save(fullfile(PackageCfg.results_latest_dir, 'filter_screening_15d_results.mat'), 'Results');
Results.figure_files = plot_filter_screening_15d(Results);
Results.report_files = write_filter_screening_report_15d(Results);
save(fullfile(PackageCfg.results_latest_dir, 'filter_screening_15d_results.mat'), 'Results');
fprintf('15D filter screening finished. Results saved under %s.\n', PackageCfg.results_latest_dir);
end

function [ExecRegistry, ExecMap] = unique_execution_registry(Registry)
ExecRegistry = repmat(Registry(1), 0, 1);
ExecMap = zeros(1, numel(Registry));
for i = 1:numel(Registry)
    key = Registry(i).execution_key;
    found = 0;
    for j = 1:numel(ExecRegistry)
        if strcmp(ExecRegistry(j).execution_key, key)
            found = j;
            break;
        end
    end
    if found == 0
        ExecRegistry(end + 1) = Registry(i); %#ok<AGROW>
        found = numel(ExecRegistry);
    end
    ExecMap(i) = found;
end
end

function Acc = init_accumulators(num_exec, N)
template = struct();
template.valid_runs = 0;
template.failed_runs = 0;
template.sse_pos_curve = zeros(1, N);
template.sse_vel_curve = zeros(1, N);
template.sse_pos_full = 0;
template.sse_vel_full = 0;
template.count_full = 0;
template.sse_pos_outlier = 0;
template.sse_vel_outlier = 0;
template.count_outlier = 0;
template.max_pos_error_m = 0;
template.max_vel_error_mps = 0;
template.max_cov_trace = 0;
template.rf_predict_fallback_count = 0;
template.rf_predict_resampled_count = 0;
template.rf_predict_frame_count = 0;
template.rf_post_cov_relerr_max = 0;
template.failure_messages = cell(0, 1);
Acc = repmat(template, 1, num_exec);
end

function [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg, outlier_idx, DivergenceCfg)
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
    max_pos = sqrt(max(pos_norm_sq));
    max_vel = sqrt(max(vel_norm_sq));
    max_cov_trace = get_max_cov_trace(Estimates);

    if max_pos > DivergenceCfg.max_position_error_m
        Failure.reason = 'diverged_position';
        Failure.detail = sprintf('max position error %.3g m', max_pos);
        return;
    end
    if max_vel > DivergenceCfg.max_velocity_error_mps
        Failure.reason = 'diverged_velocity';
        Failure.detail = sprintf('max velocity error %.3g m/s', max_vel);
        return;
    end
    if max_cov_trace > DivergenceCfg.max_cov_trace
        Failure.reason = 'diverged_covariance';
        Failure.detail = sprintf('max covariance trace %.3g', max_cov_trace);
        return;
    end

    RunMetrics.pos_sq_curve = pos_norm_sq;
    RunMetrics.vel_sq_curve = vel_norm_sq;
    RunMetrics.sse_pos_full = sum(pos_norm_sq);
    RunMetrics.sse_vel_full = sum(vel_norm_sq);
    RunMetrics.count_full = numel(pos_norm_sq);
    RunMetrics.sse_pos_outlier = 0;
    RunMetrics.sse_vel_outlier = 0;
    RunMetrics.count_outlier = 0;
    if ~isempty(outlier_idx)
        outlier_idx = outlier_idx(outlier_idx >= 1 & outlier_idx <= numel(pos_norm_sq));
        RunMetrics.sse_pos_outlier = sum(pos_norm_sq(outlier_idx));
        RunMetrics.sse_vel_outlier = sum(vel_norm_sq(outlier_idx));
        RunMetrics.count_outlier = numel(outlier_idx);
    end
    RunMetrics.max_pos_error_m = max_pos;
    RunMetrics.max_vel_error_mps = max_vel;
    RunMetrics.max_cov_trace = max_cov_trace;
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
if ~isequal(size(Estimates.pos), size(Scene.truth.p)) || ~isequal(size(Estimates.vel), size(Scene.truth.v))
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

function Acc = add_run_metrics(Acc, RunMetrics)
Acc.valid_runs = Acc.valid_runs + 1;
Acc.sse_pos_curve = Acc.sse_pos_curve + RunMetrics.pos_sq_curve;
Acc.sse_vel_curve = Acc.sse_vel_curve + RunMetrics.vel_sq_curve;
Acc.sse_pos_full = Acc.sse_pos_full + RunMetrics.sse_pos_full;
Acc.sse_vel_full = Acc.sse_vel_full + RunMetrics.sse_vel_full;
Acc.count_full = Acc.count_full + RunMetrics.count_full;
Acc.sse_pos_outlier = Acc.sse_pos_outlier + RunMetrics.sse_pos_outlier;
Acc.sse_vel_outlier = Acc.sse_vel_outlier + RunMetrics.sse_vel_outlier;
Acc.count_outlier = Acc.count_outlier + RunMetrics.count_outlier;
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

function Metrics = finalize_metrics(Acc, Registry, num_runs)
template = struct();
template.id = '';
template.display_name = '';
template.family = '';
template.execution_key = '';
template.valid_runs = 0;
template.failed_runs = 0;
template.valid_run_fraction = 0;
template.status = '';
template.whole_pos_rmse = nan;
template.whole_vel_rmse = nan;
template.outlier_pos_rmse = nan;
template.outlier_vel_rmse = nan;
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
    Metrics(i).family = Registry(i).family;
    Metrics(i).execution_key = Registry(i).execution_key;
    Metrics(i).valid_runs = Acc(i).valid_runs;
    Metrics(i).failed_runs = Acc(i).failed_runs;
    Metrics(i).valid_run_fraction = Acc(i).valid_runs / max(num_runs, 1);
    if Acc(i).failed_runs == 0 && Acc(i).valid_runs == num_runs
        Metrics(i).status = 'ok';
    elseif Acc(i).valid_runs > 0
        Metrics(i).status = 'partial';
    else
        Metrics(i).status = 'failed';
    end
    if Acc(i).valid_runs > 0
        Metrics(i).rmse_pos_curve = sqrt(Acc(i).sse_pos_curve / Acc(i).valid_runs);
        Metrics(i).rmse_vel_curve = sqrt(Acc(i).sse_vel_curve / Acc(i).valid_runs);
    else
        Metrics(i).rmse_pos_curve = nan(size(Acc(i).sse_pos_curve));
        Metrics(i).rmse_vel_curve = nan(size(Acc(i).sse_vel_curve));
    end
    if Acc(i).count_full > 0
        Metrics(i).whole_pos_rmse = sqrt(Acc(i).sse_pos_full / Acc(i).count_full);
        Metrics(i).whole_vel_rmse = sqrt(Acc(i).sse_vel_full / Acc(i).count_full);
    end
    if Acc(i).count_outlier > 0
        Metrics(i).outlier_pos_rmse = sqrt(Acc(i).sse_pos_outlier / Acc(i).count_outlier);
        Metrics(i).outlier_vel_rmse = sqrt(Acc(i).sse_vel_outlier / Acc(i).count_outlier);
    end
    Metrics(i).max_pos_error_m = Acc(i).max_pos_error_m;
    Metrics(i).max_vel_error_mps = Acc(i).max_vel_error_mps;
    Metrics(i).max_cov_trace = Acc(i).max_cov_trace;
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

function [fallback_count, resampled_count, frame_count, post_cov_relerr_max] = collect_rf_diag_metrics(Diag)
fallback_count = 0;
resampled_count = 0;
frame_count = 0;
post_cov_relerr_max = NaN;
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
if ~isfinite(post_cov_relerr_max)
    post_cov_relerr_max = 0;
end
end

function outlier_idx = get_outlier_full_indices(Scene)
outlier_idx = [];
if ~isfield(Scene, 'measurement') || ~isfield(Scene.measurement, 'phase_masks_update') || ...
        ~isfield(Scene.measurement.phase_masks_update, 'outlier') || ...
        ~isfield(Scene, 'sar_frame_indices')
    return;
end
mask = logical(Scene.measurement.phase_masks_update.outlier(:));
update_idx = find(mask);
update_idx = update_idx(update_idx >= 1 & update_idx <= numel(Scene.sar_frame_indices));
outlier_idx = Scene.sar_frame_indices(update_idx);
outlier_idx = unique(outlier_idx(:)');
end

function Selection = select_final_filters(Results)
PackageCfg = Results.package_cfg;
ExecRegistry = Results.exec_registry;
num_exec = numel(ExecRegistry);
MetricMatrix = [];
MetricNames = {};

for s = 1:numel(Results.scenarios)
    S = Results.scenarios(s);
    col = nan(num_exec, 1);
    for e = 1:num_exec
        col(e) = S.exec_metrics(e).whole_pos_rmse;
    end
    MetricMatrix(:, end + 1) = col; %#ok<AGROW>
    MetricNames{end + 1} = [S.name, '_whole_pos']; %#ok<AGROW>

    col = nan(num_exec, 1);
    for e = 1:num_exec
        col(e) = S.exec_metrics(e).whole_vel_rmse;
    end
    MetricMatrix(:, end + 1) = col; %#ok<AGROW>
    MetricNames{end + 1} = [S.name, '_whole_vel']; %#ok<AGROW>

    col = nan(num_exec, 1);
    for e = 1:num_exec
        col(e) = S.exec_metrics(e).outlier_pos_rmse;
    end
    if any(isfinite(col))
        MetricMatrix(:, end + 1) = col; %#ok<AGROW>
        MetricNames{end + 1} = [S.name, '_outlier_pos']; %#ok<AGROW>
    end

    col = nan(num_exec, 1);
    for e = 1:num_exec
        col(e) = S.exec_metrics(e).outlier_vel_rmse;
    end
    if any(isfinite(col))
        MetricMatrix(:, end + 1) = col; %#ok<AGROW>
        MetricNames{end + 1} = [S.name, '_outlier_vel']; %#ok<AGROW>
    end
end

Eligible = true(num_exec, 1);
for e = 1:num_exec
    for s = 1:numel(Results.scenarios)
        M = Results.scenarios(s).exec_metrics(e);
        if ~strcmp(M.status, 'ok') || ...
                M.valid_run_fraction < PackageCfg.divergence.min_valid_run_fraction
            Eligible(e) = false;
        end
    end
end

Normalized = nan(size(MetricMatrix));
for c = 1:size(MetricMatrix, 2)
    finite_col = MetricMatrix(:, c);
    finite_col = finite_col(isfinite(finite_col) & finite_col > 0 & Eligible);
    if isempty(finite_col)
        continue;
    end
    best = min(finite_col);
    Normalized(:, c) = MetricMatrix(:, c) ./ best;
end

Score = nan(num_exec, 1);
for e = 1:num_exec
    if Eligible(e)
        row = Normalized(e, :);
        Score(e) = mean(row(isfinite(row)));
    else
        Score(e) = inf;
    end
end

[~, order] = sort(Score, 'ascend');
selected = [];
for i = 1:numel(PackageCfg.selection_include_baselines)
    id = PackageCfg.selection_include_baselines{i};
    idx = find(strcmp({ExecRegistry.id}, id), 1);
    if ~isempty(idx) && isfinite(Score(idx))
        selected(end + 1) = idx; %#ok<AGROW>
    end
end
for i = 1:numel(order)
    idx = order(i);
    if numel(selected) >= PackageCfg.selection_max_keep
        break;
    end
    if isfinite(Score(idx)) && ~ismember(idx, selected)
        selected(end + 1) = idx; %#ok<AGROW>
    end
end
selected = unique(selected, 'stable');

Selection = struct();
Selection.metric_names = MetricNames;
Selection.metric_matrix = MetricMatrix;
Selection.normalized_metric_matrix = Normalized;
Selection.score = Score;
Selection.rank_order = order;
Selection.selected_exec_indices = selected;
Selection.selected_ids = {ExecRegistry(selected).id};
Selection.selected_display_names = {ExecRegistry(selected).display_name};
Selection.selected_execution_keys = {ExecRegistry(selected).execution_key};
Selection.disqualified_exec_indices = find(~Eligible);
end

function ensure_dir(path_name)
if exist(path_name, 'dir') ~= 7
    mkdir(path_name);
end
end
