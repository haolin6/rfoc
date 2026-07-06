function Results = run_src_retained_filter_smoke()
% RUN_SRC_RETAINED_FILTER_SMOKE Run retained filters once in the src scenario.

setup_src_filter_suite_paths();
Scene = build_src_scene_15d(1, struct('use_loaded_map', true, 'num_load', 50));
Registry = get_src_filter_registry_15d();
LandmarkHistory = precompute_fixed_landmark_history(Scene);

num_filters = numel(Registry);
Metrics = repmat(metric_template(), 1, num_filters);
fprintf('src retained filter smoke: %d filters, %d loaded matching areas.\n', ...
    num_filters, size(Scene.landmark_map.centers, 2));

for i = 1:num_filters
    FilterDef = Registry(i);
    FilterCfg = build_src_filter_cfg_15d(FilterDef, LandmarkHistory.full);
    fprintf('  [%02d/%02d] %s ... ', i, num_filters, FilterDef.display_name);
    try
        if strcmp(FilterDef.filter_mode, 'ieskf')
            [Estimates, Diag] = run_src_ieskf_filter(Scene, FilterCfg); %#ok<ASGLU>
        else
            [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg); %#ok<ASGLU>
        end
        M = compute_metrics(Scene, Estimates, FilterDef);
        M.status = 'ok';
        M.message = '';
        fprintf('ok, pos %.3f m, vel %.3f m/s\n', M.whole_pos_rmse, M.whole_vel_rmse);
    catch ME
        M = failed_metrics(FilterDef, ME);
        fprintf('failed: %s\n', ME.message);
    end
    Metrics(i) = M;
end

Results = struct();
Results.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Results.scene_summary = struct();
Results.scene_summary.sigma_deg = 30;
Results.scene_summary.grid_center = Scene.config.traj.target_pos;
Results.scene_summary.loaded_matching_areas = size(Scene.landmark_map.centers, 2);
if isfield(Scene.landmark_map, 'selection')
    Results.scene_summary.match_area_selection = Scene.landmark_map.selection;
end
Results.registry = Registry;
Results.metrics = Metrics;

script_dir = fileparts(mfilename('fullpath'));
mat_file = fullfile(script_dir, 'src_retained_filter_smoke_results.mat');
md_file = fullfile(script_dir, 'src_retained_filter_smoke_summary.md');
save(mat_file, 'Results');
write_summary(md_file, Results);
fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', md_file);
end

function M = metric_template()
M = struct();
M.id = '';
M.display_name = '';
M.filter_mode = '';
M.execution_key = '';
M.status = '';
M.whole_pos_rmse = nan;
M.whole_vel_rmse = nan;
M.final_pos_error = nan;
M.final_vel_error = nan;
M.max_pos_error = nan;
M.max_vel_error = nan;
M.message = '';
end

function M = compute_metrics(Scene, Estimates, FilterDef)
pos_err = Estimates.pos - Scene.truth.p;
vel_err = Estimates.vel - Scene.truth.v;
pos_norm_sq = sum(pos_err.^2, 1);
vel_norm_sq = sum(vel_err.^2, 1);
M = metric_template();
M.id = FilterDef.id;
M.display_name = FilterDef.display_name;
M.filter_mode = FilterDef.filter_mode;
M.execution_key = FilterDef.execution_key;
M.status = '';
M.whole_pos_rmse = sqrt(mean(pos_norm_sq));
M.whole_vel_rmse = sqrt(mean(vel_norm_sq));
M.final_pos_error = sqrt(pos_norm_sq(end));
M.final_vel_error = sqrt(vel_norm_sq(end));
M.max_pos_error = sqrt(max(pos_norm_sq));
M.max_vel_error = sqrt(max(vel_norm_sq));
M.message = '';
end

function M = failed_metrics(FilterDef, ME)
M = metric_template();
M.id = FilterDef.id;
M.display_name = FilterDef.display_name;
M.filter_mode = FilterDef.filter_mode;
M.execution_key = FilterDef.execution_key;
M.status = 'failed';
M.whole_pos_rmse = nan;
M.whole_vel_rmse = nan;
M.final_pos_error = nan;
M.final_vel_error = nan;
M.max_pos_error = nan;
M.max_vel_error = nan;
M.message = ME.message;
end

function write_summary(md_file, Results)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '# src Retained 15D Filter Smoke\n\n');
fprintf(fid, '- Created: %s\n', Results.created_at);
fprintf(fid, '- Scenario source: `src/main.m` geometry\n');
fprintf(fid, '- Heading sigma: +30 deg\n');
fprintf(fid, '- Grid center: target position\n');
fprintf(fid, '- Offline matching-area propagation dt: 0.6 s\n');
fprintf(fid, '- Loaded matching areas: %d\n\n', Results.scene_summary.loaded_matching_areas);
fprintf(fid, '| Filter | mode | status | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos error/m | final vel error/(m/s) |\n');
fprintf(fid, '|---|---|---|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | `%s` | %s | %.6g | %.6g | %.6g | %.6g |\n', ...
        M.display_name, M.filter_mode, M.status, M.whole_pos_rmse, ...
        M.whole_vel_rmse, M.final_pos_error, M.final_vel_error);
end
end
