function Results = run_src_three_sigma_skip_gate_diagnostic(mc_runs)
% RUN_SRC_THREE_SIGMA_SKIP_GATE_DIAGNOSTIC Compare hard 3-sigma rejection with credGate.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
filter_ids = {'ckf_15d', 'ckf_3sigma_skip_15d', 'huber_ckf_15d', 'rocrckf_credgate_15d'};
Registry = select_registry(filter_ids);
Scenarios = default_three_sigma_scenarios();

ScenarioResults = repmat(struct(), 1, numel(Scenarios));
for s = 1:numel(Scenarios)
    Scenario = Scenarios(s);
    scene_opts = Scenario.opts;
    scene_opts.use_loaded_map = true;
    scene_opts.num_load = 50;

    reference_scene = build_src_scene_15d(1, scene_opts);
    scene_opts.loaded_landmarks = reference_scene.landmark_map.centers;
    scene_opts.loaded_landmark_selection = reference_scene.landmark_map.selection;
    reference_scene = build_src_scene_15d(1, scene_opts);

    fprintf('\n[%s] %s (%d MC runs)\n', Scenario.id, Scenario.description, mc_runs);
    Metrics = run_scenario_mc(mc_runs, scene_opts, Registry, reference_scene);

    ScenarioResults(s).id = Scenario.id;
    ScenarioResults(s).description = Scenario.description;
    ScenarioResults(s).mean_shift = Scenario.mean_shift;
    ScenarioResults(s).metrics = Metrics;
    ScenarioResults(s).phase_masks_full = reference_scene.measurement.phase_masks_full;
    ScenarioResults(s).time_vector = reference_scene.time_vector;
end

Results = struct();
Results.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Results.mc_runs = mc_runs;
Results.filter_ids = filter_ids;
Results.registry = Registry;
Results.scenarios = ScenarioResults;
Results.output_files = struct( ...
    'mat', fullfile(script_dir, 'src_three_sigma_skip_gate_results.mat'), ...
    'png', fullfile(script_dir, 'src_three_sigma_skip_gate_diagnostic.png'), ...
    'md', fullfile(script_dir, 'src_three_sigma_skip_gate_summary.md'));

save(Results.output_files.mat, 'Results');
plot_three_sigma_summary(Results, Results.output_files.png);
write_three_sigma_summary(Results, Results.output_files.md);

fprintf('\nSaved: %s\n', Results.output_files.mat);
fprintf('Saved: %s\n', Results.output_files.png);
fprintf('Saved: %s\n', Results.output_files.md);
end

function Scenarios = default_three_sigma_scenarios()
base = struct('measurement_scenario', 'outlier_only', ...
    'outlier_model', 'mean_shift', ...
    'outlier_sigma_scale', 1.0);
Scenarios = repmat(struct('id', '', 'description', '', 'opts', struct(), 'mean_shift', []), 1, 4);

Scenarios(1).id = 'clean';
Scenarios(1).description = 'clean reference';
Scenarios(1).mean_shift = [0; 0];
Scenarios(1).opts = struct('measurement_scenario', 'clean', ...
    'outlier_model', 'variance_burst', ...
    'outlier_sigma_scale', 1.0, ...
    'outlier_mean_shift', [0; 0]);

Scenarios(2).id = 'groupA_doppler';
Scenarios(2).description = 'Group A Doppler-dominant wrong-match proxy, [200;4500]';
Scenarios(2).mean_shift = [200; 4500];
Scenarios(2).opts = merge_structs(base, struct('outlier_mean_shift', Scenarios(2).mean_shift));

Scenarios(3).id = 'groupB_range';
Scenarios(3).description = 'Group B range-dominant wrong-match proxy, [1000;300]';
Scenarios(3).mean_shift = [1000; 300];
Scenarios(3).opts = merge_structs(base, struct('outlier_mean_shift', Scenarios(3).mean_shift));

Scenarios(4).id = 'groupC_both';
Scenarios(4).description = 'Group C dual-channel wrong-match proxy, [1000;4500]';
Scenarios(4).mean_shift = [1000; 4500];
Scenarios(4).opts = merge_structs(base, struct('outlier_mean_shift', Scenarios(4).mean_shift));
end

function Metrics = run_scenario_mc(mc_runs, scene_opts, Registry, reference_scene)
N = reference_scene.N;
phase_masks = reference_scene.measurement.phase_masks_full;
num_filters = numel(Registry);
Acc = repmat(acc_template(N), 1, num_filters);

for run_idx = 1:mc_runs
    Scene = build_src_scene_15d(run_idx, scene_opts);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    fprintf('  MC run %d/%d\n', run_idx, mc_runs);
    for i = 1:num_filters
        FilterDef = Registry(i);
        FilterCfg = build_src_filter_cfg_15d(FilterDef, LandmarkHistory.full);
        try
            [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
            pos_err = Estimates.pos - Scene.truth.p;
            vel_err = Estimates.vel - Scene.truth.v;
            pos_norm_sq = sum(pos_err.^2, 1);
            vel_norm_sq = sum(vel_err.^2, 1);

            Acc(i).valid_runs = Acc(i).valid_runs + 1;
            Acc(i).sse_pos_curve = Acc(i).sse_pos_curve + pos_norm_sq;
            Acc(i).sse_vel_curve = Acc(i).sse_vel_curve + vel_norm_sq;
            Acc(i) = accumulate_gate_stats(Acc(i), Diag, phase_masks);
        catch ME
            Acc(i).failed_runs = Acc(i).failed_runs + 1;
            if numel(Acc(i).failure_messages) < 5
                Acc(i).failure_messages{end + 1} = sprintf('run %d: %s', run_idx, ME.message); %#ok<AGROW>
            end
            fprintf('    %s failed on run %d: %s\n', FilterDef.display_name, run_idx, ME.message);
        end
    end
end

Metrics = finalize_metrics(Registry, Acc, mc_runs, phase_masks);
end

function Acc = accumulate_gate_stats(Acc, Diag, phase_masks)
phase_names = {'clean', 'outlier', 'recovery'};
if isfield(Diag, 'r_gate_active_history')
    gate = double(Diag.r_gate_active_history(:)');
else
    gate = zeros(size(Acc.sse_pos_curve));
end
for p = 1:numel(phase_names)
    mask = get_phase_mask(phase_masks, phase_names{p}, numel(gate));
    finite_mask = mask & isfinite(gate);
    Acc.gate_sum(p) = Acc.gate_sum(p) + sum(gate(finite_mask));
    Acc.gate_count(p) = Acc.gate_count(p) + nnz(finite_mask);
end
end

function Metrics = finalize_metrics(Registry, Acc, mc_runs, phase_masks)
phase_names = {'clean', 'outlier', 'recovery'};
Metrics = repmat(struct(), 1, numel(Registry));
for i = 1:numel(Registry)
    valid = Acc(i).valid_runs;
    Metrics(i).id = Registry(i).id;
    Metrics(i).display_name = Registry(i).display_name;
    Metrics(i).valid_runs = valid;
    Metrics(i).failed_runs = Acc(i).failed_runs;
    Metrics(i).failure_messages = Acc(i).failure_messages;
    if valid == 0
        Metrics(i).whole_pos_rmse = NaN;
        Metrics(i).whole_vel_rmse = NaN;
        Metrics(i).final_pos_rmse = NaN;
        Metrics(i).final_vel_rmse = NaN;
        Metrics(i).phase = empty_phase_metrics(phase_names);
        continue;
    end
    pos_curve = Acc(i).sse_pos_curve / valid;
    vel_curve = Acc(i).sse_vel_curve / valid;
    Metrics(i).whole_pos_rmse = sqrt(mean(pos_curve));
    Metrics(i).whole_vel_rmse = sqrt(mean(vel_curve));
    Metrics(i).final_pos_rmse = sqrt(pos_curve(end));
    Metrics(i).final_vel_rmse = sqrt(vel_curve(end));
    Metrics(i).phase = empty_phase_metrics(phase_names);
    for p = 1:numel(phase_names)
        mask = get_phase_mask(phase_masks, phase_names{p}, numel(pos_curve));
        Metrics(i).phase.(phase_names{p}).pos_rmse = phase_rmse(pos_curve, mask);
        Metrics(i).phase.(phase_names{p}).vel_rmse = phase_rmse(vel_curve, mask);
        if Acc(i).gate_count(p) > 0
            Metrics(i).phase.(phase_names{p}).gate_rate = Acc(i).gate_sum(p) / Acc(i).gate_count(p);
        else
            Metrics(i).phase.(phase_names{p}).gate_rate = NaN;
        end
    end
    Metrics(i).mc_runs = mc_runs;
end
end

function value = phase_rmse(mean_sq_curve, mask)
if ~any(mask)
    value = NaN;
else
    value = sqrt(mean(mean_sq_curve(mask)));
end
end

function Phase = empty_phase_metrics(phase_names)
for p = 1:numel(phase_names)
    Phase.(phase_names{p}) = struct('pos_rmse', NaN, 'vel_rmse', NaN, 'gate_rate', NaN);
end
end

function mask = get_phase_mask(phase_masks, field_name, n)
if isfield(phase_masks, field_name)
    mask = logical(phase_masks.(field_name));
else
    mask = false(1, n);
end
mask = mask(:)';
if numel(mask) ~= n
    mask = false(1, n);
end
end

function Acc = acc_template(N)
Acc = struct();
Acc.valid_runs = 0;
Acc.failed_runs = 0;
Acc.failure_messages = {};
Acc.sse_pos_curve = zeros(1, N);
Acc.sse_vel_curve = zeros(1, N);
Acc.gate_sum = zeros(1, 3);
Acc.gate_count = zeros(1, 3);
end

function Registry = select_registry(filter_ids)
All = get_src_filter_registry_15d();
ids = {All.id};
Registry = repmat(All(1), 0, 1);
for i = 1:numel(filter_ids)
    idx = find(strcmp(ids, filter_ids{i}), 1);
    if isempty(idx)
        error('run_src_three_sigma_skip_gate_diagnostic:MissingFilter', ...
            'Requested filter id not found: %s', filter_ids{i});
    end
    Registry(end + 1) = All(idx); %#ok<AGROW>
end
end

function plot_three_sigma_summary(Results, png_file)
scenario_ids = {Results.scenarios.id};
use_idx = find(~strcmp(scenario_ids, 'clean'));
filter_names = {Results.registry.display_name};
outlier_pos = nan(numel(use_idx), numel(filter_names));
recovery_pos = nan(numel(use_idx), numel(filter_names));
for si = 1:numel(use_idx)
    Metrics = Results.scenarios(use_idx(si)).metrics;
    for fi = 1:numel(Metrics)
        outlier_pos(si, fi) = Metrics(fi).phase.outlier.pos_rmse;
        recovery_pos(si, fi) = Metrics(fi).phase.recovery.pos_rmse;
    end
end

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1100, 520]);
tiledlayout(fig, 1, 2, 'Padding', 'compact', 'TileSpacing', 'compact');
nexttile;
bar(outlier_pos);
title('Outlier position RMSE');
ylabel('m');
set(gca, 'XTickLabel', scenario_ids(use_idx), 'XTickLabelRotation', 20);
grid on;
legend(filter_names, 'Location', 'northoutside', 'Interpreter', 'none');

nexttile;
bar(recovery_pos);
title('Recovery position RMSE');
ylabel('m');
set(gca, 'XTickLabel', scenario_ids(use_idx), 'XTickLabelRotation', 20);
grid on;
legend(filter_names, 'Location', 'northoutside', 'Interpreter', 'none');

exportgraphics(fig, png_file, 'Resolution', 180);
close(fig);
end

function write_three_sigma_summary(Results, md_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('run_src_three_sigma_skip_gate_diagnostic:OpenFailed', ...
        'Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC 三 sigma 硬门控跳过更新诊断\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- Monte Carlo：%d 次。\n', Results.mc_runs);
fprintf(fid, '- 门控定义：`CKF-3SigmaSkip-15D` 在 SAR 更新时计算 `sqrt(NIS)`；若 `sqrt(NIS) > 3`，直接跳过该次 SAR 更新，只保留预测。\n');
fprintf(fid, '- 对比算法：`CKF-15D`、`CKF-3SigmaSkip-15D`、`Huber-CKF-15D`、`ROCRCKF-credGate-15D`。\n');
fprintf(fid, '- 图像：`%s`\n\n', Results.output_files.png);
fprintf(fid, '![three sigma skip gate](%s)\n\n', Results.output_files.png);

for s = 1:numel(Results.scenarios)
    Scenario = Results.scenarios(s);
    fprintf(fid, '## %s\n\n', Scenario.id);
    fprintf(fid, '- 说明：%s\n', Scenario.description);
    fprintf(fid, '- 均值偏移：`[%.6g; %.6g]`\n\n', Scenario.mean_shift(1), Scenario.mean_shift(2));
    fprintf(fid, '| Filter | valid | whole p | whole v | final p | final v | outlier p | outlier v | recovery p | recovery v | clean gate | outlier gate | recovery gate |\n');
    fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
    for i = 1:numel(Scenario.metrics)
        M = Scenario.metrics(i);
        fprintf(fid, '| %s | %d | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.3f | %.3f | %.3f |\n', ...
            M.display_name, M.valid_runs, M.whole_pos_rmse, M.whole_vel_rmse, ...
            M.final_pos_rmse, M.final_vel_rmse, ...
            M.phase.outlier.pos_rmse, M.phase.outlier.vel_rmse, ...
            M.phase.recovery.pos_rmse, M.phase.recovery.vel_rmse, ...
            M.phase.clean.gate_rate, M.phase.outlier.gate_rate, M.phase.recovery.gate_rate);
    end
    fprintf(fid, '\n');
end

fprintf(fid, '## 结论\n\n');
fprintf(fid, '1. 这个实验检验的是“只要一层三 sigma 门控并跳过 SAR 更新，是否足以替代 credGate”。\n');
fprintf(fid, '2. `CKF-3SigmaSkip-15D` 的 gate rate 可直接理解为跳过 SAR 更新的比例；`ROCRCKF-credGate-15D` 的 gate rate 是启用可信门控 / VB-R 的比例，不等同于丢弃量测。\n');
fprintf(fid, '3. 若三 sigma 在 outlier 和 recovery 都接近 credGate，说明当前强错配主要靠拒绝异常创新即可；若 recovery 明显更差，则说明 credGate 的“降权但不完全丢弃”和持续保守化仍有作用。\n');
end

function Out = merge_structs(A, B)
Out = A;
names = fieldnames(B);
for i = 1:numel(names)
    Out.(names{i}) = B.(names{i});
end
end
