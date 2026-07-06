# CH03 RF Activation Scenario Registry

更新时间：2026-07-06

| ID | MATLAB `scenario_id` | 默认阶段 | MC | 状态 |
| --- | --- | --- | ---: | --- |
| RF00 | `rf00_baseline` | formal / veloc_like_formal / position_observable_oc_formal / paper_nonpv_oc_formal | 50 | 已运行，负基线成立；VelOC-like 未通过；位置全可观 OC 只支持弱一致性补偿；PaperPVOC/NonPVOC 已核对 |
| RF01 | `rf01_axis_weak_geometry` | screen | 10 | 已运行，未通过 |
| RF02 | `rf02_close_fast_pass` | screen | 10 | 已运行，未通过 |
| RF03 | `rf03_low_rate_ins_drift` | screen | 10 | 已运行，未通过 |
| RF04 | `rf04_maneuver` | screen | 10 | 已运行，未通过 |
| RF05 | `rf05_combined_candidate` | screen/formal | 10/50 | 已跳过：RF01-RF04 无机制苗头 |
| RF06 | `principle_rethink` | rethink | - | 已撰写，并补充 RF07/RF07-b 后复盘 |
| RF07 | `rf07_theory_driven_validation` | screen | 10 | 已运行，未通过 |
| RF07-b | `rf07b_nonlinear_rf_validation` | screen | 10 | 已运行，未通过 |
| RF08 | `rf08_doppler_maneuver` | screen | 10 | 已运行，未通过；边界放宽为 `rho/theta/phi/rhodot` |
| RF09 | `rf09_multi_rhodot_projection` | debug / screen / t05_ref_whitened_screen / t05_shape_screen / t05_postprop_ref_screen | 1 / 10 / 10 / 10 / 10 | 已运行，未通过；速度 Fisher rank 提升到 3，但 RF-SUF-only 仍未激活；T05 reference 白化、shape 诊断和 postprop reference 后负证据更清楚 |
| RF10 | `rf10_range_doppler_only` | debug / screen / t04_rscale0p5_screen / t07_update_profile_screen | 1 / 10 / 10 / 10 | 已运行，未通过但有机制苗头；`range+Doppler` 使 RF-SUF-only `K_gain` 转正且 `Pzz/Pxz/K` 响应显著增强；T04 R 尺度复核未能稳定过线；T07 profile 定位出局部正/负响应时段 |
| RF11 | `rf11_switching_range_doppler` | debug | 1 | 已运行 debug，未通过；任意 switching reference centers 反而削弱 RF10 的量测统计响应 |
| RF12 | `rf12_local_positive_window` | debug | 1 | 已运行 debug，未通过；粗局部正响应窗口有强 `K_gain`，但 `K_better_fraction` 不过线 |
| RF12-b | `rf12b_tight_positive_kernel` | debug / screen | 1 / 10 | 已运行，debug 过线但 screen 未通过；局部正响应不能稳定复现为正例 |
| RF13 | `rf13_sar_matching_proxy` | design / debug / screen | 0 / 1 / 10 | 已运行，未通过；schedule 连通性成立，但 RF-SUF-only 机制指标为负，不应直接 formal |
| RF13-B | `rf13b_sar_matching_stats` | debug / screen | 1 / 10 | 已运行，未通过；full SAR statistics 恢复 `Pzz/K` 响应幅度，但 RF-SUF-only 方向为负 |
| RF14-A | `rf14_multiframe_oc_info` | debug / screen | 1 / 10 | 已运行，未通过；sliding multi-frame information OC 未能相对 CKF+OC-like 形成 RF 可归因收益 |

## 运行入口

```matlab
addpath('/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/code')
Results = run_ch03_rfoc_tracking_smoke(mc_runs, scenario_id, phase);
```

输出目录：

```text
/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/<scenario_id>/<phase>/
```

每个目录至少包含：

- `ch03_rfoc_tracking_smoke_summary.md`
- `ch03_rfoc_tracking_smoke_summary.csv`
- `ch03_rfoc_tracking_smoke_rmse.png`
- `ch03_rfoc_tracking_smoke_diagnostics.png`
- `ch03_rfoc_tracking_geometry.png`
- `<scenario_id>_<phase>_report.md`

## 最近补充实验

### RF09 / `screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf09_multi_rhodot_projection/screen/`
- 目的：在 RF08 单站 `rho/theta/phi/rhodot` 失败后，把一维径向速度放宽为三个分离站位的 `rhodot` 投影，验证“更强速度子空间直接量测”是否足以激活 RF 点云继承。
- 结论：未通过。速度 Fisher rank 从 RF08 的 `1` 提升到 `3`，但 `RF-SUF-only` 仍只有 `K_better_fraction=0.495`、`K_gain≈0`，stress-window 位置/速度 RMSE 与 CKF 基本重合。
- 使用边界：该结果排除“只要速度子空间直接满秩可观，RF-SUF 就会自动激活”。后续应转向 reference 口径、后验传播形状或更接近原 SAR `range + Doppler` 的量测非线性结构，而不是继续单纯堆速度投影。

### RF09 / `t05_ref_whitened_screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf09_multi_rhodot_projection/t05_ref_whitened_screen/`
- 目的：把 tracking runner 的 high-sample Gaussian reference 改成和 SAR 正例一致的“反对称样本 + 样本协方差归一化”口径，检查 RF09 的 `K_better_fraction≈0.5` 是否受 reference 采样噪声影响。
- 结论：未通过，且负证据更强。`RF-SUF-only` 的 `K_better_fraction=0.031`、`K_gain=-0.355`；stress-window 位置/速度 RMSE 仍与 CKF 基本重合。
- 使用边界：后续 RF09 的机制判定应优先引用本阶段结果，而不是原 `screen` 中未白化 reference 下的 `K_better_fraction=0.495`。该复核说明，和 SAR 正例对齐 reference 口径后，RF09 更明确地不支持 RF 点云继承优势。

### RF09 / `t05_shape_screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf09_multi_rhodot_projection/t05_shape_screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/`
- 目的：在 reference 白化后继续定位 RF09 失败层面，检查 RF 点云是否确实形成了区别于 CKF 的传播形状，以及该形状是否进入 `Pzz/Pxz/K`。
- 结论：未通过，但失败层面更清楚。`RF-SUF-only` 的 `sigma_gram_diff=0.164`、`pair_symmetry_err=0.157`，说明 RF 点云确实变形；但 `Pzz/Pxz/K` used-vs-std 差异仅为 `1.55e-4 / 1.49e-4 / 1.98e-4`，并且 `K_better_fraction=0.031`、`K_gain=-0.355`。stress-window RMSE 与 CKF 基本重合。
- 使用边界：该结果排除“RF09 失败只是 RF 点云没有动起来”。后续应比较北京 SAR 正例与 RF09 负例的 shape 链条，而不是继续堆速度投影或只看 Fisher rank。

### SAR 正例对照 / `t05_sar_shape_screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/sar_rf09_shape_contrast/t05_sar_shape_screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-002/`
- 目的：用当前 worktree 的 shadow runner 读取北京 SAR 正例 `SigmaPred`，和 RF09 tracking 负例放到同一条 `Pzz/Pxz/K` shape 链条里。
- 结论：SAR 正例支持 RF-SUF 机制。SAR `RF-SUF-only` 的 `Pzz/Pxz/K` used-vs-std 差异为 `1.432e-02 / 5.093e-03 / 1.885e-02`，`K_better_fraction=0.983`、`K_gain=0.587`；RF09 负例同类差异只有 `1e-4` 量级且 `K_gain=-0.355`。
- 使用边界：该结果支持“量测统计结构决定 RF 点云是否有用”。它不是正式论文主表，但可以作为第三章 RFOC 能力边界的机制证据。

### RF09 / `t05_postprop_ref_screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf09_multi_rhodot_projection/t05_postprop_ref_screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-003/`
- 目的：检查 Gaussian `P_pred` high-sample reference 是否误判 RF 的上一拍后验点云传播目标。
- 结论：未通过，但排除了 reference 主因。RF-SUF-only 的 Gaussian reference 指标为 `K_better_fraction=0.031`、`K_gain=-0.355`；postprop reference 指标为 `K_better_fraction=0.318`、`K_gain=-0.030`，`ESS fraction=0.651`，仍低于筛选线 `0.60 / 0.02`。
- 使用边界：postprop reference 可以作为后续诊断工具，但 RF09 失败不能主要归因于 Gaussian reference 偏向 CKF。下一步应转向 SAR-like 量测结构或能力边界表述。

### RF10 / `screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf10_range_doppler_only/screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/`
- 目的：把 RF08/RF09 的角距量测替换成 SAR-like `range+Doppler` 两维量测，验证量测统计结构是否是 RF 激活边界。
- 结论：未通过，但出现机制苗头。RF-SUF-only 的 `K_better_fraction=0.566`、`K_gain=0.116`，`Pzz/Pxz/K` used-vs-std diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01`，stress-window 位置/速度 RMSE 相对 CKF 小幅改善约 `0.4% / 2.8%`。
- 使用边界：不能写成最终有效场景，但可作为后续局部贡献分析的起点；RF11 与 T04 复核后，不应再盲目加入任意 switching 或简单调 R。

### RF11 / `debug`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf11_switching_range_doppler/debug/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-005/`
- 目的：保留 `range+Doppler`，加入 update-specific switching reference centers，验证 SAR-like 视线 / 匹配区切换是否能把 RF10 机制苗头推过线。
- 结论：未通过，且削弱机制响应。RF-SUF-only `K_better_fraction=0.164`、`K_gain=0.039`，`Pzz/Pxz/K` used-vs-std diff 只有 `5.424e-04 / 4.990e-04 / 3.711e-03`。
- 使用边界：该 proxy 不能代表北京 SAR 匹配区切换的有效机制；任意切换观测站不是 RF10 的直接放大器。

### RF10 / `t04_rscale0p5_screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf10_range_doppler_only/t04_rscale0p5_screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-005/`
- 目的：检查 RF10 接近机制线是否只是 R 尺度问题。
- 结论：未通过。RF-SUF-only 的 `K_better_fraction=0.543`、`K_gain=0.100`，stress-window 位置/速度 RMSE 仅小幅优于 CKF `0.4% / 2.6%`。
- 使用边界：调小 R 不能稳定把 RF10 推过筛选线；调大 R 的 debug 虽有单次 RMSE 改善，但 `K_gain` 为负，不支持 RF 机制激活。

### RF10 / `t07_update_profile_screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf10_range_doppler_only/t07_update_profile_screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-006/`
- 目的：把 RF10 的 `K_better`、`K_gain` 和 `Pzz/Pxz/K` diff 按 update / 几何量展开，找出机制苗头来自哪些局部时段。
- 结论：RF10 全局仍未通过，但局部贡献清楚。top K-gain updates 主要在 `9.6-14.4 s` 接近段，第二次 outage 后 `46.4 s` 也有强正响应；bottom updates 集中在 `20.8-30.4 s`，其中第一次 outage 后恢复段为负。
- 使用边界：该方向已由 RF12/RF12-b 验证，局部窗口裁剪未能稳定通过 screen；后续不应继续整体加压或继续裁剪 RF10。

### RF12-b / `screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf12b_tight_positive_kernel/screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/`
- 目的：把 RF10 的局部正响应核心段截取成短窗口，验证该几何是否能稳定通过机制筛选线。
- 结论：未通过。RF12-b debug 曾达到 `K_better_fraction=0.714`、`K_gain=0.157`，但 10 次 screen 回落到 `K_better_fraction=0.429`、`K_gain=0.099`，stress-window RMSE 基本不动。
- 使用边界：局部窗口裁剪不能作为正例；RF10-RF12 更适合写成“有局部统计响应但不稳定”的能力边界。

### RF13 / `design`

- 设计文档：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/chapters/ch03/rf13_sar_matching_proxy_design.md`
- 目的：把下一轮正向探索从 RF11 的任意 switching 改成真实 SAR 匹配区 proxy：地面 candidate landmark、可见性筛选、离线搭载/选择、每帧单 active landmark 和 `range+Doppler` 量测。
- 当前状态：RF13-A 已完成 runner 实现、1MC debug 和 10MC screen，并归档为 EXP-008。
- 使用边界：RF13-A 是最小 landmark schedule proxy；它没有引入更接近北京正例的 Hz Doppler、`lambda=0.03` 和 landmark_std 等效 `R_eq`，因此只能说明“schedule 形式本身不充分”，不能完全排除 full SAR 统计。

### RF13 / `screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf13_sar_matching_proxy/screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-008/`
- 目的：在 tracking runner 中迁移地面匹配区 schedule 语义，验证它是否比 RF11 任意 switching 更接近北京 SAR 正例。
- 结论：未通过。RF13-A schedule 连通性成立：252 个候选、50 个预加载、14 个 active unique landmarks，switch fraction 为 `0.627`；但 `RF-SUF-only` 只有 `K_better_fraction=0.225`、`K_gain=-0.062`，stress-window RMSE 基本不动。`Pzz/Pxz/K` diff 为 `3.098e-03 / 2.434e-03 / 1.173e-02`，高于 RF11 但远弱于 RF10。
- 使用边界：不能写成 SAR 匹配区正例。它支持新的负边界：匹配区 schedule 形式和切换比例不是充分条件；若还要继续，应单独设计 full SAR statistics proxy，而不是直接把 RF13-A formal 化。

### RF13-B / `screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf13b_sar_matching_stats/screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-009/`
- 目的：在 RF13-A 失败后，补入 full SAR Hz Doppler 和 landmark_std 等效 `R_eq`，验证完整 SAR 统计是否能恢复北京 SAR 正例中的 RF-SUF 机制。
- 结论：未通过。RF13-B 的 `Pzz/Pxz/K` diff 回到 `1.238e-01 / 4.640e-02 / 1.520e-01`，说明量测统计响应幅度恢复到 RF10 量级；但 RF-SUF-only 为 `K_better_fraction=0.167`、`K_gain=-0.136`，stress-window 位置/速度 RMSE 也相对 CKF 略差。
- 使用边界：full SAR statistics 本身仍不足以在当前 tracking runner 中复现北京正例。该结果支持“响应幅度不是充分条件，响应方向和场景耦合也关键”的能力边界。

### RF14-A / `screen`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf14_multiframe_oc_info/screen/`
- 归档目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-010/`
- 目的：在 RF13 线关闭后，验证把 OC 权重从单帧 `H/R/K` 扩展成滑动多帧 Fisher 信息和更新能量记忆，是否能把 RF10 `range+Doppler` 的 RF-SUF 机制苗头转成可归因 RFOC 收益。
- 结论：未通过。`RF-SUF+MultiFrameOC-15D` screen 为 `K_better_fraction=0.487`、`K_gain=0.020`，stress-window 位置/速度 RMSE 相对 CKF 为 `-4.2% / 0.1%`，且相对 `CKF+MultiFrameOC-like-15D` 控制没有收益。
- 使用边界：多帧信息 OC 的一致性变化更像 OC/covariance compensation，不能归因于 RF-SUF 点云继承；后续不应继续微调 RF14-A 权重。

### RF00 / `veloc_like_formal`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf00_baseline/veloc_like_formal/`
- 目的：验证把原匹配区实验中的 VelOC-like 协方差补偿放回单雷达 `rho/theta/phi` 场景后是否有效。
- 结论：未通过。`RF-SUF+VelOC-like-15D` 和 `CKF+VelOC-like-15D` 几乎完全重合，说明主要变化来自协方差补偿而不是 RF 点云继承；相对 CKF，位置 RMSE 恶化约 `1.50%`，速度 RMSE 恶化约 `8.26%`。
- 使用边界：可作为“OC-like 在纯角距量测中会让滤波更保守，但不带来 RMSE 改善”的负结果；不能作为 RF-OC 有效场景写进正向结论。

### RF00 / `position_observable_oc_formal`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf00_baseline/position_observable_oc_formal/`
- 目的：验证位置近全可观时，OC 是否应避开位置块，只对非位置间接更新状态做弱补偿。
- 结论：位置块不应做主 OC。`PosOC` 位置 RMSE 恶化约 `3.51%`、速度 RMSE 恶化约 `12.91%`；`GeomOC` 也恶化。`WeakVelOC` / `IndirectOC` 基本不改变 RMSE，但能把 NEES 和 coverage 拉向更一致。
- 使用边界：该结果支持“纯 `rho/theta/phi` 场景下 OC 可作为弱一致性补偿”，不支持“RF-OC 已经产生精度优势”。

### RF00 / `paper_nonpv_oc_formal`

- 输出目录：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf00_baseline/paper_nonpv_oc_formal/`
- 目的：核对 Cui 2023 原文 OC 权重，并在当前 `rho/theta/phi` 场景中对比 `PaperPVOC` 与 `NonPVOC`。
- 结论：Cui 2023 原文是 position / velocity 权重 `1.01`、attitude / bias 权重 `0`。迁移该设置的 `PaperPVOC` 在当前场景中位置/速度 RMSE 分别恶化约 `6.11%/7.68%`。反向 `NonPVOC` 基本不改变 RMSE，但 NEES 更接近 3。
- 使用边界：`NonPVOC` 可作为一致性修正候选；不能作为 RF-SUF / RF-OC 激活或精度优势证据。
