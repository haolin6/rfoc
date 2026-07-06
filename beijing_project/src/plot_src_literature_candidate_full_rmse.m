function Output = plot_src_literature_candidate_full_rmse(results_file)
% PLOT_SRC_LITERATURE_CANDIDATE_FULL_RMSE Plot full-time RMSE curves.

if nargin < 1 || isempty(results_file)
    results_file = fullfile(fileparts(mfilename('fullpath')), ...
        'src_literature_candidate_suite_results.mat');
end

script_dir = fileparts(mfilename('fullpath'));
loaded = load(results_file, 'ResultsSet');
ResultsSet = loaded.ResultsSet;

Output = struct();
Output.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Output.results_file = results_file;
Output.position_grid = fullfile(script_dir, ...
    'src_literature_candidate_full_rmse_position_grid.png');
Output.velocity_grid = fullfile(script_dir, ...
    'src_literature_candidate_full_rmse_velocity_grid.png');
Output.scenario_figures = cell(1, numel(ResultsSet));
Output.report_file = fullfile(script_dir, ...
    'src_literature_candidate_full_rmse_report.md');

plot_grid(ResultsSet, 'pos', Output.position_grid);
plot_grid(ResultsSet, 'vel', Output.velocity_grid);

for s = 1:numel(ResultsSet)
    scenario_id = ResultsSet(s).id;
    fig_file = fullfile(script_dir, sprintf( ...
        'src_literature_candidate_full_rmse_%s.png', sanitize_name(scenario_id)));
    plot_scenario_pair(ResultsSet(s), fig_file);
    Output.scenario_figures{s} = fig_file;
end

write_report(Output.report_file, Output, ResultsSet);
fprintf('Saved: %s\n', Output.position_grid);
fprintf('Saved: %s\n', Output.velocity_grid);
fprintf('Saved: %s\n', Output.report_file);
end

function plot_grid(ResultsSet, kind, out_file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [80 80 1800 1250]);
tl = tiledlayout(fig, 4, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
if strcmp(kind, 'pos')
    title(tl, 'SRC literature candidates - full-time position RMSE', ...
        'FontWeight', 'bold');
else
    title(tl, 'SRC literature candidates - full-time velocity RMSE', ...
        'FontWeight', 'bold');
end

legend_handles = gobjects(0);
legend_labels = {};
first_ax = [];
for s = 1:numel(ResultsSet)
    ax = nexttile(tl);
    if isempty(first_ax)
        first_ax = ax;
    end
    [handles, labels] = plot_one_axis(ax, ResultsSet(s), kind);
    title(ax, scenario_title(ResultsSet(s)), 'Interpreter', 'none');
    if isempty(legend_handles)
        legend_handles = handles;
        legend_labels = labels;
    end
end

try
    lg = legend(tl, legend_handles, legend_labels, 'Location', ...
        'southoutside', 'NumColumns', 5, 'Interpreter', 'none');
catch
    lg = legend(first_ax, legend_handles, legend_labels, 'Location', ...
        'southoutside', 'NumColumns', 5, 'Interpreter', 'none');
end
lg.FontSize = 8;

exportgraphics(fig, out_file, 'Resolution', 220);
close(fig);
end

function plot_scenario_pair(ResultEntry, out_file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [120 120 1500 900]);
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('SRC full-time RMSE - %s', scenario_title(ResultEntry)), ...
    'FontWeight', 'bold', 'Interpreter', 'none');

ax1 = nexttile(tl);
[handles, labels] = plot_one_axis(ax1, ResultEntry, 'pos');
title(ax1, 'Position RMSE');

ax2 = nexttile(tl);
plot_one_axis(ax2, ResultEntry, 'vel');
title(ax2, 'Velocity RMSE');

try
    lg = legend(tl, handles, labels, 'Location', 'southoutside', ...
        'NumColumns', 5, 'Interpreter', 'none');
catch
    lg = legend(ax1, handles, labels, 'Location', 'southoutside', ...
        'NumColumns', 5, 'Interpreter', 'none');
end
lg.FontSize = 8;

exportgraphics(fig, out_file, 'Resolution', 220);
close(fig);
end

function [handles, labels] = plot_one_axis(ax, ResultEntry, kind)
R = ResultEntry.results;
t = R.time_vector(:)';
Metrics = R.metrics;
marker_idx = unique(round(linspace(1, numel(t), 13)));

hold(ax, 'on');
ylim(ax, fixed_ylim(kind));
shade_outlier_windows(ax, t, get_outlier_mask(R));
handles = gobjects(1, numel(Metrics));
labels = cell(1, numel(Metrics));
for i = 1:numel(Metrics)
    if strcmp(kind, 'pos')
        y = Metrics(i).rmse_pos_curve;
    else
        y = Metrics(i).rmse_vel_curve;
    end
    visual = method_visual(Metrics(i));
    handles(i) = plot(ax, t, y, 'Color', visual.color, ...
        'LineStyle', visual.line_style, 'LineWidth', visual.line_width, ...
        'Marker', visual.marker, 'MarkerIndices', marker_idx, ...
        'MarkerSize', visual.marker_size, 'MarkerFaceColor', 'w', ...
        'MarkerEdgeColor', visual.color);
    labels{i} = short_label(Metrics(i).display_name);
end
hold(ax, 'off');

grid(ax, 'on');
box(ax, 'on');
xlim(ax, [t(1), t(end)]);
xlabel(ax, 'Time (s)');
if strcmp(kind, 'pos')
    ylabel(ax, 'Position RMSE (m)');
else
    ylabel(ax, 'Velocity RMSE (m/s)');
end
set(ax, 'FontName', 'Helvetica', 'FontSize', 9);
end

function yl = fixed_ylim(kind)
if strcmp(kind, 'pos')
    yl = [0, 300];
else
    yl = [0, 45];
end
end

function visual = method_visual(Metric)
visual = struct();
visual.color = [0.25 0.25 0.25];
visual.line_style = '-';
visual.line_width = 1.45;
visual.marker = 'none';
visual.marker_size = 4.0;

switch lower(Metric.id)
    case 'ckf_15d'
        visual.color = [0.00 0.00 0.00];
        visual.line_style = '-';
        visual.line_width = 2.25;
        visual.marker = 'o';
    case 'huber_ckf_15d'
        visual.color = [0.90 0.42 0.00];
        visual.line_style = '--';
        visual.marker = 's';
    case 'studentt_ckf_15d'
        visual.color = [0.00 0.45 0.74];
        visual.line_style = '-.';
        visual.marker = '^';
    case 'md_scale_ckf_15d'
        visual.color = [0.32 0.62 0.13];
        visual.line_style = ':';
        visual.line_width = 1.70;
        visual.marker = 'v';
    case 'beta_bernoulli_ckf_15d'
        visual.color = [0.55 0.12 0.70];
        visual.line_style = '-';
        visual.line_width = 2.05;
        visual.marker = 'd';
    case 'mcc_ckf_15d'
        visual.color = [0.00 0.62 0.58];
        visual.line_style = '--';
        visual.line_width = 1.70;
        visual.marker = '>';
    case 'mcc_rfoc_ckf_15d'
        visual.color = [0.60 0.24 0.05];
        visual.line_style = ':';
        visual.line_width = 1.80;
        visual.marker = '<';
    case 'vrf_switch_ckf_15d'
        visual.color = [0.86 0.00 0.00];
        visual.line_style = '-';
        visual.line_width = 2.35;
        visual.marker = 'p';
        visual.marker_size = 4.5;
    case 'rocrckf_credgate_15d'
        visual.color = [0.08 0.18 0.82];
        visual.line_style = '--';
        visual.line_width = 2.30;
        visual.marker = 'h';
        visual.marker_size = 4.5;
end
end

function outlier_mask = get_outlier_mask(R)
outlier_mask = false(size(R.time_vector));
if isfield(R, 'phase_masks_full') && isfield(R.phase_masks_full, 'outlier')
    outlier_mask = logical(R.phase_masks_full.outlier);
end
end

function shade_outlier_windows(ax, t, mask)
if isempty(mask) || ~any(mask)
    return;
end
mask = logical(mask(:)');
if numel(mask) ~= numel(t)
    return;
end
runs = contiguous_runs(find(mask), t);
yl = ylim(ax);
for i = 1:size(runs, 1)
    x1 = runs(i, 1);
    x2 = runs(i, 2);
    patch(ax, [x1 x2 x2 x1], [yl(1) yl(1) yl(2) yl(2)], ...
        [1.0 0.45 0.45], 'FaceAlpha', 0.28, 'EdgeColor', 'none', ...
        'HandleVisibility', 'off');
    xline(ax, x1, '--', 'Color', [0.85 0.00 0.00], ...
        'LineWidth', 0.90, 'Alpha', 0.55, 'HandleVisibility', 'off');
    xline(ax, x2, '--', 'Color', [0.85 0.00 0.00], ...
        'LineWidth', 0.90, 'Alpha', 0.55, 'HandleVisibility', 'off');
end
ylim(ax, yl);
end

function runs = contiguous_runs(idx, t)
idx = idx(:)';
if isempty(idx)
    runs = zeros(0, 2);
    return;
end
outlier_t = t(idx);
if numel(outlier_t) >= 2
    gaps = diff(outlier_t);
    positive_gaps = gaps(gaps > 0);
    update_dt = median(positive_gaps);
    if ~isfinite(update_dt) || update_dt <= 0
        update_dt = median(diff(t));
    end
else
    update_dt = median(diff(t));
end
if ~isfinite(update_dt) || update_dt <= 0
    update_dt = 0;
end

gap_threshold = max(3 * median(diff(t)), 1.5 * update_dt);
gap_pos = find(diff(outlier_t) > gap_threshold);
start_pos = [1, gap_pos + 1];
end_pos = [gap_pos, numel(idx)];
runs = zeros(numel(start_pos), 2);
pad = 0.5 * update_dt;
for i = 1:numel(start_pos)
    runs(i, 1) = max(t(1), t(idx(start_pos(i))) - pad);
    runs(i, 2) = min(t(end), t(idx(end_pos(i))) + pad);
end
end

function label = short_label(display_name)
label = char(string(display_name));
label = strrep(label, '-15D', '');
label = strrep(label, 'BetaBernoulli', 'BetaBern');
label = strrep(label, 'ROCRCKF-credGate', 'ROCRCKF');
label = strrep(label, 'VRF-Switch', 'VRF');
label = strrep(label, 'MDScale', 'MD');
end

function s = scenario_title(ResultEntry)
id = ResultEntry.id;
switch id
    case 'clean'
        s = 'clean';
    case 'variance_sigma3'
        s = 'variance x3';
    case 'mean_shift_range_r30'
        s = 'range +30';
    case 'mean_shift_doppler_d200'
        s = 'doppler +200';
    case 'mean_shift_r30_d200'
        s = 'range +30, doppler +200';
    case 'mean_shift_range_r50'
        s = 'range +50';
    case 'mean_shift_doppler_d333'
        s = 'doppler +333';
    case 'mean_shift_r50_d333'
        s = 'range +50, doppler +333';
    otherwise
        s = id;
end
end

function write_report(report_file, Output, ResultsSet)
fid = fopen(report_file, 'w');
if fid < 0
    error('Cannot write %s', report_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC 文献候选方法全程 RMSE 曲线\n\n');
fprintf(fid, '- Created: %s\n', Output.created_at);
fprintf(fid, '- Source MAT: `%s`\n', Output.results_file);
fprintf(fid, '- 曲线含义：每个时刻对 20 次 Monte Carlo 的位置/速度误差范数求 RMSE。\n');
fprintf(fid, '- 红色底纹和红色虚线边界：量测异常窗口。\n');
fprintf(fid, '- 可辨识度：CKF、VRF、ROCRCKF 使用加粗主线；其余方法用高对比颜色、线型和稀疏 marker 区分。\n\n');
fprintf(fid, '- 显示范围：位置 RMSE 固定为 `0-300 m`，速度 RMSE 固定为 `0-45 m/s`；位置图会裁掉少量起始高瞬态，以突出异常窗口内差异。\n\n');
fprintf(fid, '## 总览图\n\n');
fprintf(fid, '![position grid](%s)\n\n', file_name(Output.position_grid));
fprintf(fid, '![velocity grid](%s)\n\n', file_name(Output.velocity_grid));
fprintf(fid, '## 分场景图\n\n');
for s = 1:numel(ResultsSet)
    fprintf(fid, '### %s\n\n', ResultsSet(s).id);
    fprintf(fid, '![%s](%s)\n\n', ResultsSet(s).id, ...
        file_name(Output.scenario_figures{s}));
end
end

function name = file_name(path_value)
[~, base, ext] = fileparts(path_value);
name = [base ext];
end

function out = sanitize_name(in)
out = regexprep(char(string(in)), '[^A-Za-z0-9_\\-]+', '_');
end
