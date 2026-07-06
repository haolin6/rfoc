function Results = plot_src_retained_filter_rmse(mc_runs, opts)
% PLOT_SRC_RETAINED_FILTER_RMSE Plot retained filters' position/velocity RMSE.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end
if nargin < 2 || isempty(opts)
    opts = struct();
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
omit_filter_ids = get_opt(opts, 'omit_filter_ids', {'rocrckf_scalarr_15d'});
output_suffix = char(string(get_opt(opts, 'output_suffix', 'noscalarr')));
if isfield(opts, 'reuse_results_file') && ~isempty(opts.reuse_results_file)
    loaded = load(opts.reuse_results_file, 'Results');
    Results = apply_filter_omit(loaded.Results, omit_filter_ids);
    mat_file = fullfile(script_dir, ['src_retained_filter_rmse_results_', output_suffix, '.mat']);
    png_file = fullfile(script_dir, ['src_retained_filter_rmse_all_', output_suffix, '.png']);
    md_file = fullfile(script_dir, ['src_retained_filter_rmse_summary_', output_suffix, '.md']);
    save(mat_file, 'Results');
    plot_rmse_figure(Results, png_file);
    write_summary(md_file, Results, png_file);
    fprintf('Saved: %s\n', mat_file);
    fprintf('Saved: %s\n', png_file);
    fprintf('Saved: %s\n', md_file);
    return;
end

if isfield(opts, 'registry') && ~isempty(opts.registry)
    Registry = opts.registry;
else
    Registry = get_src_filter_registry_15d();
end
filter_ids = get_opt(opts, 'filter_ids', {});
if ~isempty(filter_ids)
    Registry = apply_registry_include(Registry, filter_ids);
end
num_filters = numel(Registry);

scene_opts = opts;
scene_opts.use_loaded_map = true;
scene_opts.num_load = get_opt(opts, 'num_load', 50);
reference_scene = build_src_scene_15d(1, scene_opts);
loaded_landmarks = reference_scene.landmark_map.centers;
selection_meta = reference_scene.landmark_map.selection;
scene_opts.loaded_landmarks = loaded_landmarks;
scene_opts.loaded_landmark_selection = selection_meta;

N = reference_scene.N;
time_vector = reference_scene.time_vector;
phase_masks_full = reference_scene.measurement.phase_masks_full;
Acc = repmat(acc_template(N), 1, num_filters);

fprintf('src retained filter RMSE plot: %d filters, %d MC runs, %d loaded matching areas.\n', ...
    num_filters, mc_runs, size(loaded_landmarks, 2));

for run_idx = 1:mc_runs
    Scene = build_src_scene_15d(run_idx, scene_opts);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    fprintf('MC run %d/%d\n', run_idx, mc_runs);
    for i = 1:num_filters
        FilterDef = Registry(i);
        FilterCfg = build_src_filter_cfg_15d(FilterDef, LandmarkHistory.full);
        try
            if strcmp(FilterDef.filter_mode, 'ieskf')
                [Estimates, Diag] = run_src_ieskf_filter(Scene, FilterCfg); %#ok<ASGLU>
            elseif strcmp(FilterDef.filter_mode, 'huberpos_rfocvel_fusion')
                [Estimates, Diag] = run_src_component_fusion_filter(Scene, LandmarkHistory.full); %#ok<ASGLU>
            elseif any(strcmp(FilterDef.filter_mode, ...
                    {'fullci_ckf_rfoc', ...
                    'ci_huber_rfoc_fusion', 'block_ci_huber_rfoc_fusion', ...
                    'posci_ckf_huber', 'posci_ckf_rfoc', ...
                    'posci_huber_rfoc_ckfvel', 'posci_huber_rfoc_rfocvel', ...
                    'federated_huber_rfoc_fusion'}))
                [Estimates, Diag] = run_src_covariance_fusion_filter( ...
                    Scene, LandmarkHistory.full, FilterDef.filter_mode); %#ok<ASGLU>
            else
                [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg); %#ok<ASGLU>
            end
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
            fprintf('  %s failed on run %d: %s\n', FilterDef.display_name, run_idx, ME.message);
        end
    end
end

Metrics = finalize_metrics(Registry, Acc, mc_runs, phase_masks_full);
Results = struct();
Results.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Results.mc_runs = mc_runs;
Results.time_vector = time_vector;
Results.registry = Registry;
Results.metrics = Metrics;
Results.selected_filter_ids = filter_ids;
Results.measurement_summary = summarize_measurement(reference_scene.measurement);
Results.phase_masks_full = phase_masks_full;
Results.scene_summary = struct();
Results.scene_summary.sigma_deg = 30;
Results.scene_summary.grid_center = reference_scene.config.traj.target_pos;
Results.scene_summary.loaded_matching_areas = size(loaded_landmarks, 2);
Results.scene_summary.match_area_selection = selection_meta;
Results = apply_filter_omit(Results, omit_filter_ids);

mat_file = fullfile(script_dir, ['src_retained_filter_rmse_results_', output_suffix, '.mat']);
png_file = fullfile(script_dir, ['src_retained_filter_rmse_all_', output_suffix, '.png']);
md_file = fullfile(script_dir, ['src_retained_filter_rmse_summary_', output_suffix, '.md']);
save(mat_file, 'Results');
plot_rmse_figure(Results, png_file);
write_summary(md_file, Results, png_file);
fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', png_file);
fprintf('Saved: %s\n', md_file);
end

function Registry = apply_registry_include(Registry, filter_ids)
ids = {Registry.id};
keep = false(1, numel(ids));
for i = 1:numel(filter_ids)
    idx = strcmp(ids, filter_ids{i});
    if ~any(idx)
        error('plot_src_retained_filter_rmse:MissingFilter', ...
            'Requested filter id not found: %s', filter_ids{i});
    end
    keep = keep | idx;
end
Registry = Registry(keep);
end

function Results = apply_filter_omit(Results, omit_filter_ids)
if isempty(omit_filter_ids)
    return;
end
ids = {Results.metrics.id};
keep = true(1, numel(ids));
for i = 1:numel(omit_filter_ids)
    keep = keep & ~strcmp(ids, omit_filter_ids{i});
end
Results.metrics = Results.metrics(keep);
if isfield(Results, 'registry') && numel(Results.registry) == numel(ids)
    Results.registry = Results.registry(keep);
end
Results.omitted_filter_ids = omit_filter_ids;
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

function Metrics = finalize_metrics(Registry, Acc, mc_runs, phase_masks_full)
Metrics = repmat(metric_template(), 1, numel(Registry));
for i = 1:numel(Registry)
    Metrics(i).id = Registry(i).id;
    Metrics(i).display_name = Registry(i).display_name;
    Metrics(i).filter_mode = Registry(i).filter_mode;
    Metrics(i).execution_key = Registry(i).execution_key;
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
    Metrics(i).whole_pos_rmse = sqrt(sum(Acc(i).sse_pos_curve) / ...
        (Acc(i).valid_runs * numel(Acc(i).sse_pos_curve)));
    Metrics(i).whole_vel_rmse = sqrt(sum(Acc(i).sse_vel_curve) / ...
        (Acc(i).valid_runs * numel(Acc(i).sse_vel_curve)));
    Metrics(i).final_pos_rmse = Metrics(i).rmse_pos_curve(end);
    Metrics(i).final_vel_rmse = Metrics(i).rmse_vel_curve(end);
    Metrics(i).clean_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, ...
        Acc(i).valid_runs, phase_masks_full.clean);
    Metrics(i).clean_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, ...
        Acc(i).valid_runs, phase_masks_full.clean);
    Metrics(i).outlier_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, ...
        Acc(i).valid_runs, phase_masks_full.outlier);
    Metrics(i).outlier_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, ...
        Acc(i).valid_runs, phase_masks_full.outlier);
    Metrics(i).recovery_pos_rmse = phase_rmse(Acc(i).sse_pos_curve, ...
        Acc(i).valid_runs, phase_masks_full.recovery);
    Metrics(i).recovery_vel_rmse = phase_rmse(Acc(i).sse_vel_curve, ...
        Acc(i).valid_runs, phase_masks_full.recovery);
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

function summary = summarize_measurement(measurement)
summary = struct();
summary.measurement_scenario = measurement.measurement_scenario;
summary.outlier_model = measurement.outlier_model;
summary.outlier_sigma_scale = measurement.outlier_sigma_scale;
summary.outlier_mean_shift = measurement.outlier_mean_shift;
summary.outlier_frame_ranges = measurement.outlier_frame_ranges;
summary.num_outlier_updates = nnz(measurement.phase_masks_update.outlier);
summary.num_recovery_updates = nnz(measurement.phase_masks_update.recovery);
summary.num_clean_updates = nnz(measurement.phase_masks_update.clean);
end

function M = metric_template()
M = struct();
M.id = '';
M.display_name = '';
M.filter_mode = '';
M.execution_key = '';
M.status = '';
M.valid_runs = 0;
M.failed_runs = 0;
M.rmse_pos_curve = [];
M.rmse_vel_curve = [];
M.whole_pos_rmse = nan;
M.whole_vel_rmse = nan;
M.final_pos_rmse = nan;
M.final_vel_rmse = nan;
M.clean_pos_rmse = nan;
M.clean_vel_rmse = nan;
M.outlier_pos_rmse = nan;
M.outlier_vel_rmse = nan;
M.recovery_pos_rmse = nan;
M.recovery_vel_rmse = nan;
M.max_pos_error = nan;
M.max_vel_error = nan;
M.failure_messages = cell(0, 1);
end

function plot_rmse_figure(Results, png_file)
time_vector = Results.time_vector;
Metrics = Results.metrics;
num_filters = numel(Metrics);
[colors, styles, markers] = line_specs(num_filters);

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1650, 1050]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('src retained filters RMSE comparison (%d MC runs, red bands = outlier windows)', Results.mc_runs), ...
    'FontWeight', 'bold');

outlier_mask = get_outlier_mask(Results);

plot_panel(nexttile(tl, 1), time_vector, Metrics, 'pos', colors, styles, markers, false, outlier_mask);
title('Position RMSE, full time');
ylabel('RMSE / m');
plot_panel(nexttile(tl, 2), time_vector, Metrics, 'vel', colors, styles, markers, false, outlier_mask);
title('Velocity RMSE, full time');
ylabel('RMSE / (m/s)');
plot_panel(nexttile(tl, 3), time_vector, Metrics, 'pos', colors, styles, markers, true, outlier_mask);
title('Position RMSE, zoom after 6 s');
xlabel('Time / s');
ylabel('RMSE / m');
plot_panel(nexttile(tl, 4), time_vector, Metrics, 'vel', colors, styles, markers, true, outlier_mask);
title('Velocity RMSE, zoom after 6 s');
xlabel('Time / s');
ylabel('RMSE / (m/s)');

legend_labels = short_labels(Metrics);
lgd = legend(tl.Children(end), legend_labels, 'NumColumns', 4, ...
    'Interpreter', 'none', 'Location', 'southoutside');
lgd.Layout.Tile = 'south';

exportgraphics(fig, png_file, 'Resolution', 220);
close(fig);
end

function plot_panel(ax, time_vector, Metrics, kind, colors, styles, markers, zoom_after_6s, outlier_mask)
hold(ax, 'on');
grid(ax, 'on');
box(ax, 'on');
num_filters = numel(Metrics);
marker_idx = unique(round(linspace(1, numel(time_vector), 14)));
all_y = [];
for i = 1:num_filters
    if strcmp(kind, 'pos')
        y = Metrics(i).rmse_pos_curve;
    else
        y = Metrics(i).rmse_vel_curve;
    end
    if isempty(y) || all(~isfinite(y))
        continue;
    end
    plot(ax, time_vector, y, 'Color', colors(i, :), 'LineStyle', styles{i}, ...
        'LineWidth', 1.8, 'Marker', markers{i}, 'MarkerIndices', marker_idx, ...
        'MarkerSize', 4.5);
    all_y = [all_y, y(:)']; %#ok<AGROW>
end
xlim(ax, [time_vector(1), time_vector(end)]);
if zoom_after_6s
    xlim(ax, [6, time_vector(end)]);
    idx = time_vector >= 6;
    zoom_y = [];
    for i = 1:num_filters
        if strcmp(kind, 'pos')
            y = Metrics(i).rmse_pos_curve;
        else
            y = Metrics(i).rmse_vel_curve;
        end
        if ~isempty(y)
            zoom_y = [zoom_y, y(idx)]; %#ok<AGROW>
        end
    end
    finite_y = zoom_y(isfinite(zoom_y));
else
    finite_y = all_y(isfinite(all_y));
end
if ~isempty(finite_y)
    ylim(ax, [0, max(finite_y) * 1.05]);
end
add_outlier_window_shading(ax, time_vector, outlier_mask);
set(ax, 'FontName', 'Helvetica', 'FontSize', 11);
end

function outlier_mask = get_outlier_mask(Results)
outlier_mask = [];
if isfield(Results, 'phase_masks_full') && ...
        isfield(Results.phase_masks_full, 'outlier') && ...
        any(Results.phase_masks_full.outlier)
    outlier_mask = Results.phase_masks_full.outlier;
    return;
end
if ~isfield(Results, 'measurement_summary') || ...
        ~isfield(Results.measurement_summary, 'outlier_frame_ranges')
    return;
end
ranges = Results.measurement_summary.outlier_frame_ranges;
if isempty(ranges)
    return;
end
update_count = infer_num_sar_updates(Results.measurement_summary, ranges);
if update_count <= 0 || isempty(Results.time_vector)
    return;
end
time_count = numel(Results.time_vector);
update_ratio = max(1, round((time_count - 1) / update_count));
sar_idx = 1 + update_ratio:update_ratio:time_count;
if numel(sar_idx) > update_count
    sar_idx = sar_idx(1:update_count);
end
outlier_update_mask = false(1, numel(sar_idx));
for idx = 1:size(ranges, 1)
    i0 = max(1, round(ranges(idx, 1)));
    i1 = min(numel(sar_idx), round(ranges(idx, 2)));
    if i1 >= i0
        outlier_update_mask(i0:i1) = true;
    end
end
outlier_mask = false(1, time_count);
outlier_mask(sar_idx(outlier_update_mask)) = true;
end

function update_count = infer_num_sar_updates(summary, ranges)
update_count = 0;
if isfield(summary, 'num_clean_updates') && isfield(summary, 'num_outlier_updates') && ...
        isfield(summary, 'num_recovery_updates')
    update_count = summary.num_clean_updates + summary.num_outlier_updates + ...
        summary.num_recovery_updates;
end
if update_count <= 0
    update_count = max(ranges(:));
end
end

function add_outlier_window_shading(ax, time_vector, outlier_mask)
if isempty(outlier_mask) || ~any(outlier_mask)
    return;
end
outlier_mask = logical(outlier_mask(:)');
time_vector = time_vector(:)';
if numel(outlier_mask) ~= numel(time_vector)
    return;
end

idx = find(outlier_mask);
if isempty(idx)
    return;
end
sample_dt = median(diff(time_vector));
outlier_times = time_vector(idx);
if numel(outlier_times) > 1
    update_dt = median(diff(outlier_times));
else
    update_dt = sample_dt;
end
gap_threshold = 1.5 * update_dt;
pad = 0.5 * update_dt;
breaks = [0, find(diff(time_vector(idx)) > gap_threshold), numel(idx)];
yl = ylim(ax);
xl = xlim(ax);
shade_color = [0.95, 0.16, 0.10];
label_color = [0.55, 0.05, 0.02];
for s = 1:numel(breaks) - 1
    seg_idx = idx(breaks(s) + 1:breaks(s + 1));
    x0 = max(xl(1), time_vector(seg_idx(1)) - pad);
    x1 = min(xl(2), time_vector(seg_idx(end)) + pad);
    if x1 <= xl(1) || x0 >= xl(2)
        continue;
    end
    p = patch(ax, [x0, x1, x1, x0], [yl(1), yl(1), yl(2), yl(2)], ...
        shade_color, 'FaceAlpha', 0.18, 'EdgeColor', 'none', ...
        'HandleVisibility', 'off');
    text(ax, min(max(x0 + 0.04 * (x1 - x0), xl(1)), xl(2)), ...
        yl(1) + 0.92 * (yl(2) - yl(1)), 'Outlier window', ...
        'Color', label_color, 'FontWeight', 'bold', 'FontSize', 8.5, ...
        'BackgroundColor', [1.0, 0.94, 0.92], 'Margin', 2, ...
        'Clipping', 'on', 'HandleVisibility', 'off');
    try
        uistack(p, 'bottom');
    catch
    end
end
ylim(ax, yl);
xlim(ax, xl);
end

function [colors, styles, markers] = line_specs(n)
colors = [ ...
    0.000, 0.447, 0.741; ...
    0.850, 0.325, 0.098; ...
    0.929, 0.694, 0.125; ...
    0.494, 0.184, 0.556; ...
    0.466, 0.674, 0.188; ...
    0.301, 0.745, 0.933; ...
    0.635, 0.078, 0.184; ...
    0.000, 0.000, 0.000; ...
    0.200, 0.600, 0.500; ...
    0.950, 0.450, 0.700; ...
    0.350, 0.350, 0.850; ...
    0.700, 0.500, 0.200];
styles = {'-', '--', ':', '-.', '-', '--', ':', '-.', '-', '--', ':', '-.'};
markers = {'o', 's', '^', 'd', 'v', '>', '<', 'p', 'h', 'x', '+', '*'};
if n > size(colors, 1)
    colors = lines(n);
    styles = repmat(styles, 1, ceil(n / numel(styles)));
    markers = repmat(markers, 1, ceil(n / numel(markers)));
end
styles = styles(1:n);
markers = markers(1:n);
colors = colors(1:n, :);
end

function labels = short_labels(Metrics)
labels = cell(1, numel(Metrics));
for i = 1:numel(Metrics)
    labels{i} = Metrics(i).display_name;
    labels{i} = strrep(labels{i}, 'root alg_', 'root ');
    labels{i} = strrep(labels{i}, ' -> ', '->');
    labels{i} = strrep(labels{i}, '-15D', '');
end
end

function write_summary(md_file, Results, png_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '# src 保留滤波器 RMSE 对比\n\n');
fprintf(fid, '- 创建时间：%s\n', Results.created_at);
fprintf(fid, '- MC 次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。\n');
fprintf(fid, '- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。\n');
if isfield(Results, 'measurement_summary')
    ms = Results.measurement_summary;
    fprintf(fid, '- 量测场景：`%s`，粗差模型：`%s`，sigma倍率：%.6g，均值偏移：`[%.6g; %.6g]`。\n', ...
        ms.measurement_scenario, ms.outlier_model, ms.outlier_sigma_scale, ...
        ms.outlier_mean_shift(1), ms.outlier_mean_shift(2));
    fprintf(fid, '- SAR更新帧分段数量：clean=%d, outlier=%d, recovery=%d。\n', ...
        ms.num_clean_updates, ms.num_outlier_updates, ms.num_recovery_updates);
end
fprintf(fid, '- 图像：`%s`\n\n', get_filename(png_file));
if any(get_outlier_mask(Results))
    fprintf(fid, '- 图中红色阴影带标记粗差窗口。\n\n');
end
fprintf(fid, '![src retained filter RMSE](%s)\n\n', get_filename(png_file));
fprintf(fid, '| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |\n');
fprintf(fid, '|---|---|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %s | %d | %.6g | %.6g | %.6g | %.6g |\n', ...
        M.display_name, M.status, M.valid_runs, M.whole_pos_rmse, ...
        M.whole_vel_rmse, M.final_pos_rmse, M.final_vel_rmse);
end
fprintf(fid, '\n## SAR更新帧分段 RMSE\n\n');
fprintf(fid, '| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        M.display_name, get_metric_field(M, 'clean_pos_rmse'), ...
        get_metric_field(M, 'clean_vel_rmse'), ...
        get_metric_field(M, 'outlier_pos_rmse'), ...
        get_metric_field(M, 'outlier_vel_rmse'), ...
        get_metric_field(M, 'recovery_pos_rmse'), ...
        get_metric_field(M, 'recovery_vel_rmse'));
end
end

function value = get_metric_field(M, field_name)
if isfield(M, field_name) && ~isempty(M.(field_name))
    value = M.(field_name);
else
    value = nan;
end
end

function name = get_filename(path_name)
[~, base, ext] = fileparts(path_name);
name = [base, ext];
end

function value = get_opt(opts, name, default_value)
value = default_value;
if isstruct(opts) && isfield(opts, name) && ~isempty(opts.(name))
    value = opts.(name);
end
end
