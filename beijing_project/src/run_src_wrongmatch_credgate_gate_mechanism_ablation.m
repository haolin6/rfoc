function ResultsSet = run_src_wrongmatch_credgate_gate_mechanism_ablation(mc_runs)
% RUN_SRC_WRONGMATCH_CREDGATE_GATE_MECHANISM_ABLATION
% Ablate the trigger mechanisms inside the current SRC credGate preset.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

script_dir = fileparts(mfilename('fullpath'));
setup_src_filter_suite_paths();
Registry = make_gate_registry();
filter_ids = {Registry.id};
Scenarios = scenario_defs();
ResultsSet = repmat(struct('id', '', 'description', '', 'results', [], 'gate_evidence', []), ...
    1, numel(Scenarios));

for s = 1:numel(Scenarios)
    Scenario = Scenarios(s);
    opts = make_scenario_opts(Scenario);
    opts.registry = Registry;
    opts.filter_ids = filter_ids;
    opts.omit_filter_ids = {};
    opts.output_suffix = ['wrongmatch_credgate_gate_ablation_', Scenario.id];

    fprintf('\n=== SRC credGate gate-mechanism ablation %d/%d: %s ===\n', ...
        s, numel(Scenarios), Scenario.id);
    ResultsSet(s).id = Scenario.id;
    ResultsSet(s).description = Scenario.description;
    ResultsSet(s).results = plot_src_retained_filter_rmse(mc_runs, opts);
    ResultsSet(s).gate_evidence = collect_full_gate_evidence(mc_runs, Scenario);
end

mat_file = fullfile(script_dir, 'src_wrongmatch_credgate_gate_mechanism_ablation_results.mat');
md_file = fullfile(script_dir, 'src_wrongmatch_credgate_gate_mechanism_ablation_summary.md');
save(mat_file, 'ResultsSet');
write_gate_ablation_summary(md_file, ResultsSet);
fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', md_file);
end

function opts = make_scenario_opts(Scenario)
opts = struct();
opts.num_load = 50;
opts.measurement_scenario = 'outlier_only';
opts.outlier_model = 'mean_shift';
opts.outlier_sigma_scale = 1.0;
opts.outlier_mean_shift = Scenario.outlier_mean_shift;
opts.outlier_frame_ranges = [14 15; 29 30; 44 45];
end

function GateEvidence = collect_full_gate_evidence(mc_runs, Scenario)
opts = make_scenario_opts(Scenario);
opts.use_loaded_map = true;
reference_scene = build_src_scene_15d(1, opts);
opts.loaded_landmarks = reference_scene.landmark_map.centers;
opts.loaded_landmark_selection = reference_scene.landmark_map.selection;

Registry = make_gate_registry();
FullDef = Registry(strcmp({Registry.id}, 'gate_full_current'));

GateEvidence = init_gate_evidence();
for run_idx = 1:mc_runs
    Scene = build_src_scene_15d(run_idx, opts);
    LandmarkHistory = precompute_fixed_landmark_history(Scene);
    FilterCfg = build_src_filter_cfg_15d(FullDef, LandmarkHistory.full);
    [~, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg); %#ok<ASGLU>
    GateEvidence = accumulate_gate_evidence(GateEvidence, Diag, Scene.measurement.phase_masks_full);
end
GateEvidence = finalize_gate_evidence(GateEvidence, mc_runs);
end

function G = init_gate_evidence()
names = {'active', 'hard', 'global_window_evidence', 'relative', 'channel'};
for i = 1:numel(names)
    G.(names{i}).all = 0;
    G.(names{i}).outlier = 0;
    G.(names{i}).recovery = 0;
    G.(names{i}).clean = 0;
end
G.denominator.all = 0;
G.denominator.outlier = 0;
G.denominator.recovery = 0;
G.denominator.clean = 0;
G.mc_runs = 0;
end

function G = accumulate_gate_evidence(G, Diag, PhaseMasks)
valid = isfinite(Diag.r_gate_nis_history);
clean = valid & logical(PhaseMasks.clean);
outlier = valid & logical(PhaseMasks.outlier);
recovery = valid & logical(PhaseMasks.recovery);

Evidence = struct();
Evidence.active = Diag.r_gate_active_history > 0.5;
Evidence.hard = (Diag.r_gate_nis_history > 12.00) | ...
    (Diag.r_gate_max_u_history > 3.50);
Evidence.global_window_evidence = ...
    ((Diag.r_gate_window_nis_history > 4.50) & ...
     (Diag.r_gate_window_max_channel_energy_history > 3.20)) | ...
    (Diag.r_gate_persist_count_history >= 2);
Evidence.relative = (Diag.r_gate_relative_nis_ratio_history > 2.60) & ...
    (Diag.r_gate_relative_channel_ratio_history > 3.00);
Evidence.channel = any(Diag.r_gate_channel_active_history > 0.5, 1);

names = fieldnames(Evidence);
for i = 1:numel(names)
    name = names{i};
    mask = Evidence.(name) & valid;
    G.(name).all = G.(name).all + nnz(mask);
    G.(name).clean = G.(name).clean + nnz(mask & clean);
    G.(name).outlier = G.(name).outlier + nnz(mask & outlier);
    G.(name).recovery = G.(name).recovery + nnz(mask & recovery);
end
G.denominator.all = G.denominator.all + nnz(valid);
G.denominator.clean = G.denominator.clean + nnz(clean);
G.denominator.outlier = G.denominator.outlier + nnz(outlier);
G.denominator.recovery = G.denominator.recovery + nnz(recovery);
end

function G = finalize_gate_evidence(G, mc_runs)
G.mc_runs = mc_runs;
names = {'active', 'hard', 'global_window_evidence', 'relative', 'channel'};
phases = {'all', 'clean', 'outlier', 'recovery'};
for i = 1:numel(names)
    for j = 1:numel(phases)
        phase = phases{j};
        denom = max(G.denominator.(phase), 1);
        G.(names{i}).([phase '_rate']) = G.(names{i}).(phase) / denom;
    end
end
end

function Registry = make_gate_registry()
Candidates = get_candidate_filter_registry_15d();
cred = Candidates(strcmp({Candidates.id}, 'rocrckf_credgate_15d'));
if isempty(cred)
    error('run_src_wrongmatch_credgate_gate_mechanism_ablation:MissingBase', ...
        'Cannot find rocrckf_credgate_15d in candidate registry.');
end

Registry = repmat(cred, 1, 0);
Registry(end + 1) = make_variant(cred, 'gate_full_current', ...
    'credGate full current', gate_patch('current'));
Registry(end + 1) = make_variant(cred, 'gate_never_open', ...
    'credGate all triggers off', gate_patch('none'));
Registry(end + 1) = make_variant(cred, 'gate_no_hard', ...
    'credGate no hard', gate_patch('no_hard'));
Registry(end + 1) = make_variant(cred, 'gate_no_relative', ...
    'credGate no relative', gate_patch('no_relative'));
Registry(end + 1) = make_variant(cred, 'gate_no_channel', ...
    'credGate no channel', gate_patch('no_channel'));
Registry(end + 1) = make_variant(cred, 'gate_full_plus_window', ...
    'credGate full + global window', gate_patch('full_plus_window'));
Registry(end + 1) = make_variant(cred, 'gate_only_hard', ...
    'credGate only hard', gate_patch('only_hard'));
Registry(end + 1) = make_variant(cred, 'gate_only_relative', ...
    'credGate only relative', gate_patch('only_relative'));
Registry(end + 1) = make_variant(cred, 'gate_only_channel', ...
    'credGate only channel', gate_patch('only_channel'));
Registry(end + 1) = make_variant(cred, 'gate_only_window', ...
    'credGate only global window', gate_patch('only_window'));
end

function Def = make_variant(BaseDef, id, label, Patch)
Def = BaseDef;
Def.id = id;
Def.display_name = label;
Def.execution_key = id;
Def.port_note = sprintf('credGate internal trigger ablation: %s.', label);
Def.required_baseline = false;
Def.overrides.rocrckf = Patch;
end

function Patch = gate_patch(mode_name)
% Four gate mechanisms:
% hard: single-frame NIS/max standardized innovation trigger.
% window: global sliding-window trigger. It is off in the current preset.
% relative: window evidence relative to a learned clean baseline.
% channel: channel-local relative/GLR/CUSUM trigger and channel mask.
Patch = struct();

Patch.r_gate_enable = true;
Patch.r_gate_mode = 'window_credibility';
Patch.r_gate_warmup_updates = 8;
Patch.r_gate_window_size = 3;
Patch.r_gate_window_min_count = 2;
Patch.r_gate_window_nis_on = 4.50;
Patch.r_gate_window_channel_energy_on = 3.20;
Patch.r_gate_persist_nis_on = 5.00;
Patch.r_gate_persist_count_on = 2;
Patch.r_gate_nis_hard_on = 12.00;
Patch.r_gate_u_hard_on = 3.50;
Patch.r_gate_relative_enable = true;
Patch.r_gate_relative_nis_ratio_on = 2.60;
Patch.r_gate_relative_channel_ratio_on = 3.00;
Patch.r_gate_global_window_enable = false;
Patch.r_gate_channel_enable = true;
Patch.r_gate_channel_relative_ratio_on = 2.00;
Patch.r_gate_channel_glr_on = 0.70;
Patch.r_gate_channel_cusum_on = 1.50;
Patch.r_gate_channel_cusum_drift = 0.30;
Patch.r_gate_baseline_alpha = 0.08;
Patch.r_gate_baseline_min_count = 6;
Patch.r_gate_baseline_update_ratio_cap = 1.30;
Patch.r_gate_baseline_abs_nis_cap = 5.50;
Patch.r_gate_baseline_abs_channel_cap = 3.00;
Patch.r_gate_hold_updates = 0;
Patch.r_gate_reset_on_inactive = true;

mode_name = lower(string(mode_name));
switch char(mode_name)
    case 'current'
        % Current credGate preset: hard + relative + channel are active;
        % global sliding-window trigger is intentionally disabled.
    case 'none'
        Patch = disable_hard(Patch);
        Patch.r_gate_global_window_enable = false;
        Patch.r_gate_relative_enable = false;
        Patch.r_gate_channel_enable = false;
    case 'no_hard'
        Patch = disable_hard(Patch);
    case 'no_relative'
        Patch.r_gate_relative_enable = false;
    case 'no_channel'
        Patch.r_gate_channel_enable = false;
    case 'full_plus_window'
        Patch.r_gate_global_window_enable = true;
    case 'only_hard'
        Patch.r_gate_global_window_enable = false;
        Patch.r_gate_relative_enable = false;
        Patch.r_gate_channel_enable = false;
    case 'only_relative'
        Patch = disable_hard(Patch);
        Patch.r_gate_global_window_enable = false;
        Patch.r_gate_relative_enable = true;
        Patch.r_gate_channel_enable = false;
    case 'only_channel'
        Patch = disable_hard(Patch);
        Patch.r_gate_global_window_enable = false;
        Patch.r_gate_relative_enable = false;
        Patch.r_gate_channel_enable = true;
    case 'only_window'
        Patch = disable_hard(Patch);
        Patch.r_gate_global_window_enable = true;
        Patch.r_gate_relative_enable = false;
        Patch.r_gate_channel_enable = false;
    otherwise
        error('Unknown gate ablation mode: %s', char(mode_name));
end
end

function Patch = disable_hard(Patch)
Patch.r_gate_nis_hard_on = Inf;
Patch.r_gate_u_hard_on = Inf;
end

function Scenarios = scenario_defs()
Scenarios = repmat(make_scenario('', '', [0; 0]), 1, 3);
Scenarios(1) = make_scenario('groupA_doppler_2u', ...
    'Group A Doppler-dominant wrong match, [dR; dD]=[200; 4500], 2 updates per episode.', ...
    [200; 4500]);
Scenarios(2) = make_scenario('groupB_range_2u', ...
    'Group B range-dominant wrong match, [dR; dD]=[1000; 300], 2 updates per episode.', ...
    [1000; 300]);
Scenarios(3) = make_scenario('groupC_both_2u', ...
    'Group C dual-channel wrong match, [dR; dD]=[1000; 4500], 2 updates per episode.', ...
    [1000; 4500]);
end

function Scenario = make_scenario(id, description, outlier_mean_shift)
Scenario = struct();
Scenario.id = id;
Scenario.description = description;
Scenario.outlier_mean_shift = outlier_mean_shift(:);
end

function write_gate_ablation_summary(md_file, ResultsSet)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC wrong-match credGate 门控内部机制消融\n\n');
fprintf(fid, '- 生成时间：%s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf(fid, '- 评测场景：当前 `src` 几何，50 个 `greedy_rec` 离线匹配区，%d 次 Monte Carlo。\n', ...
    ResultsSet(1).results.mc_runs);
fprintf(fid, '- 错配窗口：SAR update `[14 15; 29 30; 44 45]`，即每段 2 个错配更新。\n');
fprintf(fid, '- 被消融的门控机制：hard 瞬时阈值、global window 全局滑窗、relative 相对基线、channel 分通道触发与 mask。\n');
fprintf(fid, '- 注意：当前 `ROCRCKF-credGate-15D` 预设里 `global window` 触发默认关闭；本实验把 `full + global window` 和 `only global window` 作为额外对照。\n');
fprintf(fid, '- 判读：粗差场景用 outlier-phase RMSE 作为 target；recovery / final 用于检查副作用。\n\n');

for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    fprintf(fid, '## %s\n\n', ResultsSet(s).id);
    fprintf(fid, '- 说明：%s\n\n', ResultsSet(s).description);
    fprintf(fid, '| Variant | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel | valid |\n');
    fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|\n');
    for i = 1:numel(R.metrics)
        M = R.metrics(i);
        fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %d/%d |\n', ...
            M.display_name, M.outlier_pos_rmse, M.outlier_vel_rmse, ...
            M.recovery_pos_rmse, M.recovery_vel_rmse, ...
            M.final_pos_rmse, M.final_vel_rmse, M.valid_runs, R.mc_runs);
    end
    fprintf(fid, '\n');
    write_drop_one_table(fid, R);
    fprintf(fid, '\n');
    write_single_mechanism_table(fid, R);
    fprintf(fid, '\n');
    write_gate_evidence_table(fid, ResultsSet(s).gate_evidence);
    fprintf(fid, '\n');
end

write_overall_summary(fid, ResultsSet);
end

function write_gate_evidence_table(fid, G)
fprintf(fid, '| Full-current gate evidence | all count/rate | outlier count/rate | recovery count/rate | clean count/rate |\n');
fprintf(fid, '|---|---:|---:|---:|---:|\n');
write_gate_evidence_row(fid, 'gate active', G.active);
write_gate_evidence_row(fid, 'hard evidence', G.hard);
write_gate_evidence_row(fid, 'global-window evidence', G.global_window_evidence);
write_gate_evidence_row(fid, 'relative evidence', G.relative);
write_gate_evidence_row(fid, 'channel evidence', G.channel);
fprintf(fid, '\n说明：此表只统计 `credGate full current` 的证据满足次数；`global-window evidence` 是“若开启全局滑窗触发会满足”的证据计数，当前 preset 中它默认不作为触发源。\n');
end

function write_gate_evidence_row(fid, label, S)
fprintf(fid, '| %s | %d / %.3f | %d / %.3f | %d / %.3f | %d / %.3f |\n', ...
    label, S.all, S.all_rate, S.outlier, S.outlier_rate, ...
    S.recovery, S.recovery_rate, S.clean, S.clean_rate);
end

function write_drop_one_table(fid, R)
full = get_metric(R, 'gate_full_current');
never = get_metric(R, 'gate_never_open');
no_hard = get_metric(R, 'gate_no_hard');
no_relative = get_metric(R, 'gate_no_relative');
no_channel = get_metric(R, 'gate_no_channel');
full_window = get_metric(R, 'gate_full_plus_window');

fprintf(fid, '| Drop-one/control | outlier pos delta vs full | recovery pos delta vs full | final pos delta vs full |\n');
fprintf(fid, '|---|---:|---:|---:|\n');
fprintf(fid, '| all triggers off | %.6g | %.6g | %.6g |\n', ...
    never.outlier_pos_rmse - full.outlier_pos_rmse, ...
    never.recovery_pos_rmse - full.recovery_pos_rmse, ...
    never.final_pos_rmse - full.final_pos_rmse);
fprintf(fid, '| remove hard | %.6g | %.6g | %.6g |\n', ...
    no_hard.outlier_pos_rmse - full.outlier_pos_rmse, ...
    no_hard.recovery_pos_rmse - full.recovery_pos_rmse, ...
    no_hard.final_pos_rmse - full.final_pos_rmse);
fprintf(fid, '| remove relative | %.6g | %.6g | %.6g |\n', ...
    no_relative.outlier_pos_rmse - full.outlier_pos_rmse, ...
    no_relative.recovery_pos_rmse - full.recovery_pos_rmse, ...
    no_relative.final_pos_rmse - full.final_pos_rmse);
fprintf(fid, '| remove channel | %.6g | %.6g | %.6g |\n', ...
    no_channel.outlier_pos_rmse - full.outlier_pos_rmse, ...
    no_channel.recovery_pos_rmse - full.recovery_pos_rmse, ...
    no_channel.final_pos_rmse - full.final_pos_rmse);
fprintf(fid, '| add global window | %.6g | %.6g | %.6g |\n', ...
    full_window.outlier_pos_rmse - full.outlier_pos_rmse, ...
    full_window.recovery_pos_rmse - full.recovery_pos_rmse, ...
    full_window.final_pos_rmse - full.final_pos_rmse);
fprintf(fid, '\n说明：delta 为 `variant - full`，正数表示该改动让 RMSE 变差；`add global window` 为开启当前预设中默认关闭的全局滑窗触发。\n');
end

function write_single_mechanism_table(fid, R)
never = get_metric(R, 'gate_never_open');
only_hard = get_metric(R, 'gate_only_hard');
only_relative = get_metric(R, 'gate_only_relative');
only_channel = get_metric(R, 'gate_only_channel');
only_window = get_metric(R, 'gate_only_window');

fprintf(fid, '| Single mechanism | outlier pos improvement vs all-off | recovery pos improvement vs all-off | final pos improvement vs all-off |\n');
fprintf(fid, '|---|---:|---:|---:|\n');
fprintf(fid, '| hard only | %.6g | %.6g | %.6g |\n', ...
    never.outlier_pos_rmse - only_hard.outlier_pos_rmse, ...
    never.recovery_pos_rmse - only_hard.recovery_pos_rmse, ...
    never.final_pos_rmse - only_hard.final_pos_rmse);
fprintf(fid, '| relative only | %.6g | %.6g | %.6g |\n', ...
    never.outlier_pos_rmse - only_relative.outlier_pos_rmse, ...
    never.recovery_pos_rmse - only_relative.recovery_pos_rmse, ...
    never.final_pos_rmse - only_relative.final_pos_rmse);
fprintf(fid, '| channel only | %.6g | %.6g | %.6g |\n', ...
    never.outlier_pos_rmse - only_channel.outlier_pos_rmse, ...
    never.recovery_pos_rmse - only_channel.recovery_pos_rmse, ...
    never.final_pos_rmse - only_channel.final_pos_rmse);
fprintf(fid, '| global window only | %.6g | %.6g | %.6g |\n', ...
    never.outlier_pos_rmse - only_window.outlier_pos_rmse, ...
    never.recovery_pos_rmse - only_window.recovery_pos_rmse, ...
    never.final_pos_rmse - only_window.final_pos_rmse);
fprintf(fid, '\n说明：improvement 为正表示相对 all-off RMSE 下降；为负表示单独启用该机制反而变差。\n');
end

function write_overall_summary(fid, ResultsSet)
fprintf(fid, '## 总体判读\n\n');
fprintf(fid, '| Scenario | all-off loss | remove hard loss | remove relative loss | remove channel loss | add window delta | best single mechanism |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---|\n');

sum_loss = zeros(1, 5);
single_sum = zeros(1, 4);
for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    full = get_metric(R, 'gate_full_current');
    never = get_metric(R, 'gate_never_open');
    no_hard = get_metric(R, 'gate_no_hard');
    no_relative = get_metric(R, 'gate_no_relative');
    no_channel = get_metric(R, 'gate_no_channel');
    full_window = get_metric(R, 'gate_full_plus_window');
    only_vals = single_improvements(R);
    [~, best_idx] = max(only_vals);
    best_names = {'hard only', 'relative only', 'channel only', 'global window only'};
    vals = [ ...
        never.outlier_pos_rmse - full.outlier_pos_rmse, ...
        no_hard.outlier_pos_rmse - full.outlier_pos_rmse, ...
        no_relative.outlier_pos_rmse - full.outlier_pos_rmse, ...
        no_channel.outlier_pos_rmse - full.outlier_pos_rmse, ...
        full_window.outlier_pos_rmse - full.outlier_pos_rmse];
    sum_loss = sum_loss + vals;
    single_sum = single_sum + only_vals;
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %s |\n', ...
        ResultsSet(s).id, vals(1), vals(2), vals(3), vals(4), vals(5), best_names{best_idx});
end

mean_loss = sum_loss / numel(ResultsSet);
mean_single = single_sum / numel(ResultsSet);
fprintf(fid, '\n三组平均 outlier-position 指标：\n\n');
fprintf(fid, '| Metric | value |\n');
fprintf(fid, '|---|---:|\n');
fprintf(fid, '| all-off loss vs full | %.6g |\n', mean_loss(1));
fprintf(fid, '| remove hard loss vs full | %.6g |\n', mean_loss(2));
fprintf(fid, '| remove relative loss vs full | %.6g |\n', mean_loss(3));
fprintf(fid, '| remove channel loss vs full | %.6g |\n', mean_loss(4));
fprintf(fid, '| add global window delta vs full | %.6g |\n', mean_loss(5));
fprintf(fid, '| hard-only improvement vs all-off | %.6g |\n', mean_single(1));
fprintf(fid, '| relative-only improvement vs all-off | %.6g |\n', mean_single(2));
fprintf(fid, '| channel-only improvement vs all-off | %.6g |\n', mean_single(3));
fprintf(fid, '| global-window-only improvement vs all-off | %.6g |\n', mean_single(4));

fprintf(fid, '\n结论口径：\n\n');
fprintf(fid, '1. `remove ... loss` 为正，表示移除该机制会让 outlier-position RMSE 变差，因此该机制对 full credGate 有正贡献。\n');
fprintf(fid, '2. `single mechanism improvement` 为正，表示只启用该机制也能相对 all-off 改善 outlier-position RMSE。\n');
fprintf(fid, '3. `global window` 在当前 preset 中默认关闭；若 `add global window delta` 接近 0 或为正，说明不应把现有收益归因于全局滑窗触发。\n');
fprintf(fid, '4. 最终机制排序应优先看三组平均的 drop-one loss，再用 single-mechanism 表检查该机制是否单独足够。\n');
fprintf(fid, ['5. 本轮三组强错配下，outlier 窗口太显著，hard / relative / ', ...
    'global-window evidence / channel 在 outlier 段都达到 100%% 证据命中；', ...
    '因此 drop-one 对 outlier RMSE 不敏感，不能解释为每个机制都同等必要。\n']);
fprintf(fid, ['6. 真正决定当前 full-current 行为的是 `channel` 分通道触发与 mask：', ...
    '`channel only` 复现 full-current 的 outlier / recovery / final 指标，', ...
    '而 `hard only`、`relative only`、`global window only` 虽然 outlier position 略低，', ...
    '但 final position 普遍变差。\n']);
fprintf(fid, ['7. `hard` 瞬时阈值是强错配窗口的充分触发器，', ...
    '但不是当前 full-current 最稳 final/recovery 的核心解释；', ...
    '`relative` 和 `global-window evidence` 主要提供恢复段持续证据，且与 channel 机制高度重叠。\n']);
fprintf(fid, ['8. `global window` 触发在当前 preset 默认关闭；', ...
    '开启 `full + global window` 若仍接近 0 变化，', ...
    '就不能把现在的 credGate 收益归因于全局滑窗触发。\n']);
end

function vals = single_improvements(R)
never = get_metric(R, 'gate_never_open');
only_hard = get_metric(R, 'gate_only_hard');
only_relative = get_metric(R, 'gate_only_relative');
only_channel = get_metric(R, 'gate_only_channel');
only_window = get_metric(R, 'gate_only_window');
vals = [ ...
    never.outlier_pos_rmse - only_hard.outlier_pos_rmse, ...
    never.outlier_pos_rmse - only_relative.outlier_pos_rmse, ...
    never.outlier_pos_rmse - only_channel.outlier_pos_rmse, ...
    never.outlier_pos_rmse - only_window.outlier_pos_rmse];
end

function M = get_metric(R, id)
idx = strcmp({R.metrics.id}, id);
if ~any(idx)
    error('run_src_wrongmatch_credgate_gate_mechanism_ablation:MissingMetric', ...
        'Metric not found: %s', id);
end
M = R.metrics(idx);
end
