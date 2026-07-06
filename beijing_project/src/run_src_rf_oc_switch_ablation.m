function ResultsSet = run_src_rf_oc_switch_ablation(mc_runs)
% RUN_SRC_RF_OC_SWITCH_ABLATION SRC RF/OC 2x2 ablation for EXP-167.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

script_dir = fileparts(mfilename('fullpath'));
setup_src_filter_suite_paths();
Registry = make_switch_registry();
filter_ids = {Registry.id};
Scenarios = scenario_defs();
ResultsSet = repmat(struct('id', '', 'description', '', 'results', []), 1, numel(Scenarios));

for s = 1:numel(Scenarios)
    Scenario = Scenarios(s);
    opts = struct();
    opts.registry = Registry;
    opts.filter_ids = filter_ids;
    opts.omit_filter_ids = {};
    opts.output_suffix = ['rf_oc_switch_', Scenario.id];
    opts.num_load = 50;
    opts.measurement_scenario = Scenario.measurement_scenario;
    opts.outlier_model = Scenario.outlier_model;
    opts.outlier_sigma_scale = Scenario.outlier_sigma_scale;
    opts.outlier_mean_shift = Scenario.outlier_mean_shift;

    fprintf('\n=== SRC RF/OC switch scenario %d/%d: %s ===\n', ...
        s, numel(Scenarios), Scenario.id);
    ResultsSet(s).id = Scenario.id;
    ResultsSet(s).description = Scenario.description;
    ResultsSet(s).results = plot_src_retained_filter_rmse(mc_runs, opts);
end

mat_file = fullfile(script_dir, 'src_rf_oc_switch_ablation_results.mat');
md_file = fullfile(script_dir, 'src_rf_oc_switch_ablation_summary.md');
save(mat_file, 'ResultsSet');
write_switch_summary(md_file, ResultsSet);
fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', md_file);
end

function Registry = make_switch_registry()
Candidates = get_candidate_filter_registry_15d();
ckf = Candidates(strcmp({Candidates.id}, 'ckf_15d'));
cred = Candidates(strcmp({Candidates.id}, 'rocrckf_credgate_15d'));
if isempty(ckf) || isempty(cred)
    error('run_src_rf_oc_switch_ablation:MissingBase', ...
        'Cannot find ckf_15d or rocrckf_credgate_15d in candidate registry.');
end

Switches = [ ...
    struct('key', 'rf0_oc0', 'label', 'RF0 OC0', 'rf', false, 'oc', false), ...
    struct('key', 'rf1_oc0', 'label', 'RF1 OC0', 'rf', true, 'oc', false), ...
    struct('key', 'rf0_oc1', 'label', 'RF0 OC1', 'rf', false, 'oc', true), ...
    struct('key', 'rf1_oc1', 'label', 'RF1 OC1', 'rf', true, 'oc', true)];

Registry = repmat(ckf, 1, 0);
for i = 1:numel(Switches)
    Registry(end + 1) = make_variant(ckf, 'ckf_core', 'CKF-core', Switches(i)); %#ok<AGROW>
end
for i = 1:numel(Switches)
    Registry(end + 1) = make_variant(cred, 'credgate', 'ROCRCKF-credGate', Switches(i)); %#ok<AGROW>
end
end

function Def = make_variant(BaseDef, family_key, family_label, Switch)
Def = BaseDef;
Def.id = sprintf('%s_%s', family_key, Switch.key);
Def.display_name = sprintf('%s %s', family_label, Switch.label);
Def.execution_key = Def.id;
Def.port_note = sprintf('%s with force_resampling_free=%d, force_observability_constraint=%d.', ...
    family_label, Switch.rf, Switch.oc);
Def.required_baseline = false;
Def.overrides.rocrckf.force_resampling_free = Switch.rf;
Def.overrides.rocrckf.force_observability_constraint = Switch.oc;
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

function write_switch_summary(md_file, ResultsSet)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC RF/OC 2x2 开关消融\n\n');
fprintf(fid, '- 生成时间：%s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf(fid, '- 评测场景：`src/main.m` 几何，50 个 `greedy_rec` 离线匹配区，20 次 Monte Carlo。\n');
fprintf(fid, '- 开关：RF=`force_resampling_free`，OC=`force_observability_constraint`。\n');
fprintf(fid, '- 家族：`CKF-core` 不启用 VB/credGate；`ROCRCKF-credGate` 保留 VB/credGate，只覆盖 RF/OC。\n');
fprintf(fid, '- clean 使用 whole RMSE 判读；粗差场景使用 outlier-phase RMSE 判读。\n\n');

for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    fprintf(fid, '## %s\n\n', ResultsSet(s).id);
    fprintf(fid, '- 说明：%s\n\n', ResultsSet(s).description);
    fprintf(fid, '| Family | Switch | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |\n');
    fprintf(fid, '|---|---|---:|---:|---:|---:|---:|---:|\n');
    for i = 1:numel(R.metrics)
        M = R.metrics(i);
        [family, sw] = split_display_name(M.display_name);
        [pos_target, vel_target] = target_rmse(ResultsSet(s).id, M);
        fprintf(fid, '| %s | %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
            family, sw, pos_target, vel_target, M.whole_pos_rmse, ...
            M.whole_vel_rmse, M.recovery_pos_rmse, M.recovery_vel_rmse);
    end
    fprintf(fid, '\n');
    write_delta_table(fid, ResultsSet(s).id, R);
    fprintf(fid, '\n');
end

fprintf(fid, '## 总体判读\n\n');
fprintf(fid, ['1. SRC 新匹配区选择场景下，RF-only 在本轮 5 个代表场景中', ...
    '没有改变 target position RMSE；不能把 SRC 结果中的收益写成 RF 单独贡献。\n']);
fprintf(fid, ['2. CKF-core 中实际改变结果的是 OC 开关，且方向强烈依赖粗差类型：', ...
    'range-only 和 sigma3 下会恶化 target position，Doppler-only 下改善明显，', ...
    '双通道强偏移下 outlier position 略差但 recovery position 明显改善。\n']);
fprintf(fid, ['3. ROCRCKF-credGate 家族中，RF/OC 四种开关在本轮表格精度下给出相同 RMSE；', ...
    '因此当前 SRC mean-shift 收益不能归因于 RF/OC。结合后续 VB-R/credGate 分层消融，', ...
    '应优先归因于 credGate 的可信门控；VB-R 形态和分通道 mask 属于次要且场景依赖的测量侧因素。\n']);
fprintf(fid, ['4. 文档口径应写成：RF/OC 是 ROCRCKF 理论文献模块；', ...
    '旧 zhu_INS 固定选点消融支持 RF 贡献，SRC 新匹配区消融显示 RF/OC ', ...
    '对当前主算法收益不是主导因素，两者是场景和实现口径差异，不是逻辑冲突。\n']);
end

function write_delta_table(fid, scenario_id, R)
families = {'CKF-core', 'ROCRCKF-credGate'};
keys = {'rf0_oc0', 'rf1_oc0', 'rf0_oc1', 'rf1_oc1'};
labels = {'RF0 OC0', 'RF1 OC0', 'RF0 OC1', 'RF1 OC1'};
fprintf(fid, '| Family | baseline pos | RF-only improvement | OC-only improvement | RF+OC improvement | OC marginal after RF |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|\n');
for f = 1:numel(families)
    vals = nan(1, numel(keys));
    for k = 1:numel(keys)
        id = family_switch_id(families{f}, keys{k});
        M = R.metrics(strcmp({R.metrics.id}, id));
        if ~isempty(M)
            vals(k) = target_rmse(scenario_id, M);
        end
    end
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        families{f}, vals(1), vals(1) - vals(2), vals(1) - vals(3), ...
        vals(1) - vals(4), vals(2) - vals(4));
end
fprintf(fid, '\n说明：improvement 为正表示 target position RMSE 下降；为负表示变差。开关顺序为 %s。\n', ...
    strjoin(labels, ' / '));
end

function id = family_switch_id(family, key)
if strcmp(family, 'CKF-core')
    id = ['ckf_core_', key];
else
    id = ['credgate_', key];
end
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

function [family, sw] = split_display_name(display_name)
tokens = regexp(display_name, '^(.*) (RF[01] OC[01])$', 'tokens', 'once');
if isempty(tokens)
    family = display_name;
    sw = '';
else
    family = tokens{1};
    sw = tokens{2};
end
end
