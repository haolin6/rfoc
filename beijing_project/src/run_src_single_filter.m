function [Estimates, Diag, Metrics, Scene, FilterDef] = run_src_single_filter(filter_id, run_idx, opts)
% RUN_SRC_SINGLE_FILTER Run one retained filter in the src/main.m scenario.
%
% Default:
%   run_src_single_filter()
% runs CKF-15D with the src matching-area scene.

if nargin < 1 || isempty(filter_id)
    filter_id = 'ckf_15d';
end
if nargin < 2 || isempty(run_idx)
    run_idx = 1;
end
if nargin < 3 || isempty(opts)
    opts = struct();
end

setup_src_filter_suite_paths();
Scene = build_src_scene_15d(run_idx, opts);
Registry = get_src_filter_registry_15d();
idx = find(strcmp({Registry.id}, filter_id), 1);
if isempty(idx)
    error('run_src_single_filter:UnknownFilter', ...
        'Unknown retained filter id: %s', filter_id);
end

FilterDef = Registry(idx);
LandmarkHistory = precompute_fixed_landmark_history(Scene);
FilterCfg = build_src_filter_cfg_15d(FilterDef, LandmarkHistory.full);

if strcmp(FilterDef.filter_mode, 'ieskf')
    [Estimates, Diag] = run_src_ieskf_filter(Scene, FilterCfg);
else
    [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
end

Metrics = compute_single_metrics(Scene, Estimates, FilterDef);
fprintf('%s finished: whole pos RMSE %.3f m, whole vel RMSE %.3f m/s.\n', ...
    FilterDef.display_name, Metrics.whole_pos_rmse, Metrics.whole_vel_rmse);
end

function Metrics = compute_single_metrics(Scene, Estimates, FilterDef)
pos_err = Estimates.pos - Scene.truth.p;
vel_err = Estimates.vel - Scene.truth.v;
pos_norm_sq = sum(pos_err.^2, 1);
vel_norm_sq = sum(vel_err.^2, 1);
Metrics = struct();
Metrics.id = FilterDef.id;
Metrics.display_name = FilterDef.display_name;
Metrics.filter_mode = FilterDef.filter_mode;
Metrics.whole_pos_rmse = sqrt(mean(pos_norm_sq));
Metrics.whole_vel_rmse = sqrt(mean(vel_norm_sq));
Metrics.final_pos_error = sqrt(pos_norm_sq(end));
Metrics.final_vel_error = sqrt(vel_norm_sq(end));
Metrics.max_pos_error = sqrt(max(pos_norm_sq));
Metrics.max_vel_error = sqrt(max(vel_norm_sq));
end
