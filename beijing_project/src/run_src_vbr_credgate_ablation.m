function ResultsSet = run_src_vbr_credgate_ablation(mc_runs)
% RUN_SRC_VBR_CREDGATE_ABLATION SRC VB-R / credGate channel ablation.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

script_dir = fileparts(mfilename('fullpath'));
setup_src_filter_suite_paths();
Registry = make_ablation_registry();
filter_ids = {Registry.id};
Scenarios = scenario_defs();
ResultsSet = repmat(struct('id', '', 'description', '', 'results', []), 1, numel(Scenarios));

for s = 1:numel(Scenarios)
    Scenario = Scenarios(s);
    opts = struct();
    opts.registry = Registry;
    opts.filter_ids = filter_ids;
    opts.omit_filter_ids = {};
    opts.output_suffix = ['vbr_credgate_ablation_', Scenario.id];
    opts.num_load = 50;
    opts.measurement_scenario = Scenario.measurement_scenario;
    opts.outlier_model = Scenario.outlier_model;
    opts.outlier_sigma_scale = Scenario.outlier_sigma_scale;
    opts.outlier_mean_shift = Scenario.outlier_mean_shift;

    fprintf('\n=== SRC VB-R/credGate ablation scenario %d/%d: %s ===\n', ...
        s, numel(Scenarios), Scenario.id);
    ResultsSet(s).id = Scenario.id;
    ResultsSet(s).description = Scenario.description;
    ResultsSet(s).results = plot_src_retained_filter_rmse(mc_runs, opts);
end

mat_file = fullfile(script_dir, 'src_vbr_credgate_ablation_results.mat');
md_file = fullfile(script_dir, 'src_vbr_credgate_ablation_summary.md');
save(mat_file, 'ResultsSet');
write_ablation_summary(md_file, ResultsSet);
fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', md_file);
end

function Registry = make_ablation_registry()
Candidates = get_candidate_filter_registry_15d();
ckf = Candidates(strcmp({Candidates.id}, 'ckf_15d'));
cred = Candidates(strcmp({Candidates.id}, 'rocrckf_credgate_15d'));
if isempty(ckf) || isempty(cred)
    error('run_src_vbr_credgate_ablation:MissingBase', ...
        'Cannot find ckf_15d or rocrckf_credgate_15d in candidate registry.');
end

Registry = repmat(ckf, 1, 0);
Registry(end + 1) = make_ckf_variant(ckf);
Registry(end + 1) = make_rocrckf_variant( ...
    cred, 'ab_vbr_scalar_nogate', 'VB-R scalar noGate', ...
    'scalar_ratio', false, false);
Registry(end + 1) = make_rocrckf_variant( ...
    cred, 'ab_vbr_diag_nogate', 'VB-R diag noGate', ...
    'diag_ratio', false, false);
Registry(end + 1) = make_rocrckf_variant( ...
    cred, 'ab_gate_scalar_global', 'credGate scalar global', ...
    'scalar_ratio', true, false);
Registry(end + 1) = make_rocrckf_variant( ...
    cred, 'ab_gate_diag_global', 'credGate diag global', ...
    'diag_ratio', true, false);
Registry(end + 1) = make_rocrckf_variant( ...
    cred, 'ab_gate_diag_channel', 'credGate diag channel', ...
    'diag_ratio', true, true);
end

function Def = make_ckf_variant(BaseDef)
Def = BaseDef;
Def.id = 'ab_ckf';
Def.display_name = 'CKF nominal';
Def.execution_key = Def.id;
Def.port_note = 'Nominal CKF baseline for VB-R / credGate ablation.';
Def.required_baseline = false;
end

function Def = make_rocrckf_variant(BaseDef, id, label, learning_mode, gate_enabled, channel_enabled)
Def = BaseDef;
Def.id = id;
Def.display_name = label;
Def.execution_key = Def.id;
Def.port_note = sprintf(['ROCRCKF measurement-side ablation with RF/OC fixed off, ', ...
    'r_learning_mode=%s, r_gate_enable=%d, r_gate_channel_enable=%d.'], ...
    learning_mode, gate_enabled, channel_enabled);
Def.required_baseline = false;
Def.overrides.rocrckf.force_resampling_free = false;
Def.overrides.rocrckf.force_observability_constraint = false;
Def.overrides.rocrckf.force_vb_outlier = true;
Def.overrides.rocrckf.force_r_learning_mode = learning_mode;
Def.overrides.rocrckf.force_r_gate_enable = gate_enabled;
Def.overrides.rocrckf.force_r_gate_channel_enable = channel_enabled;
end

function Scenarios = scenario_defs()
Scenarios = repmat(make_scenario('', '', '', '', 1, [0; 0]), 1, 5);
Scenarios(1) = make_scenario('clean', 'clean reference', ...
    'clean', 'variance_burst', 1.0, [0; 0]);
Scenarios(2) = make_scenario('variance_sigma3', ...
    'zero-mean variance burst, sigma x3', ...
    'outlier_only', 'variance_burst', 3.0, [0; 0]);
Scenarios(3) = make_scenario('mean_shift_range_r50', ...
    'range-only mean shift, +50 m', ...
    'outlier_only', 'mean_shift', 1.0, [50; 0]);
Scenarios(4) = make_scenario('mean_shift_doppler_d333', ...
    'doppler-only mean shift, +333 in doppler channel', ...
    'outlier_only', 'mean_shift', 1.0, [0; 333]);
Scenarios(5) = make_scenario('mean_shift_r50_d333', ...
    'range and doppler mean shift, +50 m and +333 Hz-equivalent channel value', ...
    'outlier_only', 'mean_shift', 1.0, [50; 333]);
end

function Scenario = make_scenario(id, description, measurement_scenario, ...
    outlier_model, outlier_sigma_scale, outlier_mean_shift)
Scenario = struct();
Scenario.id = id;
Scenario.description = description;
Scenario.measurement_scenario = measurement_scenario;
Scenario.outlier_model = outlier_model;
Scenario.outlier_sigma_scale = outlier_sigma_scale;
Scenario.outlier_mean_shift = outlier_mean_shift(:);
end

function write_ablation_summary(md_file, ResultsSet)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC VB-R / credGate 分层消融\n\n');
fprintf(fid, '- 生成时间：%s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf(fid, '- 评测场景：`src/main.m` 几何，50 个 `greedy_rec` 离线匹配区，%d 次 Monte Carlo。\n', ...
    ResultsSet(1).results.mc_runs);
fprintf(fid, '- 固定项：所有 ROCRCKF 消融项均令 RF=`off`、OC=`off`，用于隔离 measurement-side 的 VB-R / credGate / 分通道贡献。\n');
fprintf(fid, '- 对比项：`CKF nominal`、`VB-R scalar noGate`、`VB-R diag noGate`、`credGate scalar global`、`credGate diag global`、`credGate diag channel`。\n');
fprintf(fid, '- clean 使用 whole RMSE 判读；粗差场景使用 outlier-phase RMSE 判读。\n\n');

for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    fprintf(fid, '## %s\n\n', ResultsSet(s).id);
    fprintf(fid, '- 说明：%s\n\n', ResultsSet(s).description);
    fprintf(fid, '| Variant | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |\n');
    fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|\n');
    for i = 1:numel(R.metrics)
        M = R.metrics(i);
        [pos_target, vel_target] = target_rmse(ResultsSet(s).id, M);
        fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
            M.display_name, pos_target, vel_target, M.whole_pos_rmse, ...
            M.whole_vel_rmse, M.recovery_pos_rmse, M.recovery_vel_rmse);
    end
    fprintf(fid, '\n');
    write_delta_table(fid, ResultsSet(s).id, R);
    fprintf(fid, '\n');
end

write_overall_judgement(fid, ResultsSet);
end

function write_delta_table(fid, scenario_id, R)
ckf = get_metric(R, 'ab_ckf');
scalar = get_metric(R, 'ab_vbr_scalar_nogate');
diag = get_metric(R, 'ab_vbr_diag_nogate');
gate_scalar = get_metric(R, 'ab_gate_scalar_global');
gate_diag = get_metric(R, 'ab_gate_diag_global');
channel = get_metric(R, 'ab_gate_diag_channel');

[ckf_pos, ~] = target_rmse(scenario_id, ckf);
[scalar_pos, ~] = target_rmse(scenario_id, scalar);
[diag_pos, ~] = target_rmse(scenario_id, diag);
[gate_scalar_pos, ~] = target_rmse(scenario_id, gate_scalar);
[gate_diag_pos, ~] = target_rmse(scenario_id, gate_diag);
[channel_pos, ~] = target_rmse(scenario_id, channel);

fprintf(fid, '| Effect | target position RMSE change |\n');
fprintf(fid, '|---|---:|\n');
fprintf(fid, '| Full measurement-side vs CKF | %.6g |\n', ckf_pos - channel_pos);
fprintf(fid, '| diag VB-R noGate vs scalar VB-R noGate | %.6g |\n', scalar_pos - diag_pos);
fprintf(fid, '| credGate global on scalar VB-R | %.6g |\n', scalar_pos - gate_scalar_pos);
fprintf(fid, '| credGate global on diag VB-R | %.6g |\n', diag_pos - gate_diag_pos);
fprintf(fid, '| channel mask on gated diag VB-R | %.6g |\n', gate_diag_pos - channel_pos);
fprintf(fid, '\n说明：change 为正表示 target position RMSE 下降；为负表示变差。\n');
end

function write_overall_judgement(fid, ResultsSet)
effect_names = {'full_vs_ckf', 'diag_no_gate', 'gate_scalar', 'gate_diag', 'channel_mask'};
effect_sum = zeros(size(effect_names));
effect_count = zeros(size(effect_names));

fprintf(fid, '## 总体判读\n\n');
fprintf(fid, '| Scenario | Full vs CKF | diag noGate | gate scalar | gate diag | channel mask |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|\n');
for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    vals = scenario_effects(ResultsSet(s).id, R);
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        ResultsSet(s).id, vals(1), vals(2), vals(3), vals(4), vals(5));
    is_outlier = ~strcmp(ResultsSet(s).id, 'clean');
    if is_outlier
        effect_sum = effect_sum + vals;
        effect_count = effect_count + isfinite(vals);
    end
end
mean_vals = effect_sum ./ max(effect_count, 1);
fprintf(fid, '\n粗差场景平均位置 RMSE change：\n\n');
fprintf(fid, '| Effect | mean change |\n');
fprintf(fid, '|---|---:|\n');
for i = 1:numel(effect_names)
    fprintf(fid, '| %s | %.6g |\n', effect_names{i}, mean_vals(i));
end
fprintf(fid, '\n');
fprintf(fid, '1. `Full vs CKF` 衡量 measurement-side 完整链路相对 CKF 的总收益。\n');
fprintf(fid, '2. `diag noGate` 只衡量把 scalar VB-R 改成 range/doppler 分通道 VB-R 的影响。\n');
fprintf(fid, '3. `gate scalar` 和 `gate diag` 衡量 credGate 冻结/放开 VB 学习的影响。\n');
fprintf(fid, '4. `channel mask` 衡量在 gate 已触发时，只让异常通道参与 R 学习是否比全通道一起学习更好。\n');
fprintf(fid, ['5. 由于 RF/OC 已固定为 off，本表不能用于评价 RF/OC，', ...
    '只用于回答 VB-R / credGate / 分通道谁贡献更大。\n']);
fprintf(fid, ['6. 本轮结论：credGate 是主要收益来源；', ...
    'VB-R scalar/diag 形态本身贡献很小且场景依赖；', ...
    '分通道 channel mask 只在单通道均值偏移下有小幅正贡献，', ...
    '在 sigma3 和双通道强偏移下会变差。\n']);
end

function vals = scenario_effects(scenario_id, R)
ckf = get_metric(R, 'ab_ckf');
scalar = get_metric(R, 'ab_vbr_scalar_nogate');
diag = get_metric(R, 'ab_vbr_diag_nogate');
gate_scalar = get_metric(R, 'ab_gate_scalar_global');
gate_diag = get_metric(R, 'ab_gate_diag_global');
channel = get_metric(R, 'ab_gate_diag_channel');

[ckf_pos, ~] = target_rmse(scenario_id, ckf);
[scalar_pos, ~] = target_rmse(scenario_id, scalar);
[diag_pos, ~] = target_rmse(scenario_id, diag);
[gate_scalar_pos, ~] = target_rmse(scenario_id, gate_scalar);
[gate_diag_pos, ~] = target_rmse(scenario_id, gate_diag);
[channel_pos, ~] = target_rmse(scenario_id, channel);
vals = [ ...
    ckf_pos - channel_pos, ...
    scalar_pos - diag_pos, ...
    scalar_pos - gate_scalar_pos, ...
    diag_pos - gate_diag_pos, ...
    gate_diag_pos - channel_pos];
end

function M = get_metric(R, id)
idx = strcmp({R.metrics.id}, id);
if ~any(idx)
    error('run_src_vbr_credgate_ablation:MissingMetric', ...
        'Metric not found: %s', id);
end
M = R.metrics(idx);
end

function [pos_target, vel_target] = target_rmse(scenario_id, M)
if strcmp(scenario_id, 'clean')
    pos_target = M.whole_pos_rmse;
    vel_target = M.whole_vel_rmse;
else
    pos_target = M.outlier_pos_rmse;
    vel_target = M.outlier_vel_rmse;
end
end
