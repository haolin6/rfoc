function ResultsSet = run_src_rocrckf_credgate_outlier_suite(mc_runs)
% RUN_SRC_ROCRCKF_CREDGATE_OUTLIER_SUITE Compact SRC robust-filter suite.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

script_dir = fileparts(mfilename('fullpath'));
filter_ids = { ...
    'ckf_15d', ...
    'huber_ckf_15d', ...
    'rckf_rfoc_15d', ...
    'rocrckf_credgate_15d'};

Scenarios = scenario_defs();
ResultsSet = repmat(struct('id', '', 'description', '', 'results', []), 1, numel(Scenarios));

for s = 1:numel(Scenarios)
    Scenario = Scenarios(s);
    opts = struct();
    opts.filter_ids = filter_ids;
    opts.omit_filter_ids = {};
    opts.output_suffix = ['rocrckf_credgate_', Scenario.id];
    opts.num_load = 50;
    opts.measurement_scenario = Scenario.measurement_scenario;
    opts.outlier_model = Scenario.outlier_model;
    opts.outlier_sigma_scale = Scenario.outlier_sigma_scale;
    opts.outlier_mean_shift = Scenario.outlier_mean_shift;

    fprintf('\n=== SRC scenario %d/%d: %s ===\n', s, numel(Scenarios), Scenario.id);
    ResultsSet(s).id = Scenario.id;
    ResultsSet(s).description = Scenario.description;
    ResultsSet(s).results = plot_src_retained_filter_rmse(mc_runs, opts);
end

mat_file = fullfile(script_dir, 'src_rocrckf_credgate_outlier_suite_results.mat');
md_file = fullfile(script_dir, 'src_rocrckf_credgate_outlier_suite_summary.md');
save(mat_file, 'ResultsSet');
write_suite_summary(md_file, ResultsSet);
fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', md_file);
end

function Scenarios = scenario_defs()
Scenarios = repmat(make_scenario('', '', '', '', 1, [0; 0]), 1, 8);
Scenarios(1) = make_scenario('clean', 'clean reference', ...
    'clean', 'variance_burst', 1.0, [0; 0]);
Scenarios(2) = make_scenario('variance_sigma3', ...
    'zero-mean variance burst, sigma x3', ...
    'outlier_only', 'variance_burst', 3.0, [0; 0]);
Scenarios(3) = make_scenario('mean_shift_range_r30', ...
    'range-only mean shift, +30 m', ...
    'outlier_only', 'mean_shift', 1.0, [30; 0]);
Scenarios(4) = make_scenario('mean_shift_doppler_d200', ...
    'doppler-only mean shift, +200 in doppler channel', ...
    'outlier_only', 'mean_shift', 1.0, [0; 200]);
Scenarios(5) = make_scenario('mean_shift_r30_d200', ...
    'range and doppler mean shift, +30 m and +200 doppler-channel value', ...
    'outlier_only', 'mean_shift', 1.0, [30; 200]);
Scenarios(6) = make_scenario('mean_shift_range_r50', ...
    'range-only mean shift, +50 m', ...
    'outlier_only', 'mean_shift', 1.0, [50; 0]);
Scenarios(7) = make_scenario('mean_shift_doppler_d333', ...
    'doppler-only mean shift, +333 in doppler channel', ...
    'outlier_only', 'mean_shift', 1.0, [0; 333]);
Scenarios(8) = make_scenario('mean_shift_r50_d333', ...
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

function write_suite_summary(md_file, ResultsSet)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC ROCRCKF-credGate 粗差场景精选评测\n\n');
fprintf(fid, '- 生成时间：%s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf(fid, '- 精选算法：`CKF-15D / Huber-CKF-15D / RCKF-RFOC-15D / ROCRCKF-credGate-15D`\n');
fprintf(fid, '- 评测场景：`src/main.m` 几何，50 个 `greedy_rec` 离线匹配区，20 次 Monte Carlo。\n');
fprintf(fid, '- 分段 RMSE 只在 SAR 更新帧上统计；whole/final RMSE 沿用全时间轴统计。\n\n');

for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    ms = R.measurement_summary;
    fprintf(fid, '## %s\n\n', ResultsSet(s).id);
    fprintf(fid, '- 说明：%s\n', ResultsSet(s).description);
    fprintf(fid, '- 量测场景：`%s`，粗差模型：`%s`，sigma倍率：%.6g，均值偏移：`[%.6g; %.6g]`。\n', ...
        ms.measurement_scenario, ms.outlier_model, ms.outlier_sigma_scale, ...
        ms.outlier_mean_shift(1), ms.outlier_mean_shift(2));
    fprintf(fid, '- 分段更新数：clean=%d，outlier=%d，recovery=%d。\n\n', ...
        ms.num_clean_updates, ms.num_outlier_updates, ms.num_recovery_updates);

    fprintf(fid, '| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |\n');
    fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|\n');
    for i = 1:numel(R.metrics)
        M = R.metrics(i);
        fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
            M.display_name, M.whole_pos_rmse, M.whole_vel_rmse, ...
            M.outlier_pos_rmse, M.outlier_vel_rmse, ...
            M.recovery_pos_rmse, M.recovery_vel_rmse, ...
            M.final_pos_rmse, M.final_vel_rmse);
    end
    fprintf(fid, '\n');
end

fprintf(fid, '## 对 CKF 的位置 RMSE 改善\n\n');
fprintf(fid, '| Scenario | target phase | CKF pos | ROCRCKF-credGate pos | improvement |\n');
fprintf(fid, '|---|---|---:|---:|---:|\n');
for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    ckf = R.metrics(strcmp({R.metrics.id}, 'ckf_15d'));
    cred = R.metrics(strcmp({R.metrics.id}, 'rocrckf_credgate_15d'));
    if strcmp(ResultsSet(s).id, 'clean')
        phase = 'whole';
        ckf_pos = ckf.whole_pos_rmse;
        cred_pos = cred.whole_pos_rmse;
    else
        phase = 'outlier';
        ckf_pos = ckf.outlier_pos_rmse;
        cred_pos = cred.outlier_pos_rmse;
    end
    fprintf(fid, '| %s | %s | %.6g | %.6g | %.6g |\n', ...
        ResultsSet(s).id, phase, ckf_pos, cred_pos, ckf_pos - cred_pos);
end
end
