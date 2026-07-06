function Results = run_sar_rf_oc_denominator_ablation(mc_runs)
% RUN_SAR_RF_OC_DENOMINATOR_ABLATION Compare posterior reconstruction denominators.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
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

Registry = build_denominator_registry();
num_alg = numel(Registry);
FirstScene = generate_zhu_ins_scene(Config, 1);
Acc = init_accumulators(num_alg, FirstScene.N);

fprintf('SAR RF OC denominator ablation: %d filters, %d MC runs.\n', num_alg, mc_runs);
for run_idx = 1:mc_runs
    Scene = generate_zhu_ins_scene(Config, run_idx);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    for a = 1:num_alg
        FilterCfg = build_filter_cfg_15d(Config, Registry(a), LandmarkHistory.full);
        [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg);
        if ok
            Acc(a) = add_run_metrics(Acc(a), RunMetrics);
        else
            Acc(a) = add_failure(Acc(a), run_idx, Failure);
        end
    end
    fprintf('SAR RF OC denominator ablation: MC run %d/%d finished.\n', run_idx, mc_runs);
end

Metrics = finalize_metrics(Acc, Registry, mc_runs);
Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.experiment_name = 'sar_rf_oc_denominator_ablation';
Results.config = Config;
Results.mc_runs = mc_runs;
Results.registry = Registry;
Results.metrics = Metrics;
Results.time_vector = FirstScene.time_vector;
Results.note = ['Ablates RF-OC posterior reconstruction denominator: ', ...
    'theory split A^- = P_{k|k-1}-Q_d versus sample covariance cov(Xi_dyn).'];

mat_file = fullfile(results_latest_dir, 'sar_rf_oc_denominator_ablation.mat');
plot_file = fullfile(results_latest_dir, 'sar_rf_oc_denominator_ablation_full_rmse.png');
summary_file = fullfile(results_latest_dir, 'sar_rf_oc_denominator_ablation.md');
save(mat_file, 'Results');
write_full_rmse_plot(plot_file, Results);
write_summary(summary_file, Results, '');
[exp_dir, exp_name] = archive_experiment(Results, mat_file, plot_file, summary_file, artifacts_dir);
write_summary(summary_file, Results, exp_name);
copyfile(summary_file, fullfile(exp_dir, 'sar_rf_oc_denominator_ablation.md'));
append_experiment_log(fullfile(history_dir, 'experiment_log.md'), Results, exp_name);

Results.output_files = struct();
Results.output_files.mat = mat_file;
Results.output_files.full_rmse_plot = plot_file;
Results.output_files.summary = summary_file;
Results.output_files.experiment_dir = exp_dir;
save(mat_file, 'Results');
save(fullfile(exp_dir, 'sar_rf_oc_denominator_ablation_results.mat'), 'Results');
fprintf('SAR RF OC denominator ablation finished. Summary: %s\n', summary_file);
end

function Registry = build_denominator_registry()
All = get_candidate_filter_registry_15d();
ckf = All(strcmp({All.id}, 'ckf_15d'));
rf = All(strcmp({All.id}, 'rckf_rfoc_15d'));
if isempty(ckf) || isempty(rf)
    error('Required CKF or RCKF registry entries were not found.');
end

rf_theory = rf;
rf_theory.id = 'rf_veloc_theory_den_15d';
rf_theory.display_name = 'RF-VelOC-theoryDen-15D';
rf_theory.execution_key = 'rf_veloc_theory_den';
rf_theory.port_note = 'RF-SUF+VelOC with posterior reconstruction denominator P_pred-Qd.';
rf_theory.required_baseline = false;
rf_theory.overrides = veloc_overrides('theory_split');

rf_sample = rf;
rf_sample.id = 'rf_veloc_sample_den_15d';
rf_sample.display_name = 'RF-VelOC-sampleDen-15D';
rf_sample.execution_key = 'rf_veloc_sample_den';
rf_sample.port_note = 'RF-SUF+VelOC with posterior reconstruction denominator cov(Xi_dyn).';
rf_sample.required_baseline = false;
rf_sample.overrides = veloc_overrides('sample_cov');

Registry = [ckf, rf_theory, rf_sample];
end

function overrides = veloc_overrides(denominator_mode)
overrides = struct();
overrides.rocrckf = struct();
overrides.rocrckf.force_resampling_free = true;
overrides.rocrckf.force_observability_constraint = true;
overrides.rocrckf.force_vb_outlier = false;
overrides.rocrckf.eq23_covariance_split = true;
overrides.rocrckf.post_reconstruct_denominator_mode = denominator_mode;
overrides.rocrckf.radar_nominal_scale = 1.0;
overrides.rocrckf.geom_scale = 1.0;
overrides.rocrckf.nominal_scale = 1.0;
overrides.rocrckf.obs_weight_mode = 'fixed';
overrides.rocrckf.obs_weights = [zeros(3, 1); ones(3, 1); zeros(9, 1)];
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
template.rf_predict_fallback_count = 0;
template.rf_predict_resampled_count = 0;
template.rf_predict_frame_count = 0;
template.rf_post_cov_relerr_max = 0;
template.failure_messages = cell(0, 1);
Acc = repmat(template, 1, num_alg);
end

function [ok, RunMetrics, Failure] = run_one_filter(Scene, FilterCfg)
RunMetrics = struct();
Failure = struct('reason', '', 'detail', '');
ok = false;
try
    [Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg);
    validate_estimates(Estimates, Scene);

    pos_err = Estimates.pos - Scene.truth.p;
    vel_err = Estimates.vel - Scene.truth.v;
    RunMetrics.time_sse_pos = sum(pos_err .^ 2, 1);
    RunMetrics.time_sse_vel = sum(vel_err .^ 2, 1);
    RunMetrics.time_count = ones(1, Scene.N);
    RunMetrics.full_sse_pos = sum(RunMetrics.time_sse_pos);
    RunMetrics.full_sse_vel = sum(RunMetrics.time_sse_vel);
    RunMetrics.full_count = Scene.N;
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
if ~isequal(size(Estimates.pos), size(Scene.truth.p)) || ...
        ~isequal(size(Estimates.vel), size(Scene.truth.v))
    error('Estimate and truth history sizes do not match.');
end
if any(~isfinite(Estimates.pos(:))) || any(~isfinite(Estimates.vel(:)))
    error('Estimate contains non-finite values.');
end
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

function Acc = add_run_metrics(Acc, RunMetrics)
Acc.valid_runs = Acc.valid_runs + 1;
Acc.full_sse_pos = Acc.full_sse_pos + RunMetrics.full_sse_pos;
Acc.full_sse_vel = Acc.full_sse_vel + RunMetrics.full_sse_vel;
Acc.full_count = Acc.full_count + RunMetrics.full_count;
Acc.time_sse_pos = Acc.time_sse_pos + RunMetrics.time_sse_pos;
Acc.time_sse_vel = Acc.time_sse_vel + RunMetrics.time_sse_vel;
Acc.time_count = Acc.time_count + RunMetrics.time_count;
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
template.rf_predict_fallback_count_mean = nan;
template.rf_predict_resampled_count_mean = nan;
template.rf_predict_fallback_fraction = nan;
template.rf_post_cov_relerr_max = nan;
template.failure_messages = cell(0, 1);
Metrics = repmat(template, 1, numel(Registry));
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
    plot(t, Results.metrics(i).time_pos_rmse(:), 'LineWidth', 1.5, 'Color', colors(i, :));
end
ylabel('Position RMSE / m');
title('SAR RF-OC posterior denominator ablation: position RMSE over time');
legend(names, 'Location', 'northeast', 'Interpreter', 'none');
grid on;
hold off;

subplot(2, 1, 2);
hold on;
for i = 1:numel(Results.metrics)
    plot(t, Results.metrics(i).time_vel_rmse(:), 'LineWidth', 1.5, 'Color', colors(i, :));
end
xlabel('Time / s');
ylabel('Velocity RMSE / m/s');
title('SAR RF-OC posterior denominator ablation: velocity RMSE over time');
legend(names, 'Location', 'northeast', 'Interpreter', 'none');
grid on;
hold off;

exportgraphics(fig, plot_file, 'Resolution', 180);
close(fig);
end

function write_summary(summary_file, Results, exp_name)
fid = fopen(summary_file, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot open summary file: %s', summary_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SAR RF-OC 后验重构分母消融\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- 蒙特卡洛次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列，无 VB。\n');
fprintf(fid, '- 消融变量：后验点云重构白化参考协方差。\n');
fprintf(fid, '- 理论分母：`A^- = P_{k|k-1} - Q_d`。\n');
fprintf(fid, '- 样本分母：`A^- = cov(Xi_dyn)`。\n');
if ~isempty(exp_name)
    fprintf(fid, '- 归档编号：[%s](../../experiment_history/artifacts/%s)\n', exp_name, exp_name);
end

fprintf(fid, '\n## 全程 RMSE\n\n');
fprintf(fid, '| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) | fallback均值 | 重采样均值 | 后验协方差误差max |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %s | %.6f | %.6f | %.3g | %.3g | %.6g |\n', ...
        M.display_name, M.status, M.whole_pos_rmse, M.whole_vel_rmse, ...
        M.rf_predict_fallback_count_mean, M.rf_predict_resampled_count_mean, ...
        M.rf_post_cov_relerr_max);
end

theory = metric_by_name(Results, 'RF-VelOC-theoryDen-15D');
sample = metric_by_name(Results, 'RF-VelOC-sampleDen-15D');
ckf = metric_by_name(Results, 'CKF-15D');
fprintf(fid, '\n## 结论\n\n');
fprintf(fid, '- 理论分母相对 CKF：位置 %.3f%%，速度 %.3f%%。\n', ...
    gain_pct(ckf.whole_pos_rmse, theory.whole_pos_rmse), ...
    gain_pct(ckf.whole_vel_rmse, theory.whole_vel_rmse));
fprintf(fid, '- 样本分母相对 CKF：位置 %.3f%%，速度 %.3f%%。\n', ...
    gain_pct(ckf.whole_pos_rmse, sample.whole_pos_rmse), ...
    gain_pct(ckf.whole_vel_rmse, sample.whole_vel_rmse));
fprintf(fid, '- 样本分母相对理论分母：位置 %.3f%%，速度 %.3f%%。\n', ...
    gain_pct(theory.whole_pos_rmse, sample.whole_pos_rmse), ...
    gain_pct(theory.whole_vel_rmse, sample.whole_vel_rmse));
if abs(sample.whole_pos_rmse - theory.whole_pos_rmse) < 1e-12 && ...
        abs(sample.whole_vel_rmse - theory.whole_vel_rmse) < 1e-12
    fprintf(fid, '- 理论分母与样本分母在本轮全程 RMSE 上完全一致，说明当前实现下二者没有可观测差异，暂时没有替换默认论文式分母的必要。\n');
elseif sample.whole_pos_rmse < theory.whole_pos_rmse && sample.whole_vel_rmse < theory.whole_vel_rmse
    fprintf(fid, '- 样本协方差白化在位置和速度上均优于理论分母。\n');
elseif sample.whole_pos_rmse < theory.whole_pos_rmse
    fprintf(fid, '- 样本协方差白化主要改善位置，但速度不优于理论分母。\n');
elseif sample.whole_vel_rmse < theory.whole_vel_rmse
    fprintf(fid, '- 样本协方差白化主要改善速度，但位置不优于理论分母。\n');
else
    fprintf(fid, '- 样本协方差白化没有优于理论分母，当前场景更支持论文式理论协方差锚定。\n');
end

fprintf(fid, '\n## 图\n\n');
fprintf(fid, '- [sar_rf_oc_denominator_ablation_full_rmse.png](sar_rf_oc_denominator_ablation_full_rmse.png)：按时间步统计的位置/速度 RMSE 曲线。\n');
end

function [exp_dir, exp_name] = archive_experiment(Results, mat_file, plot_file, summary_file, artifacts_dir)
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
copyfile(mat_file, fullfile(exp_dir, 'sar_rf_oc_denominator_ablation.mat'));
copyfile(plot_file, fullfile(exp_dir, 'sar_rf_oc_denominator_ablation_full_rmse.png'));
copyfile(summary_file, fullfile(exp_dir, 'sar_rf_oc_denominator_ablation.md'));
save(fullfile(exp_dir, 'sar_rf_oc_denominator_ablation_results.mat'), 'Results');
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

theory = metric_by_name(Results, 'RF-VelOC-theoryDen-15D');
sample = metric_by_name(Results, 'RF-VelOC-sampleDen-15D');

fprintf(fid, '## %s：SAR RF-OC 后验重构分母消融\n\n', exp_name);
fprintf(fid, '- 实验目的：验证后验重构白化参考使用论文式 `P_{k|k-1}-Q_d`，还是使用动态点云样本协方差 `cov(Xi_dyn)` 更合适。\n');
fprintf(fid, '- 改动内容：新增 `post_reconstruct_denominator_mode`，比较 CKF、RF+VelOC-theoryDen、RF+VelOC-sampleDen 三组，均关闭 VB。\n');
fprintf(fid, '- 结果归档：[%s](artifacts/%s)，摘要为 [sar_rf_oc_denominator_ablation.md](artifacts/%s/sar_rf_oc_denominator_ablation.md)。\n', ...
    exp_name, exp_name, exp_name);
fprintf(fid, '  - 全程时序 RMSE 图：[sar_rf_oc_denominator_ablation_full_rmse.png](artifacts/%s/sar_rf_oc_denominator_ablation_full_rmse.png)\n', exp_name);
fprintf(fid, '- 结论：样本分母相对理论分母，全程位置 %.3f%%、全程速度 %.3f%%。\n', ...
    gain_pct(theory.whole_pos_rmse, sample.whole_pos_rmse), ...
    gain_pct(theory.whole_vel_rmse, sample.whole_vel_rmse));
if abs(sample.whole_pos_rmse - theory.whole_pos_rmse) < 1e-12 && ...
        abs(sample.whole_vel_rmse - theory.whole_vel_rmse) < 1e-12
    fprintf(fid, '- 对推理链的影响：两种分母在当前实现下输出完全一致，说明 `cov(Xi_dyn)` 与 `P_{k|k-1}-Q_d` 没有形成实际差异；默认保留论文式分母即可。\n');
elseif sample.whole_pos_rmse < theory.whole_pos_rmse && sample.whole_vel_rmse < theory.whole_vel_rmse
    fprintf(fid, '- 对推理链的影响：本轮支持点云自洽白化，后续可考虑替换默认后验重构分母或继续做不同 OC 权重下的复核。\n');
elseif sample.whole_pos_rmse < theory.whole_pos_rmse || sample.whole_vel_rmse < theory.whole_vel_rmse
    fprintf(fid, '- 对推理链的影响：样本分母只在部分指标上占优，说明点云自洽和理论协方差锚定存在位置/速度权衡。\n');
else
    fprintf(fid, '- 对推理链的影响：本轮更支持论文式理论协方差锚定，点云样本协方差不宜直接替换默认分母。\n');
end
fprintf(fid, '- 建议下一步：若差异明显，再在 RF-only、GeomOC 或不同 `obs_weights` 下复核该分母选择。\n\n');
end

function M = metric_by_name(Results, display_name)
idx = find(strcmp({Results.metrics.display_name}, display_name), 1);
if isempty(idx)
    error('Metric not found: %s', display_name);
end
M = Results.metrics(idx);
end

function g = gain_pct(base_val, test_val)
g = 100 * (base_val - test_val) / base_val;
end

function ensure_dir(path_name)
if exist(path_name, 'dir') ~= 7
    mkdir(path_name);
end
end
