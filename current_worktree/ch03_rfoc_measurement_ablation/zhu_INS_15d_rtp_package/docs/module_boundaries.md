# 模块边界

这个新包按 `zhu_INS` 的 15 维 INS/SAR 形式整理，原文件不被修改或删除。

- `main.m`：唯一入口，执行候选滤波器筛选。
- `config/default_15d_package_config.m`：蒙特卡洛次数、场景、粗差模型、发散阈值和筛选数量。
- `src/generate_zhu_ins_scene.m` 等：15维 INS/SAR 数据生成与量测生成模块。
- `src/precompute_fixed_landmark_history.m`：每次蒙特卡洛先固定匹配区选择，保证各滤波器在同一匹配区序列上比较。
- `src/run_zhu_ins_filter.m`：稳定滤波接口，签名为 `[Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg)`。
- `src/run_zhu_ins_filter_rocrckf.m`：CKF、Huber、ROCRCKF、DualR、DCS、Geometry、FixedLag 等 15维滤波机制实现。
- `src/get_candidate_filter_registry_15d.m`：原六维滤波器到15维机制的候选映射。
- `src/run_filter_screening_15d.m`：20次蒙特卡洛运行、发散检查、RMSE统计、筛选和报告。
- `results/latest/`：最新结果、RMSE图和 MAT 文件。
- `experiment_history/`：编号归档实验记录。

当前默认保留上限为 6 个机制。
