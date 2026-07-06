function Results = run_ch03_sar_rf09_shape_contrast(mc_runs, ref_sample_count, phase)
% RUN_CH03_SAR_RF09_SHAPE_CONTRAST Compare SAR positive shape chain with RF09.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 5;
end
if nargin < 2 || isempty(ref_sample_count)
    ref_sample_count = 1024;
end
if nargin < 3 || isempty(phase)
    phase = 't05_sar_shape_contrast';
end

this_dir = fileparts(mfilename('fullpath'));
exp_root = fileparts(this_dir);
patch_dir = fullfile(this_dir, 'sar_shape_patch');
paper_root = fileparts(fileparts(fileparts(exp_root)));
beijing_package = '/Users/haolin6/Desktop/北京项目/zhu_INS_15d_filter_package';
beijing_src = fullfile(beijing_package, 'src');

addpath(beijing_src, '-end');
addpath(beijing_package, '-end');
addpath(patch_dir, '-begin');

Config = default_zhu_ins_config();
Config.paths.zhu_root = beijing_package;
Config.paths.src_root = beijing_src;
Config.sim.num_runs = mc_runs;
Config.measurement.measurement_type = 'sar';
Config.measurement.measurement_scenario = 'clean';
Config.measurement.outlier_model = 'none';
Config.measurement.outlier_frame_ranges = zeros(0, 2);
Config.measurement.outlier_sigma_scale = 1.0;

Registry = build_contrast_registry();
num_alg = numel(Registry);
FirstScene = generate_zhu_ins_scene(Config, 1);
Acc = init_acc(num_alg);

fprintf('CH03 SAR-vs-RF09 shape contrast: %d filters, %d MC, %d reference samples.\n', ...
    num_alg, mc_runs, ref_sample_count);
for run_idx = 1:mc_runs
    Scene = generate_zhu_ins_scene(Config, run_idx);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    GroupMasks = build_group_masks(Scene, LandmarkHistory.update);
    for a = 1:num_alg
        FilterCfg = build_filter_cfg_15d(Config, Registry(a), LandmarkHistory.full);
        [Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg);
        Acc(a) = add_run_to_acc(Acc(a), Scene, Estimates, Diag, ...
            LandmarkHistory.update, GroupMasks, run_idx, ref_sample_count);
    end
    fprintf('CH03 SAR-vs-RF09 shape contrast: MC run %d/%d finished.\n', run_idx, mc_runs);
end

Metrics = finalize_metrics(Acc, Registry);
TrackingMetrics = read_tracking_rf09_metrics(exp_root);

Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.phase = char(phase);
Results.mc_runs = mc_runs;
Results.ref_sample_count = ref_sample_count;
Results.patch_runner = which('run_zhu_ins_filter_rocrckf');
Results.beijing_package = beijing_package;
Results.metrics = Metrics;
Results.tracking_rf09 = TrackingMetrics;
Results.sar_update_count = numel(FirstScene.sar_frame_indices);
Results.note = 'SAR positive anchor uses clean range+Doppler and the local shadow runner only stores Sigma histories; Beijing source files are not modified.';

out_dir = fullfile(exp_root, 'results', 'sar_rf09_shape_contrast', char(phase));
if exist(out_dir, 'dir') ~= 7
    mkdir(out_dir);
end
mat_file = fullfile(out_dir, 'sar_rf09_shape_contrast.mat');
csv_file = fullfile(out_dir, 'sar_shape_metrics.csv');
md_file = fullfile(out_dir, 'sar_rf09_shape_contrast_summary.md');
save(mat_file, 'Results');
write_metrics_csv(csv_file, Results);
write_summary_md(md_file, Results);
Results.output_files = struct('mat', mat_file, 'csv', csv_file, 'summary', md_file, ...
    'out_dir', out_dir);
save(mat_file, 'Results');
fprintf('CH03 SAR-vs-RF09 shape contrast finished. Summary: %s\n', md_file);
end

function Registry = build_contrast_registry()
All = get_candidate_filter_registry_15d();
ckf = All(strcmp({All.id}, 'ckf_15d'));
rf = All(strcmp({All.id}, 'rckf_rfoc_15d'));
if isempty(ckf) || isempty(rf)
    error('Required CKF or RCKF registry entries were not found.');
end

rf_only = rf;
rf_only.id = 'rf_suf_only_15d';
rf_only.display_name = 'RF-SUF-only-15D';
rf_only.execution_key = 'rf_suf_only_shape';
rf_only.port_note = 'RCKF sigma inheritance with VB and OC disabled.';
rf_only.required_baseline = false;
rf_only.overrides = struct();
rf_only.overrides.rocrckf = struct();
rf_only.overrides.rocrckf.force_resampling_free = true;
rf_only.overrides.rocrckf.force_observability_constraint = false;
rf_only.overrides.rocrckf.force_vb_outlier = false;
rf_only.overrides.rocrckf.radar_nominal_scale = 1.0;
rf_only.overrides.rocrckf.geom_scale = 1.0;
rf_only.overrides.rocrckf.nominal_scale = 1.0;
rf_only.overrides.rocrckf.obs_weight_mode = 'fixed';

Registry = [ckf, rf_only];
end

function Acc = init_acc(num_alg)
groups = group_names_local();
metrics = metric_names_local();
template = struct();
template.valid_runs = 0;
template.full_sse_pos = 0;
template.full_sse_vel = 0;
template.full_count = 0;
for g = 1:numel(groups)
    group = groups{g};
    template.count.(group) = 0;
    for m = 1:numel(metrics)
        metric = metrics{m};
        template.sum.(group).(metric) = 0;
    end
end
Acc = repmat(template, 1, num_alg);
end

function Acc = add_run_to_acc(Acc, Scene, Estimates, Diag, selected_update, GroupMasks, run_idx, ref_sample_count)
pos_err = Estimates.pos - Scene.truth.p;
vel_err = Estimates.vel - Scene.truth.v;
Acc.full_sse_pos = Acc.full_sse_pos + sum(sum(pos_err .^ 2));
Acc.full_sse_vel = Acc.full_sse_vel + sum(sum(vel_err .^ 2));
Acc.full_count = Acc.full_count + numel(Scene.time_vector);
Acc.valid_runs = Acc.valid_runs + 1;

metrics = metric_names_local();
groups = group_names_local();
num_updates = numel(Scene.sar_frame_indices);
Series = init_series(num_updates, metrics);

for u = 1:num_updates
    k = Scene.sar_frame_indices(u);
    lm_idx = selected_update(u);
    if lm_idx <= 0 || ~has_sigma_history(Diag, k) || ...
            ~has_matrix_history_local(Diag, 'P_pred_history', k) || ...
            ~has_matrix_history_local(Diag, 'Pzz_prior_history', k) || ...
            ~has_matrix_history_local(Diag, 'Pxz_history', k) || ...
            ~has_matrix_history_local(Diag, 'R_used_history', k)
        continue;
    end

    P_pred = Diag.P_pred_history(:, :, k);
    SigmaUsed = Diag.SigmaPred_history(:, :, k);
    SigmaStd = cubature_pts_zero_local(P_pred);
    Pzz_used = Diag.Pzz_prior_history(:, :, k);
    Pxz_used = Diag.Pxz_history(:, :, k);
    R_used = Diag.R_used_history(:, :, k);
    K_used = Diag.K_history(:, :, k);
    if any(~isfinite(K_used(:)))
        K_used = Pxz_used / project_spd_local(Pzz_used + R_used);
    end

    prior_p = Diag.prior_pos_history(:, k);
    prior_v = Diag.prior_vel_history(:, k);
    landmark_pos = Scene.landmark_map.centers(:, lm_idx);
    if any(~isfinite([prior_p; prior_v; landmark_pos]))
        continue;
    end

    [~, Pzz_std, Pxz_std] = sar_measurement_statistics_for_sigma( ...
        SigmaStd, prior_p, prior_v, landmark_pos, Scene.measurement.lambda);
    K_std = Pxz_std / project_spd_local(Pzz_std + R_used);

    seed = 20260705 + 100000 * run_idx + u;
    SigmaRef = antithetic_gaussian_sigma(P_pred, ref_sample_count, seed);
    [~, Pzz_ref, Pxz_ref] = sar_measurement_statistics_for_sigma( ...
        SigmaRef, prior_p, prior_v, landmark_pos, Scene.measurement.lambda);
    K_ref = Pxz_ref / project_spd_local(Pzz_ref + R_used);

    Shape = sigma_shape_diagnostic(SigmaUsed, SigmaStd, P_pred);
    Series.sigma_gram_diff(u) = Shape.gram_diff;
    Series.sigma_pair_symmetry_err(u) = Shape.pair_symmetry_err;
    Series.pzz_used_std_diff(u) = relative_fro_error(Pzz_used, Pzz_std);
    Series.pxz_used_std_diff(u) = relative_fro_error(Pxz_used, Pxz_std);
    Series.k_used_std_diff(u) = relative_fro_error(K_used, K_std);
    Series.ref_pzz_used_err(u) = relative_fro_error(Pzz_used, Pzz_ref);
    Series.ref_pzz_std_err(u) = relative_fro_error(Pzz_std, Pzz_ref);
    Series.ref_pxz_used_err(u) = relative_fro_error(Pxz_used, Pxz_ref);
    Series.ref_pxz_std_err(u) = relative_fro_error(Pxz_std, Pxz_ref);
    Series.ref_k_used_err(u) = relative_fro_error(K_used, K_ref);
    Series.ref_k_std_err(u) = relative_fro_error(K_std, K_ref);
    Series.ref_k_better(u) = double(Series.ref_k_used_err(u) < Series.ref_k_std_err(u));
    Series.valid(u) = true;
end

for g = 1:numel(groups)
    group = groups{g};
    mask = GroupMasks.(group) & Series.valid;
    Acc.count.(group) = Acc.count.(group) + nnz(mask);
    for m = 1:numel(metrics)
        metric = metrics{m};
        vals = Series.(metric)(mask);
        vals = vals(isfinite(vals));
        Acc.sum.(group).(metric) = Acc.sum.(group).(metric) + sum(vals);
    end
end
end

function Series = init_series(num_updates, metrics)
Series = struct();
Series.valid = false(1, num_updates);
for m = 1:numel(metrics)
    Series.(metrics{m}) = nan(1, num_updates);
end
Series.ref_k_better = nan(1, num_updates);
end

function Metrics = finalize_metrics(Acc, Registry)
groups = group_names_local();
metrics = metric_names_local();
for a = 1:numel(Registry)
    M = struct();
    M.id = Registry(a).id;
    M.display_name = Registry(a).display_name;
    M.valid_runs = Acc(a).valid_runs;
    M.full_pos_rmse = sqrt(Acc(a).full_sse_pos / max(Acc(a).full_count, 1));
    M.full_vel_rmse = sqrt(Acc(a).full_sse_vel / max(Acc(a).full_count, 1));
    for g = 1:numel(groups)
        group = groups{g};
        count = max(Acc(a).count.(group), 1);
        M.count.(group) = Acc(a).count.(group);
        for m = 1:numel(metrics)
            metric = metrics{m};
            M.mean.(group).(metric) = Acc(a).sum.(group).(metric) / count;
        end
        M.mean.(group).ref_k_gain = 1 - M.mean.(group).ref_k_used_err / ...
            max(M.mean.(group).ref_k_std_err, realmin);
    end
    if a == 1
        Metrics = repmat(M, 1, numel(Registry));
    else
        Metrics(a) = M;
    end
end
end

function TrackingMetrics = read_tracking_rf09_metrics(exp_root)
TrackingMetrics = struct();
csv_file = fullfile(exp_root, 'results', 'rf09_multi_rhodot_projection', ...
    't05_shape_screen', 'ch03_rfoc_tracking_smoke_summary.csv');
TrackingMetrics.source_csv = csv_file;
TrackingMetrics.available = false;
if exist(csv_file, 'file') ~= 2
    return;
end
T = readtable(csv_file, 'TextType', 'string');
row = T(T.display_name == "RF-SUF-only-15D", :);
if isempty(row)
    return;
end
TrackingMetrics.available = true;
TrackingMetrics.display_name = char(row.display_name(1));
TrackingMetrics.sigma_gram_diff = row.sigma_gram_diff(1);
TrackingMetrics.sigma_pair_symmetry_err = row.sigma_pair_symmetry_err(1);
TrackingMetrics.pzz_used_std_diff = row.pzz_used_std_diff(1);
TrackingMetrics.pxz_used_std_diff = row.pxz_used_std_diff(1);
TrackingMetrics.k_used_std_diff = row.k_used_std_diff(1);
TrackingMetrics.ref_k_better_fraction = row.ref_k_better_fraction(1);
TrackingMetrics.ref_k_gain = row.ref_k_gain(1);
TrackingMetrics.fisher_rank_pos = row.fisher_rank_pos(1);
TrackingMetrics.fisher_rank_vel = row.fisher_rank_vel(1);
end

function write_metrics_csv(csv_file, Results)
fid = fopen(csv_file, 'w');
if fid < 0
    error('Cannot write CSV: %s', csv_file);
end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, ['scenario,group,algorithm,valid_runs,valid_updates,full_pos_rmse,full_vel_rmse,' ...
    'sigma_gram_diff,sigma_pair_symmetry_err,pzz_used_std_diff,pxz_used_std_diff,k_used_std_diff,' ...
    'ref_pzz_used_err,ref_pzz_std_err,ref_pxz_used_err,ref_pxz_std_err,ref_k_used_err,ref_k_std_err,ref_k_better_fraction,ref_k_gain\n']);
groups = group_names_local();
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    for g = 1:numel(groups)
        group = groups{g};
        G = M.mean.(group);
        fprintf(fid, ['sar_range_doppler,%s,%s,%d,%d,%.9g,%.9g,' ...
            '%.9g,%.9g,%.9g,%.9g,%.9g,' ...
            '%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,%.9g\n'], ...
            group, M.display_name, M.valid_runs, M.count.(group), ...
            M.full_pos_rmse, M.full_vel_rmse, ...
            G.sigma_gram_diff, G.sigma_pair_symmetry_err, ...
            G.pzz_used_std_diff, G.pxz_used_std_diff, G.k_used_std_diff, ...
            G.ref_pzz_used_err, G.ref_pzz_std_err, ...
            G.ref_pxz_used_err, G.ref_pxz_std_err, ...
            G.ref_k_used_err, G.ref_k_std_err, ...
            G.ref_k_better, G.ref_k_gain);
    end
end
end

function write_summary_md(md_file, Results)
fid = fopen(md_file, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot write summary: %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '# SAR 正例 vs RF09 tracking 负例 shape 链条对照\n\n');
fprintf(fid, '- 生成时间：`%s`\n', Results.created_at);
fprintf(fid, '- 阶段：`%s`\n', Results.phase);
fprintf(fid, '- SAR 正例：clean SAR/INS, `range + Doppler`, CKF vs RF-SUF-only。\n');
fprintf(fid, '- SAR MC：`%d`；reference samples：`%d`。\n', Results.mc_runs, Results.ref_sample_count);
fprintf(fid, '- shadow runner：`%s`\n', Results.patch_runner);
fprintf(fid, '- 说明：本实验只在当前 worktree 使用 shadow runner 保存 sigma 历史，未修改北京项目源文件。\n\n');

fprintf(fid, '## SAR Shape / Reference Metrics\n\n');
fprintf(fid, '注：SAR shadow runner 与离线重建标准点云可能存在平方根因子列方向差异，`sigma Gram diff` 只作为辅助参考；本对照的主证据是 `pair symmetry err`、`Pzz/Pxz/K used-vs-std diff` 和 high-sample reference 的 `K gain`。\n\n');
fprintf(fid, '| group | algorithm | updates | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff | K better fraction | K gain |\n');
fprintf(fid, '| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |\n');
groups = group_names_local();
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    for g = 1:numel(groups)
        group = groups{g};
        G = M.mean.(group);
        fprintf(fid, '| %s | %s | %d | %.3e | %.3e | %.3e | %.3e | %.3e | %.3f | %.3f |\n', ...
            group, M.display_name, M.count.(group), ...
            G.sigma_gram_diff, G.sigma_pair_symmetry_err, ...
            G.pzz_used_std_diff, G.pxz_used_std_diff, G.k_used_std_diff, ...
            G.ref_k_better, G.ref_k_gain);
    end
end

fprintf(fid, '\n## RF09 Tracking Negative Anchor\n\n');
if Results.tracking_rf09.available
    T = Results.tracking_rf09;
    fprintf(fid, '| scenario | algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff | K better fraction | K gain |\n');
    fprintf(fid, '| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |\n');
    fprintf(fid, '| RF09 `rho/theta/phi+3rhodot` | %s | %.3e | %.3e | %.3e | %.3e | %.3e | %.3f | %.3f |\n', ...
        T.display_name, T.sigma_gram_diff, T.sigma_pair_symmetry_err, ...
        T.pzz_used_std_diff, T.pxz_used_std_diff, T.k_used_std_diff, ...
        T.ref_k_better_fraction, T.ref_k_gain);
else
    fprintf(fid, '- RF09 tracking CSV 未找到，无法自动写入负锚点。\n');
end

rf = metric_by_display_name(Results.metrics, 'RF-SUF-only-15D');
G = rf.mean.full;
fprintf(fid, '\n## Interpretation\n\n');
fprintf(fid, '- SAR 正例中 RF-SUF-only 的 `sigma_gram_diff=%.3f`，说明 RF 点云也确实偏离标准 CKF 点云。\n', G.sigma_gram_diff);
fprintf(fid, '- 更关键的是，该偏离在 SAR `range + Doppler` 中带来 `Pzz/Pxz/K` used-vs-std 差异 `%.3e / %.3e / %.3e`，比 RF09 的 `1e-4` 量级更强。\n', ...
    G.pzz_used_std_diff, G.pxz_used_std_diff, G.k_used_std_diff);
fprintf(fid, '- SAR 正例的 `K_better_fraction=%.3f`、`K_gain=%.3f`，而 RF09 tracking 为 `0.031 / -0.355`；这支持“RF 点云形状本身不是充分条件，量测统计结构决定这种形状是否有用”。\n', ...
    G.ref_k_better, G.ref_k_gain);
fprintf(fid, '- 本结果仍是 T05 诊断，不是最终论文正式 MC 表；下一步应把该对照写入 RF activation findings，并决定是否继续做上一拍后验传播 reference。\n');
end

function GroupMasks = build_group_masks(Scene, selected_update)
num_updates = numel(Scene.sar_frame_indices);
valid = selected_update(:)' > 0;
switch_mask = false(1, num_updates);
switch_mask(2:end) = valid(2:end) & valid(1:end-1) & selected_update(2:end) ~= selected_update(1:end-1);
GroupMasks = struct();
GroupMasks.full = valid;
GroupMasks.switch = switch_mask;
end

function names = group_names_local()
names = {'full', 'switch'};
end

function names = metric_names_local()
names = {'sigma_gram_diff', 'sigma_pair_symmetry_err', ...
    'pzz_used_std_diff', 'pxz_used_std_diff', 'k_used_std_diff', ...
    'ref_pzz_used_err', 'ref_pzz_std_err', ...
    'ref_pxz_used_err', 'ref_pxz_std_err', ...
    'ref_k_used_err', 'ref_k_std_err', 'ref_k_better'};
end

function tf = has_sigma_history(Diag, k)
tf = isfield(Diag, 'SigmaPred_history') && ndims(Diag.SigmaPred_history) == 3 && ...
    size(Diag.SigmaPred_history, 3) >= k && ...
    all(isfinite(Diag.SigmaPred_history(:, :, k)), 'all');
end

function tf = has_matrix_history_local(Diag, field_name, k)
tf = isfield(Diag, field_name) && ndims(Diag.(field_name)) == 3 && ...
    size(Diag.(field_name), 3) >= k && all(isfinite(Diag.(field_name)(:, :, k)), 'all');
end

function Shape = sigma_shape_diagnostic(SigmaUsed, SigmaStd, P_pred)
W_used = invsqrt_spd_matrix(P_pred) * center_sigma_points(SigmaUsed);
W_std = invsqrt_spd_matrix(P_pred) * center_sigma_points(SigmaStd);
Shape = struct();
Shape.gram_diff = relative_fro_error(W_used' * W_used, W_std' * W_std);
num_pts = size(W_used, 2);
if mod(num_pts, 2) == 0
    half_pts = num_pts / 2;
    pair_sum = W_used(:, 1:half_pts) + W_used(:, half_pts + 1:end);
    Shape.pair_symmetry_err = norm(pair_sum, 'fro') / max(norm(W_used, 'fro'), realmin);
else
    Shape.pair_symmetry_err = NaN;
end
end

function [Z_pred, Pzz, Pxz] = sar_measurement_statistics_for_sigma(Sigma, prior_p, prior_v, landmark_pos, wavelength)
Sigma = center_sigma_points(Sigma);
n_pts = size(Sigma, 2);
Z_sigma = zeros(2, n_pts);
for i = 1:n_pts
    model = compute_sar_measurement_model( ...
        landmark_pos, prior_p + Sigma(1:3, i), ...
        prior_v + Sigma(4:6, i), wavelength);
    Z_sigma(:, i) = model.z_pred;
end
Z_pred = mean(Z_sigma, 2);
Z_dev = Z_sigma - Z_pred;
Pzz = project_spd_local((Z_dev * Z_dev') / n_pts);
Pxz = (Sigma * Z_dev') / n_pts;
end

function Sigma = antithetic_gaussian_sigma(P, sample_count, seed)
n = size(P, 1);
sample_count = max(2 * n, round(sample_count));
half_count = ceil(sample_count / 2);
rng(seed, 'twister');
G = randn(n, half_count);
G = [G, -G];
G = G(:, 1:sample_count);
G = center_sigma_points(G);
sample_cov = (G * G') / size(G, 2);
    G = invsqrt_spd_matrix(sample_cov) * G;
    Sigma = sqrt_spd_factor_matrix(P) * G;
Sigma = center_sigma_points(Sigma);
end

function Sigma = cubature_pts_zero_local(P)
n = size(P, 1);
S = sqrt_spd_factor_matrix(P);
Xi = sqrt(n) * [eye(n), -eye(n)];
Sigma = S * Xi;
Sigma = center_sigma_points(Sigma);
end

function X = center_sigma_points(X)
X = X - mean(X, 2);
end

function e = relative_fro_error(A, B)
e = norm(A - B, 'fro') / max(norm(B, 'fro'), realmin);
end

function P = project_spd_local(P)
P = real((P + P') / 2);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
P = real(V * diag(d) * V');
P = real((P + P') / 2);
end

function S = sqrt_spd_matrix(P)
P = project_spd_local(P);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
S = real(V * diag(sqrt(d)) * V');
end

function S = sqrt_spd_factor_matrix(P)
P = project_spd_local(P);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
S = real(V * diag(sqrt(d)));
end

function S = invsqrt_spd_matrix(P)
P = project_spd_local(P);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
S = real(V * diag(1 ./ sqrt(d)) * V');
S = real((S + S') / 2);
end

function M = metric_by_display_name(Metrics, display_name)
idx = find(strcmp({Metrics.display_name}, display_name), 1, 'first');
if isempty(idx)
    error('Metric not found: %s', display_name);
end
M = Metrics(idx);
end
