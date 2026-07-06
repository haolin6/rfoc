function ReportFiles = write_filter_screening_report_15d(Results)
% WRITE_FILTER_SCREENING_REPORT_15D Write Chinese reports and lab log.

docs_dir = Results.package_cfg.docs_dir;
latest_dir = Results.package_cfg.results_latest_dir;
history_dir = Results.package_cfg.experiment_history_dir;
artifacts_dir = Results.package_cfg.artifacts_dir;
ensure_dir(docs_dir);
ensure_dir(latest_dir);
ensure_dir(history_dir);
ensure_dir(artifacts_dir);

main_report = fullfile(docs_dir, 'filter_screening_report.md');
all_report = fullfile(docs_dir, 'all_filter_candidates.md');
module_doc = fullfile(docs_dir, 'module_boundaries.md');
readme_file = fullfile(Results.package_cfg.package_root, 'README.md');

write_main_report(main_report, Results);
write_all_candidates(all_report, Results);
write_module_doc(module_doc, Results);
write_readme(readme_file, Results);
[exp_dir, exp_id] = archive_experiment(Results, main_report, all_report);
write_experiment_log(fullfile(history_dir, 'experiment_log.md'), Results, exp_dir, exp_id);

ReportFiles = struct();
ReportFiles.main_report = main_report;
ReportFiles.all_candidates = all_report;
ReportFiles.module_boundaries = module_doc;
ReportFiles.readme = readme_file;
ReportFiles.experiment_dir = exp_dir;
end

function write_main_report(path_name, Results)
fid = open_utf8(path_name);
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '# 15维 INS/SAR 滤波器筛选报告\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- 蒙特卡洛次数：%d\n', Results.package_cfg.mc_runs);
fprintf(fid, '- 场景：%s\n', strjoin(Results.package_cfg.measurement_scenarios, ', '));
fprintf(fid, '- 粗差模型：%s，sigma scale = %.3g\n\n', ...
    Results.package_cfg.base_config.measurement.outlier_model, ...
    Results.package_cfg.base_config.measurement.outlier_sigma_scale);

fprintf(fid, '## 最终保留滤波器\n\n');
selected = Results.selection.selected_exec_indices;
if isempty(selected)
    fprintf(fid, '本次没有滤波器满足全部运行不发散的保留条件，需要先处理失败原因。\n\n');
else
    fprintf(fid, '| 滤波器 | 来源 | 筛选分数 | 说明 |\n');
    fprintf(fid, '|---|---:|---:|---|\n');
    for i = 1:numel(selected)
        idx = selected(i);
        Def = Results.exec_registry(idx);
        fprintf(fid, '| %s | %s | %.4f | %s |\n', ...
            Def.display_name, Def.family, Results.selection.score(idx), Def.port_note);
    end
    fprintf(fid, '\n');
end

fprintf(fid, '## RMSE 汇总\n\n');
for s = 1:numel(Results.scenarios)
    S = Results.scenarios(s);
    fprintf(fid, '### %s\n\n', S.name);
    fprintf(fid, '| 滤波器 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 平均RF fallback帧 | fallback比例 | 失败次数 |\n');
    fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|\n');
    rows = selected;
    if isempty(rows)
        rows = 1:numel(S.exec_metrics);
    end
    for i = 1:numel(rows)
        M = S.exec_metrics(rows(i));
        fprintf(fid, '| %s | %s | %.6g | %.6g | %s | %s | %.3g | %.3g | %d |\n', ...
            M.display_name, M.status, M.whole_pos_rmse, M.whole_vel_rmse, ...
            fmt_num(M.outlier_pos_rmse), fmt_num(M.outlier_vel_rmse), ...
            M.rf_predict_fallback_count_mean, M.rf_predict_fallback_fraction, M.failed_runs);
    end
    fprintf(fid, '\n');
end

fprintf(fid, '## RMSE 图\n\n');
if isfield(Results, 'figure_files')
    for i = 1:numel(Results.figure_files)
        [~, name, ext] = fileparts(Results.figure_files{i});
        fprintf(fid, '- [%s](../results/latest/%s%s)\n', [name, ext], name, ext);
    end
else
    fprintf(fid, '- 图会在筛选脚本完成后写入 `results/latest/`。\n');
end
fprintf(fid, '\n');

fprintf(fid, '## 发散检查\n\n');
has_failure = false;
for s = 1:numel(Results.scenarios)
    S = Results.scenarios(s);
    for e = 1:numel(S.exec_metrics)
        M = S.exec_metrics(e);
        if M.failed_runs > 0
            has_failure = true;
            fprintf(fid, '- `%s` / `%s`：失败 %d 次。示例：%s\n', ...
                S.name, M.display_name, M.failed_runs, first_failure(M));
        end
    end
end
if ~has_failure
    fprintf(fid, '本次候选机制在 %d 个场景、%d 次蒙特卡洛下均未触发发散阈值或运行异常。\n', ...
        numel(Results.scenarios), Results.package_cfg.mc_runs);
end
fprintf(fid, '\n');

fprintf(fid, '## 筛选口径\n\n');
fprintf(fid, '筛选场景为 `%s`；指标包括全程位置/速度 RMSE；若场景含粗差窗口，则同时统计粗差窗口内位置/速度 RMSE。', ...
    strjoin(Results.package_cfg.measurement_scenarios, '`, `'));
fprintf(fid, '有运行异常、非有限状态、位置/速度误差超过阈值或协方差迹超过阈值的机制不进入最终保留列表。\n');
end

function write_all_candidates(path_name, Results)
fid = open_utf8(path_name);
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '# 全部候选滤波器与15维移植关系\n\n');
fprintf(fid, '本表保留了原根目录六维滤波器的来源文件，并说明它们在 15 维 INS/SAR 误差状态中的等价机制。多个六维算法若落到同一 15 维机制，会共享一次蒙特卡洛运行结果。\n\n');
fprintf(fid, '| 候选名 | 来源 | 15维执行机制 | 源文件 | 移植说明 |\n');
fprintf(fid, '|---|---:|---|---|---|\n');
for i = 1:numel(Results.registry)
    Def = Results.registry(i);
    fprintf(fid, '| %s | %s | %s | %s | %s |\n', ...
        Def.display_name, Def.family, Def.execution_key, strjoin(Def.source_files, '<br>'), Def.port_note);
end
fprintf(fid, '\n## 全部候选结果\n\n');
for s = 1:numel(Results.scenarios)
    S = Results.scenarios(s);
    fprintf(fid, '### %s\n\n', S.name);
    fprintf(fid, '| 候选名 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 平均RF fallback帧 | fallback比例 | 失败次数 |\n');
    fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|\n');
    for i = 1:numel(S.algorithm_metrics)
        M = S.algorithm_metrics(i);
        fprintf(fid, '| %s | %s | %.6g | %.6g | %s | %s | %.3g | %.3g | %d |\n', ...
            M.display_name, M.status, M.whole_pos_rmse, M.whole_vel_rmse, ...
            fmt_num(M.outlier_pos_rmse), fmt_num(M.outlier_vel_rmse), ...
            M.rf_predict_fallback_count_mean, M.rf_predict_fallback_fraction, M.failed_runs);
    end
    fprintf(fid, '\n');
end
end

function write_module_doc(path_name, Results)
fid = open_utf8(path_name);
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '# 模块边界\n\n');
fprintf(fid, '这个新包按 `zhu_INS` 的 15 维 INS/SAR 形式整理，原文件不被修改或删除。\n\n');
fprintf(fid, '- `main.m`：唯一入口，执行候选滤波器筛选。\n');
fprintf(fid, '- `config/default_15d_package_config.m`：蒙特卡洛次数、场景、粗差模型、发散阈值和筛选数量。\n');
fprintf(fid, '- `src/generate_zhu_ins_scene.m` 等：15维 INS/SAR 数据生成与量测生成模块。\n');
fprintf(fid, '- `src/precompute_fixed_landmark_history.m`：每次蒙特卡洛先固定匹配区选择，保证各滤波器在同一匹配区序列上比较。\n');
fprintf(fid, '- `src/run_zhu_ins_filter.m`：稳定滤波接口，签名为 `[Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg)`。\n');
fprintf(fid, '- `src/run_zhu_ins_filter_rocrckf.m`：CKF、Huber、ROCRCKF、DualR、DCS、Geometry、FixedLag 等 15维滤波机制实现。\n');
fprintf(fid, '- `src/get_candidate_filter_registry_15d.m`：原六维滤波器到15维机制的候选映射。\n');
fprintf(fid, '- `src/run_filter_screening_15d.m`：20次蒙特卡洛运行、发散检查、RMSE统计、筛选和报告。\n');
fprintf(fid, '- `results/latest/`：最新结果、RMSE图和 MAT 文件。\n');
fprintf(fid, '- `experiment_history/`：编号归档实验记录。\n\n');
fprintf(fid, '当前默认保留上限为 %d 个机制。\n', Results.package_cfg.selection_max_keep);
end

function write_readme(path_name, Results)
fid = open_utf8(path_name);
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '# zhu_INS 15维滤波器筛选代码包\n\n');
fprintf(fid, '这是一个独立整理的新代码包，目标是按 `zhu_INS` 的 15 维 INS/SAR 场景重跑并筛选滤波器。原始 `zhu_INS` 和根目录滤波器文件不会被修改。\n\n');
fprintf(fid, '## 运行\n\n');
fprintf(fid, '在 MATLAB 中执行：\n\n');
fprintf(fid, '```matlab\n');
fprintf(fid, "cd('%s')\n", Results.package_cfg.package_root);
fprintf(fid, 'Results = main();\n');
fprintf(fid, '```\n\n');
fprintf(fid, '默认执行 %d 次蒙特卡洛，场景为 `%s`。\n\n', ...
    Results.package_cfg.mc_runs, strjoin(Results.package_cfg.measurement_scenarios, '`, `'));
fprintf(fid, '## 输出\n\n');
fprintf(fid, '- `docs/filter_screening_report.md`：筛选后的保留滤波器、RMSE表、发散检查。\n');
fprintf(fid, '- `docs/all_filter_candidates.md`：全部候选和六维到十五维的移植关系。\n');
fprintf(fid, '- `results/latest/selected_rmse_clean.png`：筛选滤波器 clean 场景位置/速度全程 RMSE。\n');
fprintf(fid, '- `results/latest/selected_rmse_outlier_only.png`：筛选滤波器粗差场景位置/速度全程 RMSE。\n');
fprintf(fid, '- `experiment_history/experiment_log.md`：编号实验记录。\n');
end

function [exp_dir, exp_id] = archive_experiment(Results, main_report, all_report)
artifacts_root = Results.package_cfg.artifacts_dir;
ensure_dir(artifacts_root);
listing = dir(fullfile(artifacts_root, 'EXP-*'));
max_id = 0;
for i = 1:numel(listing)
    tokens = regexp(listing(i).name, '^EXP-(\d+)$', 'tokens', 'once');
    if ~isempty(tokens)
        max_id = max(max_id, str2double(tokens{1}));
    end
end
exp_id = max_id + 1;
exp_name = sprintf('EXP-%03d', exp_id);
exp_dir = fullfile(artifacts_root, exp_name);
ensure_dir(exp_dir);
copyfile(main_report, fullfile(exp_dir, 'filter_screening_report.md'));
copyfile(all_report, fullfile(exp_dir, 'all_filter_candidates.md'));
save(fullfile(exp_dir, 'filter_screening_15d_results.mat'), 'Results');
if isfield(Results, 'figure_files')
    for i = 1:numel(Results.figure_files)
        if exist(Results.figure_files{i}, 'file') == 2
            [~, name, ext] = fileparts(Results.figure_files{i});
            copyfile(Results.figure_files{i}, fullfile(exp_dir, [name, ext]));
        end
    end
end
end

function write_experiment_log(path_name, Results, exp_dir, exp_id)
if exist(path_name, 'file') ~= 2
    fid = open_utf8(path_name);
    fprintf(fid, '# 实验记录\n\n');
    fclose(fid);
end
fid = fopen(path_name, 'a', 'n', 'UTF-8');
if fid < 0
    error('Cannot open experiment log: %s', path_name);
end
cleanup = onCleanup(@() fclose(fid));
exp_name = sprintf('EXP-%03d', exp_id);
fprintf(fid, '## %s：15维 INS/SAR 滤波器筛选\n\n', exp_name);
fprintf(fid, '- 实验目的：把根目录六维滤波器按机制重写到 `zhu_INS` 的15维 INS/SAR 场景，并和已有15维滤波器一起筛选。\n');
fprintf(fid, '- 改动内容：新增独立代码包、候选注册表、固定匹配区公平比较、%d次蒙特卡洛统计、发散检查和筛选报告。\n', ...
    Results.package_cfg.mc_runs);
fprintf(fid, '- 结果归档：[%s](artifacts/%s)，主报告为 [filter_screening_report.md](artifacts/%s/filter_screening_report.md)。\n', exp_name, exp_name, exp_name);
if isfield(Results, 'figure_files')
    for i = 1:numel(Results.figure_files)
        [~, name, ext] = fileparts(Results.figure_files{i});
        fprintf(fid, '  - 图：[%s%s](artifacts/%s/%s%s)\n', name, ext, exp_name, name, ext);
    end
end
fprintf(fid, '- 结论：最终保留的机制为 %s。筛选依据同时包含全程位置/速度 RMSE 与粗差窗口位置/速度 RMSE。\n', ...
    strjoin(Results.selection.selected_display_names, '，'));
if isempty(Results.selection.disqualified_exec_indices)
    fprintf(fid, '- 发散检查：未发现候选机制触发非有限状态、阈值发散或运行异常。\n');
else
    fprintf(fid, '- 发散检查：存在被剔除机制，详见主报告的“发散检查”小节。\n');
end
fprintf(fid, '- 对推理链的影响：后续应以筛选出的15维机制作为可替换滤波层，避免再用六维 GPS bias 结果代表 INS/SAR 场景。\n');
fprintf(fid, '- 建议下一步：如果要继续优化，只在保留机制内做小范围参数诊断。\n\n');
end

function fid = open_utf8(path_name)
fid = fopen(path_name, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot open file for writing: %s', path_name);
end
end

function ensure_dir(path_name)
if exist(path_name, 'dir') ~= 7
    mkdir(path_name);
end
end

function s = fmt_num(x)
if isfinite(x)
    s = sprintf('%.6g', x);
else
    s = 'NA';
end
end

function s = first_failure(M)
if isempty(M.failure_messages)
    s = '无详细信息';
else
    s = M.failure_messages{1};
end
end
