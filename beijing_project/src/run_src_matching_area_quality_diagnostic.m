function Results = run_src_matching_area_quality_diagnostic()
% RUN_SRC_MATCHING_AREA_QUALITY_DIAGNOSTIC Compare full vs preloaded SAR areas.

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));

SceneFull = build_src_scene_15d(1, struct('use_loaded_map', false));
SceneLoaded = build_src_scene_15d(1, struct('use_loaded_map', true, 'num_load', 50));

P_select = SceneFull.init.P0(1:6, 1:6);
num_updates = numel(SceneFull.sar_frame_indices);
Full = init_series(num_updates);
Loaded = init_series(num_updates);

for u = 1:num_updates
    k = SceneFull.sar_frame_indices(u);
    Full = fill_one_update(Full, u, SceneFull, k, P_select);
    Loaded = fill_one_update(Loaded, u, SceneLoaded, k, P_select);
end

Results = struct();
Results.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Results.num_updates = num_updates;
Results.full_map_size = size(SceneFull.landmark_map.centers, 2);
Results.loaded_map_size = size(SceneLoaded.landmark_map.centers, 2);
Results.loaded_selection = SceneLoaded.landmark_map.selection;
Results.full = Full;
Results.loaded = Loaded;
Results.comparison = compare_series(Full, Loaded, SceneLoaded.landmark_map.centers);
Results.summary = summarize_results(Results);

mat_file = fullfile(script_dir, 'src_matching_area_quality_diagnostic_results.mat');
png_file = fullfile(script_dir, 'src_matching_area_quality_diagnostic.png');
md_file = fullfile(script_dir, 'src_matching_area_quality_diagnostic_summary.md');
save(mat_file, 'Results');
plot_quality_diagnostic(Results, png_file);
write_summary(md_file, Results, png_file);

fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', png_file);
fprintf('Saved: %s\n', md_file);
end

function Series = init_series(num_updates)
Series = struct();
Series.best_idx = zeros(1, num_updates);
Series.valid_count = zeros(1, num_updates);
Series.score_trace = nan(1, num_updates);
Series.fisher_trace = nan(1, num_updates);
Series.r_geom_trace = nan(1, num_updates);
Series.r_geom_det = nan(1, num_updates);
Series.range_dir = nan(3, num_updates);
Series.hfdp_dir = nan(3, num_updates);
Series.landmark = nan(3, num_updates);
Series.jump_distance = nan(1, num_updates);
end

function Series = fill_one_update(Series, update_idx, Scene, k, P_select)
[best_idx, valid_count, best] = best_landmark_metrics(Scene, k, P_select);
Series.best_idx(update_idx) = best_idx;
Series.valid_count(update_idx) = valid_count;
if best_idx <= 0
    return;
end
Series.score_trace(update_idx) = best.score_trace;
Series.fisher_trace(update_idx) = best.fisher_trace;
Series.r_geom_trace(update_idx) = best.r_geom_trace;
Series.r_geom_det(update_idx) = best.r_geom_det;
Series.range_dir(:, update_idx) = best.range_dir;
Series.hfdp_dir(:, update_idx) = best.hfdp_dir;
Series.landmark(:, update_idx) = Scene.landmark_map.centers(:, best_idx);
if update_idx > 1 && all(isfinite(Series.landmark(:, update_idx - 1)))
    Series.jump_distance(update_idx) = norm( ...
        Series.landmark(:, update_idx) - Series.landmark(:, update_idx - 1));
end
end

function [best_idx, valid_count, best] = best_landmark_metrics(Scene, k, P_select)
landmarks = Scene.landmark_map.centers;
true_p = Scene.truth.p(:, k);
true_v = Scene.truth.v(:, k);
valid_idx = visible_landmarks(landmarks, true_p, true_v, ...
    Scene.measurement.radar_max_range, Scene.measurement.radar_look_angle, ...
    Scene.measurement.radar_beam_width);
valid_count = numel(valid_idx);
best_idx = 0;
best = empty_metric();
if isempty(valid_idx)
    return;
end

best_score = inf;
for j = 1:numel(valid_idx)
    idx = valid_idx(j);
    metric = one_landmark_metric(true_p, true_v, P_select, landmarks(:, idx), ...
        Scene.landmark_map.landmark_std, Scene.measurement.sigma_R, ...
        Scene.measurement.sigma_fd, Scene.measurement.lambda);
    if metric.score_trace < best_score
        best_score = metric.score_trace;
        best_idx = idx;
        best = metric;
    end
end
end

function valid_idx = visible_landmarks(landmarks, true_p, true_v, max_range, look_angle, beam_width)
num_landmarks = size(landmarks, 2);
rel_pos = landmarks - true_p;
dist = sqrt(sum(rel_pos.^2, 1));
v_xy_norm = norm(true_v(1:2));
if v_xy_norm < 1e-9
    u_true_v2 = [1; 0];
else
    u_true_v2 = true_v(1:2) / v_xy_norm;
end
cross_dis = rel_pos(1:2, :) - u_true_v2 * dot(repmat(u_true_v2, 1, num_landmarks), rel_pos(1:2, :));
cross_dis = sqrt(sum(cross_dis.^2, 1));
valid_range_mask = (dist <= max_range) & (cross_dis > 7500);

v_mag = norm(true_v);
if v_mag < 1e-9
    u_v = [1; 0; 0];
else
    u_v = true_v / v_mag;
end
u_R = rel_pos ./ max(dist, realmin);
cos_angles = max(min(u_v' * u_R, 1), -1);
angles = acos(cos_angles);
valid_angle_mask = abs(angles - look_angle) <= (beam_width / 2);
valid_idx = find(valid_range_mask & valid_angle_mask);
end

function metric = one_landmark_metric(p, v, P_select, landmark, landmark_std, sigma_R, sigma_fd, lambda)
r = landmark - p;
rho = norm(r);
u = r / rho;
v_r = v' * u;

H_R_p = -u';
H_fd_p = (2 / (lambda * rho)) * (v_r * u' - v');
H_fd_v = (2 / lambda) * u';
H = [H_R_p, zeros(1, 3); H_fd_p, H_fd_v];
J_lm = [u'; -H_fd_p];
R_geom = (landmark_std^2) * (J_lm * J_lm');
R_radar = diag([sigma_R^2, sigma_fd^2]);
R_eq = R_radar + R_geom;
S = H * P_select * H' + R_eq;
K = P_select * H' / S;
P_update = P_select - K * H * P_select;

metric = struct();
metric.score_trace = trace(P_update);
metric.fisher_trace = trace(H' / R_eq * H);
metric.r_geom_trace = trace(R_geom);
metric.r_geom_det = det(R_geom + 1e-12 * eye(2));
metric.range_dir = u;
metric.hfdp_dir = normalize_vec(H_fd_p(:));
end

function metric = empty_metric()
metric = struct('score_trace', nan, 'fisher_trace', nan, ...
    'r_geom_trace', nan, 'r_geom_det', nan, ...
    'range_dir', nan(3, 1), 'hfdp_dir', nan(3, 1));
end

function v = normalize_vec(v)
n = norm(v);
if n < 1e-12
    v(:) = nan;
else
    v = v / n;
end
end

function C = compare_series(Full, Loaded, loaded_landmarks)
C = struct();
C.score_ratio_loaded_over_full = Loaded.score_trace ./ Full.score_trace;
C.fisher_ratio_loaded_over_full = Loaded.fisher_trace ./ Full.fisher_trace;
C.r_geom_ratio_loaded_over_full = Loaded.r_geom_trace ./ Full.r_geom_trace;
C.range_dir_angle_deg = vector_angle_deg(Full.range_dir, Loaded.range_dir);
C.hfdp_dir_angle_deg = vector_angle_deg(Full.hfdp_dir, Loaded.hfdp_dir);
C.selected_distance = sqrt(sum((Loaded.landmark - Full.landmark).^2, 1));
C.full_best_in_loaded = is_full_best_in_loaded(Full.landmark, loaded_landmarks);
C.full_switch_rate = switch_rate(Full.landmark);
C.loaded_switch_rate = switch_rate(Loaded.landmark);
C.full_unique_count = unique_landmark_count(Full.landmark);
C.loaded_unique_count = unique_landmark_count(Loaded.landmark);
end

function tf = is_full_best_in_loaded(full_landmarks, loaded_landmarks)
tf = false(1, size(full_landmarks, 2));
for i = 1:size(full_landmarks, 2)
    if ~all(isfinite(full_landmarks(:, i)))
        continue;
    end
    diff = loaded_landmarks - full_landmarks(:, i);
    tf(i) = any(sqrt(sum(diff.^2, 1)) < 1e-9);
end
end

function angles = vector_angle_deg(A, B)
angles = nan(1, size(A, 2));
for i = 1:size(A, 2)
    a = A(:, i);
    b = B(:, i);
    if all(isfinite(a)) && all(isfinite(b))
        angles(i) = acosd(max(min(a' * b / max(norm(a) * norm(b), realmin), 1), -1));
    end
end
end

function rate = switch_rate(landmarks)
valid = all(isfinite(landmarks), 1);
idx = find(valid);
if numel(idx) < 2
    rate = nan;
    return;
end
sw = false(1, numel(idx) - 1);
for i = 2:numel(idx)
    sw(i - 1) = norm(landmarks(:, idx(i)) - landmarks(:, idx(i - 1))) > 1e-9;
end
rate = mean(sw);
end

function n = unique_landmark_count(landmarks)
valid = all(isfinite(landmarks), 1);
if ~any(valid)
    n = 0;
    return;
end
coords = round(landmarks(:, valid)' * 1e9) / 1e9;
[~, ia] = unique(coords, 'rows'); %#ok<ASGLU>
n = numel(ia);
end

function S = summarize_results(Results)
C = Results.comparison;
S = struct();
S.mean_valid_full = mean(Results.full.valid_count, 'omitnan');
S.mean_valid_loaded = mean(Results.loaded.valid_count, 'omitnan');
S.min_valid_loaded = min(Results.loaded.valid_count);
S.full_best_in_loaded_count = nnz(C.full_best_in_loaded);
S.full_best_in_loaded_rate = mean(C.full_best_in_loaded);
S.mean_score_ratio = mean(C.score_ratio_loaded_over_full, 'omitnan');
S.median_score_ratio = median(C.score_ratio_loaded_over_full, 'omitnan');
S.mean_fisher_ratio = mean(C.fisher_ratio_loaded_over_full, 'omitnan');
S.median_fisher_ratio = median(C.fisher_ratio_loaded_over_full, 'omitnan');
S.mean_r_geom_ratio = mean(C.r_geom_ratio_loaded_over_full, 'omitnan');
S.median_r_geom_ratio = median(C.r_geom_ratio_loaded_over_full, 'omitnan');
S.mean_range_angle_deg = mean(C.range_dir_angle_deg, 'omitnan');
S.mean_hfdp_angle_deg = mean(C.hfdp_dir_angle_deg, 'omitnan');
S.mean_selected_distance = mean(C.selected_distance, 'omitnan');
S.full_switch_rate = C.full_switch_rate;
S.loaded_switch_rate = C.loaded_switch_rate;
S.full_unique_count = C.full_unique_count;
S.loaded_unique_count = C.loaded_unique_count;
S.mean_full_jump = mean(Results.full.jump_distance, 'omitnan');
S.mean_loaded_jump = mean(Results.loaded.jump_distance, 'omitnan');
end

function plot_quality_diagnostic(Results, png_file)
t = 1:Results.num_updates;
C = Results.comparison;
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1500, 950]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, 'SRC matching-area quality: 2000 online candidates vs 50 preselected candidates');

nexttile(tl, 1);
plot(t, C.score_ratio_loaded_over_full, '-o', 'LineWidth', 1.4, 'MarkerSize', 3.5);
yline(1, '--k');
grid on; box on;
xlabel('SAR update index');
ylabel('loaded/full');
title('Expected posterior trace ratio (lower is better)');

nexttile(tl, 2);
plot(t, C.fisher_ratio_loaded_over_full, '-o', 'LineWidth', 1.4, 'MarkerSize', 3.5);
yline(1, '--k');
grid on; box on;
xlabel('SAR update index');
ylabel('loaded/full');
title('Fisher trace ratio (higher is better)');

nexttile(tl, 3);
plot(t, C.range_dir_angle_deg, '-o', 'LineWidth', 1.4, 'MarkerSize', 3.5);
grid on; box on;
xlabel('SAR update index');
ylabel('deg');
title('LOS angle between selected full-map and loaded-map areas');

nexttile(tl, 4);
plot(t, Results.full.jump_distance / 1000, '-o', 'LineWidth', 1.4, 'MarkerSize', 3.5);
hold on;
plot(t, Results.loaded.jump_distance / 1000, '-s', 'LineWidth', 1.4, 'MarkerSize', 3.5);
grid on; box on;
xlabel('SAR update index');
ylabel('km');
title('Selected-area jump distance');
legend({'full 2000', 'loaded 50'}, 'Location', 'best');

exportgraphics(fig, png_file, 'Resolution', 220);
close(fig);
end

function write_summary(md_file, Results, png_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));
S = Results.summary;

fprintf(fid, '# SRC 匹配区质量诊断：2000 全候选 vs 50 预选\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。\n');
fprintf(fid, '- 对比对象：旧式每帧从 2000 个匹配区在线选；新式先用 `first_select + greedy_rec` 离线预选 50 个，再在线选。\n');
fprintf(fid, '- 诊断口径：使用真实 SAR 帧轨迹与同一 `P0(1:6,1:6)`，复现 `select_optimal_landmark_sar` 的 expected posterior trace 评分。\n');
fprintf(fid, '- 图：`%s`\n\n', png_file);

fprintf(fid, '## 总表\n\n');
fprintf(fid, '| 指标 | 2000 全候选 | 50 预选 | 判读 |\n');
fprintf(fid, '|---|---:|---:|---|\n');
fprintf(fid, '| 平均每帧可见候选数 | %.6g | %.6g | 50 预选显著减少在线自由度。 |\n', ...
    S.mean_valid_full, S.mean_valid_loaded);
fprintf(fid, '| 最少每帧可见候选数 | %.6g | %.6g | 若 50 预选仍大于 0，说明覆盖没有断帧。 |\n', ...
    min(Results.full.valid_count), S.min_valid_loaded);
fprintf(fid, '| 在线选中唯一匹配区数 | %.6g | %.6g | 唯一数越少，序列越集中。 |\n', ...
    S.full_unique_count, S.loaded_unique_count);
fprintf(fid, '| 选点切换率 | %.6g | %.6g | 越高说明在线选点越跳。 |\n', ...
    S.full_switch_rate, S.loaded_switch_rate);
fprintf(fid, '| 平均选点跳变距离/km | %.6g | %.6g | 越大说明相邻 SAR 帧几何切换越剧烈。 |\n', ...
    S.mean_full_jump / 1000, S.mean_loaded_jump / 1000);
fprintf(fid, '| 2000 全候选最优点落在 50 预选内 | %.6g / %d | n/a | 衡量 50 预选是否保留逐帧最优点。 |\n', ...
    S.full_best_in_loaded_count, Results.num_updates);
fprintf(fid, '| expected posterior trace 比值 loaded/full | n/a | mean %.6g, median %.6g | 小于 1 表示 50 预选反而评分更好；大于 1 表示信息质量下降。 |\n', ...
    S.mean_score_ratio, S.median_score_ratio);
fprintf(fid, '| Fisher trace 比值 loaded/full | n/a | mean %.6g, median %.6g | 大于 1 表示 Fisher 信息更强；小于 1 表示信息弱化。 |\n', ...
    S.mean_fisher_ratio, S.median_fisher_ratio);
fprintf(fid, '| R_geom trace 比值 loaded/full | n/a | mean %.6g, median %.6g | 小于 1 表示几何误差传播更小。 |\n', ...
    S.mean_r_geom_ratio, S.median_r_geom_ratio);
fprintf(fid, '| LOS 方向夹角均值/deg | n/a | %.6g | 说明两种选法选出的量测方向差别。 |\n', ...
    S.mean_range_angle_deg);
fprintf(fid, '| H_fd,p 方向夹角均值/deg | n/a | %.6g | 说明 Doppler 对位置敏感方向差别。 |\n\n', ...
    S.mean_hfdp_angle_deg);

fprintf(fid, '## 关键结论\n\n');
write_conclusions(fid, Results);

fprintf(fid, '## 逐帧摘要\n\n');
fprintf(fid, '| update | valid full | valid loaded | score ratio | fisher ratio | Rgeom ratio | LOS angle deg | selected distance km | full-best in loaded |\n');
fprintf(fid, '|---:|---:|---:|---:|---:|---:|---:|---:|---|\n');
for i = 1:Results.num_updates
    fprintf(fid, '| %d | %d | %d | %.6g | %.6g | %.6g | %.6g | %.6g | %s |\n', ...
        i, Results.full.valid_count(i), Results.loaded.valid_count(i), ...
        Results.comparison.score_ratio_loaded_over_full(i), ...
        Results.comparison.fisher_ratio_loaded_over_full(i), ...
        Results.comparison.r_geom_ratio_loaded_over_full(i), ...
        Results.comparison.range_dir_angle_deg(i), ...
        Results.comparison.selected_distance(i) / 1000, ...
        string(Results.comparison.full_best_in_loaded(i)));
end
end

function write_conclusions(fid, Results)
S = Results.summary;
fprintf(fid, '1. 50 预选把平均可见候选数从 `%.3g` 降到 `%.3g`，所以用户直觉中的“在线可选自由度下降”是成立的。\n', ...
    S.mean_valid_full, S.mean_valid_loaded);
fprintf(fid, '2. 2000 全候选逐帧最优点只有 `%d/%d` 落在 50 预选集合内，说明新算法没有保留旧在线策略每一帧的局部最优点。\n', ...
    S.full_best_in_loaded_count, Results.num_updates);
fprintf(fid, '3. 但最终质量不能只看候选数量，还要看评分、几何误差传播和选点跳变：本诊断中 expected posterior trace 比值均值为 `%.3g`，Fisher trace 比值均值为 `%.3g`，R_geom trace 比值均值为 `%.3g`。\n', ...
    S.mean_score_ratio, S.mean_fisher_ratio, S.mean_r_geom_ratio);
fprintf(fid, '4. 两种选法的 LOS 方向均值夹角为 `%.3g deg`，H_fd,p 方向均值夹角为 `%.3g deg`，这会直接改变 range/Doppler 粗差投影到状态更新的方向。\n', ...
    S.mean_range_angle_deg, S.mean_hfdp_angle_deg);
fprintf(fid, '5. 因此，旧匹配区和新 SRC 匹配区下 RF/OC 消融结论不同并不矛盾：候选数减少改变了可选自由度，同时也改变了量测几何序列，RF/OC 对这种几何序列高度敏感。\n');
end
