function Arsenal = write_filter_arsenal_full_rmse_15d(Results)
% WRITE_FILTER_ARSENAL_FULL_RMSE_15D Plot and document the retained arsenal.

if nargin < 1 || isempty(Results)
    load(fullfile('results', 'latest', 'filter_screening_15d_results.mat'), 'Results');
end

out_dir = Results.package_cfg.results_latest_dir;
docs_dir = Results.package_cfg.docs_dir;
history_dir = Results.package_cfg.experiment_history_dir;
artifacts_dir = Results.package_cfg.artifacts_dir;
ensure_dir(out_dir);
ensure_dir(docs_dir);
ensure_dir(history_dir);
ensure_dir(artifacts_dir);

omit_ids = {'rocrckf_matrixr_15d', 'root_vbsrckf_port_15d'};
plot_indices = [];
omitted_indices = [];
for i = 1:numel(Results.exec_registry)
    if any(strcmp(Results.exec_registry(i).id, omit_ids))
        omitted_indices(end + 1) = i; %#ok<AGROW>
    else
        plot_indices(end + 1) = i; %#ok<AGROW>
    end
end

FigureFiles = {};
for s = 1:numel(Results.scenarios)
    S = Results.scenarios(s);
    FigureFiles{end + 1} = plot_one_scenario(Results, S, plot_indices, out_dir); %#ok<AGROW>
    FigureFiles{end + 1} = plot_grouped_scenario(Results, S, plot_indices, out_dir); %#ok<AGROW>
end

md_file = fullfile(docs_dir, 'filter_arsenal_full_rmse.md');
write_markdown(md_file, Results, plot_indices, omitted_indices, FigureFiles);
[exp_dir, exp_id] = archive_arsenal_report(Results, md_file, FigureFiles);
append_experiment_log(fullfile(history_dir, 'experiment_log.md'), Results, exp_dir, exp_id, md_file, FigureFiles);

Arsenal = struct();
Arsenal.plot_indices = plot_indices;
Arsenal.omitted_indices = omitted_indices;
Arsenal.figure_files = FigureFiles;
Arsenal.markdown_file = md_file;
Arsenal.experiment_dir = exp_dir;
Arsenal.experiment_id = exp_id;
end

function fig_file = plot_one_scenario(Results, S, plot_indices, out_dir)
labels = arrayfun(@(idx) short_plot_label(Results.exec_registry(idx)), ...
    plot_indices, 'UniformOutput', false);
colors = arsenal_colors(numel(plot_indices));
styles = {'-', '--', ':', '-.'};
t = S.time_vector;
t_zoom_mask = t >= 6;
if ~any(t_zoom_mask)
    t_zoom_mask = true(size(t));
end

pos_values = [];
vel_values = [];
for i = 1:numel(plot_indices)
    M = S.exec_metrics(plot_indices(i));
    pos_values = [pos_values, M.rmse_pos_curve(t_zoom_mask)]; %#ok<AGROW>
    vel_values = [vel_values, M.rmse_vel_curve(t_zoom_mask)]; %#ok<AGROW>
end
pos_cap = cap_axis(pos_values, 120, 220, 1.35);
vel_cap = cap_axis(vel_values, 12, 22, 1.35);

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [80, 80, 1520, 920]);
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

ax1 = nexttile(tl, 1);
hold(ax1, 'on');
ylim(ax1, [0, pos_cap]);
shade_outlier(ax1, t, S.outlier_full_indices);
line_handles = gobjects(numel(plot_indices), 1);
for i = 1:numel(plot_indices)
    M = S.exec_metrics(plot_indices(i));
    line_handles(i) = plot(ax1, t, M.rmse_pos_curve, 'Color', colors(i, :), ...
        'LineStyle', styles{mod(i - 1, numel(styles)) + 1}, ...
        'LineWidth', 1.7, 'DisplayName', labels{i});
end
grid(ax1, 'on');
ylabel(ax1, 'Position RMSE norm / m');
title(ax1, sprintf('%s: all arsenal position RMSE, y-axis capped for comparison', S.name), ...
    'Interpreter', 'none');
legend(ax1, line_handles, labels, 'Location', 'eastoutside', 'Interpreter', 'none');

ax2 = nexttile(tl, 2);
hold(ax2, 'on');
ylim(ax2, [0, vel_cap]);
shade_outlier(ax2, t, S.outlier_full_indices);
line_handles = gobjects(numel(plot_indices), 1);
for i = 1:numel(plot_indices)
    M = S.exec_metrics(plot_indices(i));
    line_handles(i) = plot(ax2, t, M.rmse_vel_curve, 'Color', colors(i, :), ...
        'LineStyle', styles{mod(i - 1, numel(styles)) + 1}, ...
        'LineWidth', 1.7, 'DisplayName', labels{i});
end
grid(ax2, 'on');
xlabel(ax2, 'Time / s');
ylabel(ax2, 'Velocity RMSE norm / m/s');
title(ax2, sprintf('%s: all arsenal velocity RMSE, y-axis capped for comparison', S.name), ...
    'Interpreter', 'none');
legend(ax2, line_handles, labels, 'Location', 'eastoutside', 'Interpreter', 'none');

fig_file = fullfile(out_dir, sprintf('arsenal_rmse_%s_all.png', sanitize_filename(S.name)));
exportgraphics(fig, fig_file, 'Resolution', 190);
close(fig);
end

function fig_file = plot_grouped_scenario(Results, S, plot_indices, out_dir)
core_keys = {'ckf_base', 'huber_ckf', 'rckf_rfoc', 'fixedlag_robust', ...
    'ckf_temporal_dcs', 'ckf_dcs_geom_info'};
adaptive_keys = {'ieskf_base', 'rocrckf_scalarr', 'rocrckf_credgate', ...
    'dualr_imm_ckf', 'ckf_gain_gate', 'rocrckf_tuned_gated'};
groups = {indices_by_keys(Results, plot_indices, core_keys), ...
    indices_by_keys(Results, plot_indices, adaptive_keys)};
group_titles = {'Core / low-cost mechanisms', 'Adaptive / robust-gated mechanisms'};

t = S.time_vector;
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [80, 80, 1720, 980]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

for g = 1:2
    idxs = groups{g};
    colors = arsenal_colors(numel(idxs));
    styles = {'-', '--', ':', '-.'};
    labels = arrayfun(@(idx) short_plot_label(Results.exec_registry(idx)), ...
        idxs, 'UniformOutput', false);
    [pos_cap, vel_cap] = caps_for_indices(S, idxs, t);

    axp = nexttile(tl, g);
    hold(axp, 'on');
    ylim(axp, [0, pos_cap]);
    shade_outlier(axp, t, S.outlier_full_indices);
    hp = gobjects(numel(idxs), 1);
    for i = 1:numel(idxs)
        M = S.exec_metrics(idxs(i));
        hp(i) = plot(axp, t, M.rmse_pos_curve, 'Color', colors(i, :), ...
            'LineStyle', styles{mod(i - 1, numel(styles)) + 1}, ...
            'LineWidth', 1.9, 'DisplayName', labels{i});
    end
    grid(axp, 'on');
    title(axp, sprintf('%s - %s position', S.name, group_titles{g}), 'Interpreter', 'none');
    ylabel(axp, 'Position RMSE norm / m');
    legend(axp, hp, labels, 'Location', 'eastoutside', 'Interpreter', 'none');

    axv = nexttile(tl, g + 2);
    hold(axv, 'on');
    ylim(axv, [0, vel_cap]);
    shade_outlier(axv, t, S.outlier_full_indices);
    hv = gobjects(numel(idxs), 1);
    for i = 1:numel(idxs)
        M = S.exec_metrics(idxs(i));
        hv(i) = plot(axv, t, M.rmse_vel_curve, 'Color', colors(i, :), ...
            'LineStyle', styles{mod(i - 1, numel(styles)) + 1}, ...
            'LineWidth', 1.9, 'DisplayName', labels{i});
    end
    grid(axv, 'on');
    title(axv, sprintf('%s - %s velocity', S.name, group_titles{g}), 'Interpreter', 'none');
    xlabel(axv, 'Time / s');
    ylabel(axv, 'Velocity RMSE norm / m/s');
    legend(axv, hv, labels, 'Location', 'eastoutside', 'Interpreter', 'none');
end

fig_file = fullfile(out_dir, sprintf('arsenal_rmse_%s_grouped.png', sanitize_filename(S.name)));
exportgraphics(fig, fig_file, 'Resolution', 190);
close(fig);
end

function idxs = indices_by_keys(Results, plot_indices, keys)
idxs = [];
for k = 1:numel(keys)
    for i = 1:numel(plot_indices)
        idx = plot_indices(i);
        if strcmp(Results.exec_registry(idx).execution_key, keys{k})
            idxs(end + 1) = idx; %#ok<AGROW>
        end
    end
end
end

function [pos_cap, vel_cap] = caps_for_indices(S, idxs, t)
t_zoom_mask = t >= 6;
if ~any(t_zoom_mask)
    t_zoom_mask = true(size(t));
end
pos_values = [];
vel_values = [];
for i = 1:numel(idxs)
    M = S.exec_metrics(idxs(i));
    pos_values = [pos_values, M.rmse_pos_curve(t_zoom_mask)]; %#ok<AGROW>
    vel_values = [vel_values, M.rmse_vel_curve(t_zoom_mask)]; %#ok<AGROW>
end
pos_cap = cap_axis(pos_values, 90, 180, 1.30);
vel_cap = cap_axis(vel_values, 10, 20, 1.30);
end

function write_markdown(md_file, Results, plot_indices, omitted_indices, FigureFiles)
fid = fopen(md_file, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot write markdown: %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# 15维滤波器武器库全程 RMSE 对照\n\n');
fprintf(fid, '本页基于 `results/latest/filter_screening_15d_results.mat`，没有重新跑蒙特卡洛，只是把已经完成的 20 次结果按“武器库”视角重新整理和作图。\n\n');
fprintf(fid, '图的 x 轴保留全程；y 轴上限有意压低，用来区分收敛后的算法差异。因此 0-6 s 左右的初始化大峰值会被截断，但全程 RMSE 数值仍在表格中保留。\n\n');

fprintf(fid, '## 图\n\n');
fprintf(fid, '每个场景有两张图：`all` 是所有武器库算法放在同一张图里；`grouped` 把算法分成两组，便于逐条辨认。\n\n');
for i = 1:numel(FigureFiles)
    [~, name, ext] = fileparts(FigureFiles{i});
    fprintf(fid, '- [%s%s](../results/latest/%s%s)\n', name, ext, name, ext);
end
fprintf(fid, '\n');

fprintf(fid, '## 主图中绘制的算法\n\n');
fprintf(fid, '| 图例标签 | 执行机制 | 对应候选/根目录算法 | 为什么值得放进武器库 |\n');
fprintf(fid, '|---|---|---|---|\n');
for i = 1:numel(plot_indices)
    idx = plot_indices(i);
    Def = Results.exec_registry(idx);
    fprintf(fid, '| %s | `%s` | %s | %s |\n', ...
        short_plot_label(Def), Def.execution_key, aliases_for_exec(Results, idx), reason_for_key(Def.execution_key));
end
fprintf(fid, '\n');

fprintf(fid, '## 指标表\n\n');
fprintf(fid, '| 图例标签 | 综合分数 | clean位置 | clean速度 | 粗差场景全程位置 | 粗差场景全程速度 | 粗差窗口位置 | 粗差窗口速度 |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(plot_indices)
    idx = plot_indices(i);
    C = Results.scenarios(1).exec_metrics(idx);
    O = Results.scenarios(2).exec_metrics(idx);
    fprintf(fid, '| %s | %.4f | %.3f | %.3f | %.3f | %.3f | %.3f | %.3f |\n', ...
        short_plot_label(Results.exec_registry(idx)), Results.selection.score(idx), ...
        C.whole_pos_rmse, C.whole_vel_rmse, O.whole_pos_rmse, O.whole_vel_rmse, ...
        O.outlier_pos_rmse, O.outlier_vel_rmse);
end
fprintf(fid, '\n');

fprintf(fid, '## 没画进主图的算法\n\n');
fprintf(fid, '| 算法 | 执行机制 | 原因 |\n');
fprintf(fid, '|---|---|---|\n');
for i = 1:numel(omitted_indices)
    idx = omitted_indices(i);
    Def = Results.exec_registry(idx);
    O = Results.scenarios(2).exec_metrics(idx);
    fprintf(fid, '| %s | `%s` | 这次 matrix-R / eq23 族速度和粗差窗口明显拖后腿：粗差位置 %.3f m，粗差速度 %.3f m/s，放进图会压缩其他曲线的可读性。 |\n', ...
        Def.display_name, Def.execution_key, O.outlier_pos_rmse, O.outlier_vel_rmse);
end
fprintf(fid, '\n');

fprintf(fid, '## 检查结论\n\n');
fprintf(fid, '- `ROCRCKF-credGate-15D` 不应简单淘汰：它的 clean/outlier 全程位置 RMSE 都很靠前，只是在粗差窗口位置和速度上不如 `scalarR` / `RCKF-RFOC`。\n');
fprintf(fid, '- `root alg_vbfkf -> ROCRCKF-gated-15D` 也值得保留：它对应 `alg_vbfkf`、`alg_vbpr_srckf_proxy_v5`、`alg_vspgaf` 这一类门控 VB-R 思路，位置指标好，速度略有代价。\n');
fprintf(fid, '- `DualR-IMM-CKF-15D`、`Huber-CKF-15D`、`gainGate-15D` 的优势没有前两类突出，但代表不同鲁棒触发方式，最终场景未定时适合作为备选武器。\n');
fprintf(fid, '- `IESKF-15D` 位置全程 RMSE 很低，但速度和粗差窗口明显弱，建议只作为位置优先场景的参照，不作为默认鲁棒主力。\n');
end

function [exp_dir, exp_id] = archive_arsenal_report(Results, md_file, FigureFiles)
root = Results.package_cfg.artifacts_dir;
ensure_dir(root);
listing = dir(fullfile(root, 'EXP-*'));
max_id = 0;
for i = 1:numel(listing)
    tokens = regexp(listing(i).name, '^EXP-(\d+)$', 'tokens', 'once');
    if ~isempty(tokens)
        max_id = max(max_id, str2double(tokens{1}));
    end
end
exp_id = max_id + 1;
exp_name = sprintf('EXP-%03d', exp_id);
exp_dir = fullfile(root, exp_name);
ensure_dir(exp_dir);
copyfile(md_file, fullfile(exp_dir, 'filter_arsenal_full_rmse.md'));
for i = 1:numel(FigureFiles)
    [~, name, ext] = fileparts(FigureFiles{i});
    copyfile(FigureFiles{i}, fullfile(exp_dir, [name, ext]));
end
end

function append_experiment_log(log_file, Results, exp_dir, exp_id, md_file, FigureFiles) %#ok<INUSD>
if exist(log_file, 'file') ~= 2
    fid0 = fopen(log_file, 'w', 'n', 'UTF-8');
    fprintf(fid0, '# 实验记录\n\n');
    fclose(fid0);
end
fid = fopen(log_file, 'a', 'n', 'UTF-8');
if fid < 0
    error('Cannot append experiment log: %s', log_file);
end
cleanup = onCleanup(@() fclose(fid));
exp_name = sprintf('EXP-%03d', exp_id);
fprintf(fid, '## %s：15维滤波器武器库全程RMSE重绘\n\n', exp_name);
fprintf(fid, '- 实验目的：检查是否有未进入严格最终六个、但在未来未知场景中仍值得保留的滤波机制。\n');
fprintf(fid, '- 改动内容：不重跑蒙特卡洛，读取已有20次结果，按可读 y 轴重绘全程位置/速度 RMSE，并写出武器库说明。\n');
fprintf(fid, '- 结果归档：[filter_arsenal_full_rmse.md](artifacts/%s/filter_arsenal_full_rmse.md)。\n', exp_name);
for i = 1:numel(FigureFiles)
    [~, name, ext] = fileparts(FigureFiles{i});
    fprintf(fid, '  - 图：[%s%s](artifacts/%s/%s%s)\n', name, ext, exp_name, name, ext);
end
fprintf(fid, '- 结论：除严格最终六个外，`ROCRCKF-credGate-15D`、`ROCRCKF-gated-15D`、`DualR-IMM-CKF-15D`、`Huber-CKF-15D`、`gainGate-15D` 和 `IESKF-15D` 都有保留价值，但适用重点不同。\n');
fprintf(fid, '- 对推理链的影响：当前代码包应区分“严格筛选最优集”和“未来场景武器库”，不要把一次综合排名当成最终唯一算法集合。\n');
fprintf(fid, '- 建议下一步：等最终粗差强度、持续时间和是否更重视位置/速度确定后，再从武器库里收窄。\n\n');
end

function s = aliases_for_exec(Results, exec_idx)
mask = Results.exec_map == exec_idx;
items = cell(1, sum(mask));
pos = 1;
for i = find(mask)
    items{pos} = Results.registry(i).display_name;
    pos = pos + 1;
end
s = strjoin(items, '<br>');
end

function reason = reason_for_key(key)
switch char(key)
    case 'ieskf_base'
        reason = '位置全程 RMSE 很低，适合作为位置优先参照；速度和粗差窗口较弱。';
    case 'ckf_base'
        reason = '基础 CKF/SRCKF 参照，是判断其他鲁棒机制是否真的有收益的锚点。';
    case 'huber_ckf'
        reason = '通道级 Huber 膨胀，结构简单，适合温和粗差备选。';
    case 'rckf_rfoc'
        reason = '本次综合分数最好，速度和粗差窗口速度表现稳。';
    case 'rocrckf_scalarr'
        reason = '粗差窗口位置最好，是 ROCRCKF 家族必须保留的主力。';
    case 'rocrckf_credgate'
        reason = '全程位置表现很强，前次经验也显示它有潜力；这次只是粗差窗口不占优。';
    case 'dualr_imm_ckf'
        reason = '双 R 模型切换，代表另一类慢/快噪声解释路径。';
    case 'fixedlag_robust'
        reason = '固定滞后反馈机制，和单帧鲁棒滤波不同，适合保留作结构性备选。';
    case 'ckf_gain_gate'
        reason = '马氏/NIS 门控机制，当前粗差位置弱，但适合做触发式保护对照。';
    case 'ckf_temporal_dcs'
        reason = '对应 FKF/tail FKF 的15维移植，整体接近 CKF，代价小。';
    case 'rocrckf_tuned_gated'
        reason = '门控 scalar VB-R 家族，位置表现好，代表 VS-PGAF/VB-FKF 类思路。';
    case 'ckf_dcs_geom_info'
        reason = '残差时序 + 几何信息代理，代表 P/R 代理调节类移植。';
    otherwise
        reason = '保留为候选机制。';
end
end

function label = short_plot_label(Def)
switch char(Def.execution_key)
    case 'ieskf_base'
        label = 'IESKF';
    case 'ckf_base'
        label = 'CKF/SRCKF';
    case 'huber_ckf'
        label = 'Huber-CKF';
    case 'rckf_rfoc'
        label = 'RCKF-RFOC';
    case 'rocrckf_scalarr'
        label = 'ROCRCKF-scalarR';
    case 'rocrckf_credgate'
        label = 'ROCRCKF-credGate';
    case 'dualr_imm_ckf'
        label = 'DualR-IMM';
    case 'fixedlag_robust'
        label = 'FixedLag';
    case 'ckf_gain_gate'
        label = 'gainGate';
    case 'ckf_temporal_dcs'
        label = 'temporalDCS';
    case 'rocrckf_tuned_gated'
        label = 'ROCRCKF-gated';
    case 'ckf_dcs_geom_info'
        label = 'DCS+Geom';
    otherwise
        label = Def.display_name;
end
end

function cap = cap_axis(values, min_cap, max_cap, margin)
values = values(isfinite(values));
if isempty(values)
    cap = min_cap;
    return;
end
values = sort(values(:));
idx = max(1, min(numel(values), round(0.985 * numel(values))));
cap = values(idx) * margin;
cap = min(max(cap, min_cap), max_cap);
end

function colors = arsenal_colors(n)
base = [ ...
    0.000, 0.447, 0.741; ...
    0.850, 0.325, 0.098; ...
    0.929, 0.694, 0.125; ...
    0.494, 0.184, 0.556; ...
    0.466, 0.674, 0.188; ...
    0.301, 0.745, 0.933; ...
    0.635, 0.078, 0.184; ...
    0.000, 0.500, 0.500; ...
    0.750, 0.400, 0.050; ...
    0.200, 0.200, 0.200; ...
    0.550, 0.200, 0.700; ...
    0.100, 0.600, 0.300];
if n <= size(base, 1)
    colors = base(1:n, :);
else
    colors = lines(n);
end
end

function shade_outlier(ax, time_vector, outlier_idx)
if isempty(outlier_idx)
    return;
end
outlier_idx = outlier_idx(outlier_idx >= 1 & outlier_idx <= numel(time_vector));
if isempty(outlier_idx)
    return;
end
yl = ylim(ax);
runs = contiguous_time_runs(time_vector, outlier_idx);
for r = 1:size(runs, 1)
    t1 = runs(r, 1);
    t2 = runs(r, 2);
    patch(ax, [t1, t2, t2, t1], [yl(1), yl(1), yl(2), yl(2)], ...
        [0.82, 0.82, 0.82], 'FaceAlpha', 0.28, 'EdgeColor', 'none', ...
        'HandleVisibility', 'off');
end
ylim(ax, yl);
end

function runs = contiguous_time_runs(time_vector, idx)
idx = unique(idx(:)');
t = time_vector(idx);
if numel(t) == 1
    dt = median(diff(time_vector));
    runs = [t - 0.5 * dt, t + 0.5 * dt];
    return;
end
dt_update = median(diff(t));
breaks = [1, find(diff(t) > 1.5 * dt_update) + 1, numel(t) + 1];
runs = zeros(numel(breaks) - 1, 2);
for i = 1:numel(breaks) - 1
    a = breaks(i);
    b = breaks(i + 1) - 1;
    runs(i, :) = [t(a) - 0.5 * dt_update, t(b) + 0.5 * dt_update];
end
end

function s = sanitize_filename(s)
s = regexprep(char(s), '[^a-zA-Z0-9_-]', '_');
end

function ensure_dir(path_name)
if exist(path_name, 'dir') ~= 7
    mkdir(path_name);
end
end
