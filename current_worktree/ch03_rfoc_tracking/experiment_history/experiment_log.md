# 第 3 章 tracking RFOC 实验记录

## EXP-001：RF09 T05 点云形状诊断

- 实验目的：在 RF09 多视线 `rho/theta/phi+3rhodot` 已经排除“速度 Fisher rank 满秩即可激活 RF”之后，继续检查 RF-SUF 失败到底是因为 RF 点云没有产生形状差异，还是产生了差异但没有转化为更好的 `Pzz/Pxz/K`。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 shape 诊断字段：`sigma_gram_diff`、`sigma_pair_symmetry_err`、`pzz_used_std_diff`、`pxz_used_std_diff`、`k_used_std_diff`；同时把这些字段写入 CSV、summary 和 report。
- 运行设置：先跑 `t05_shape_debug` 1 次 MC 验证链路，再跑 `t05_shape_screen` 10 次 MC；量测为主雷达 `rho/theta/phi` 加三个分离站位 `rhodot`，reference 为 256 对反对称 Gaussian 样本并做样本协方差白化。
- 结果归档：[EXP-001](artifacts/EXP-001)。
  - Debug summary：[t05_shape_debug/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-001/t05_shape_debug/ch03_rfoc_tracking_smoke_summary.md)
  - Screen summary：[t05_shape_screen/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_summary.md)
  - Screen report：[t05_shape_screen/rf09_multi_rhodot_projection_t05_shape_screen_report.md](artifacts/EXP-001/t05_shape_screen/rf09_multi_rhodot_projection_t05_shape_screen_report.md)
  - 图：[t05_shape_screen/ch03_rfoc_tracking_smoke_rmse.png](artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_rmse.png)
  - 图：[t05_shape_screen/ch03_rfoc_tracking_smoke_diagnostics.png](artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_diagnostics.png)
- 关键结果：10 次 MC 下，`RF-SUF-only` 的 `sigma_gram_diff=0.164`、`pair_symmetry_err=0.157`，说明 RF 点云确实产生了非 CKF 的传播形状；但 `Pzz/Pxz/K` used-vs-std 差异只有 `1.55e-4 / 1.49e-4 / 1.98e-4`，而 reference 诊断仍为 `K_better_fraction=0.031`、`K_gain=-0.355`。
- 结论：RF09 的失败不是“RF 点云完全没变”，而是“RF 点云变了，但在当前 `rho/theta/phi+3rhodot` 量测统计中没有变成更接近 high-sample reference 的 `K`，反而稳定更差”。因此继续堆速度投影或只看 Fisher rank 的价值很低。
- 对推理链的影响：T05 第一轮已经排除了未白化 Gaussian reference 噪声，T05 第二轮进一步把失败位置缩到“RF 后验传播形状与当前 tracking 量测统计不匹配”。下一步应把北京 SAR 正例的相同 shape 指标取出来做正负对照，或设计上一拍后验传播 reference，而不是继续在 RF09 上调小参数。
- 建议下一步：优先做 SAR 正例与 RF09 负例的 `SigmaDyn/Pzz/Pxz/K` shape 对照。

## EXP-002：SAR 正例 vs RF09 负例 shape 链条对照

- 实验目的：把北京 SAR/INS 正例和 RF09 tracking 负例放到同一条 shape 诊断链上，判断 RF 作用是否来自“点云形状存在”本身，还是来自量测统计结构能否利用这种点云形状。
- 改动内容：新增 `run_ch03_sar_rf09_shape_contrast.m`；复制北京项目 `run_zhu_ins_filter_rocrckf.m` 到当前 worktree 的 `sar_shape_patch`，仅新增 `SigmaPred_history` 和 `SigmaDynResidual_history` 记录，未修改北京项目源文件。
- 运行设置：SAR 正例为 clean SAR/INS `range + Doppler`；只跑 CKF-15D 与 RF-SUF-only-15D；10 次 MC，512 个反对称 Gaussian reference samples；自动读取 RF09 `t05_shape_screen` 负锚点指标。
- 结果归档：[EXP-002](artifacts/EXP-002)。
  - Screen summary：[t05_sar_shape_screen/sar_rf09_shape_contrast_summary.md](artifacts/EXP-002/t05_sar_shape_screen/sar_rf09_shape_contrast_summary.md)
  - CSV：[t05_sar_shape_screen/sar_shape_metrics.csv](artifacts/EXP-002/t05_sar_shape_screen/sar_shape_metrics.csv)
  - 复现脚本：[run_ch03_sar_rf09_shape_contrast.m](artifacts/EXP-002/run_ch03_sar_rf09_shape_contrast.m)
- 关键结果：SAR 正例 `RF-SUF-only` 的 `Pzz/Pxz/K` used-vs-std 差异为 `1.432e-02 / 5.093e-03 / 1.885e-02`，`K_better_fraction=0.983`、`K_gain=0.587`。RF09 负例的同类差异只有 `1.55e-4 / 1.49e-4 / 1.98e-4`，且 `K_better_fraction=0.031`、`K_gain=-0.355`。
- 结论：RF 点云形状本身不是充分条件；SAR `range + Doppler` 的非线性统计结构能把 RF 点云转化为更接近 high-sample reference 的 `Pzz/Pxz/K`，而 RF09 `rho/theta/phi+3rhodot` 不能。当前第三章若仍坚持 tracking 量测结构，需要改变 reference/量测设计或算法逻辑，而不是继续堆速度投影。
- 对推理链的影响：T05 的主假设从“RF 点云是否变形”进一步收缩为“量测统计结构是否能利用 RF 点云变形”。这为论文里的算法逻辑提供了可表述现象：正例和负例的差别不在 Fisher rank，而在 RF 点云到 `Pzz/Pxz/K` 的统计响应强度和方向。
- 建议下一步：先把该逻辑整理进状态文档和 findings；后续若继续实验，应做上一拍后验传播 reference 或更接近 SAR `range + Doppler` 的第 3 章量测设计。

## EXP-003：RF09 T05 postprop reference 诊断

- 实验目的：验证 RF09 负结果是否由 Gaussian `P_pred` high-sample reference 口径造成；如果 RFOC 的真实目标是继承上一拍后验点云形状，那么上一拍后验传播 reference 可能会比 Gaussian reference 更公平。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 postprop reference 诊断旁路。该旁路为每个 filter 维护高采样参考点云，预测时传播并匹配到 `P_pred`，更新后用量测似然重要性重采样并匹配到后验 `P`；滤波本身的 `K/P/SigmaPost` 更新不改变。新增 `postref_pzz/pxz/k_*` 和 `postref_eff_sample_size` 指标，并写入 CSV、summary 和 report。
- 运行设置：先跑 `t05_postprop_ref_debug` 1 次 MC 验证链路，再跑 `t05_postprop_ref_screen` 10 次 MC；量测仍为 RF09 的主雷达 `rho/theta/phi` 加三个分离站位 `rhodot`；Gaussian reference 和 postprop reference 并排输出。
- 结果归档：[EXP-003](artifacts/EXP-003)。
  - Debug summary：[t05_postprop_ref_debug/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-003/t05_postprop_ref_debug/ch03_rfoc_tracking_smoke_summary.md)
  - Screen summary：[t05_postprop_ref_screen/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-003/t05_postprop_ref_screen/ch03_rfoc_tracking_smoke_summary.md)
  - Screen report：[t05_postprop_ref_screen/rf09_multi_rhodot_projection_t05_postprop_ref_screen_report.md](artifacts/EXP-003/t05_postprop_ref_screen/rf09_multi_rhodot_projection_t05_postprop_ref_screen_report.md)
  - 图：[t05_postprop_ref_screen/ch03_rfoc_tracking_smoke_rmse.png](artifacts/EXP-003/t05_postprop_ref_screen/ch03_rfoc_tracking_smoke_rmse.png)
  - 图：[t05_postprop_ref_screen/ch03_rfoc_tracking_smoke_diagnostics.png](artifacts/EXP-003/t05_postprop_ref_screen/ch03_rfoc_tracking_smoke_diagnostics.png)
- 关键结果：10 次 MC 下，`RF-SUF-only` 的 Gaussian reference 结果仍为 `K_better_fraction=0.031`、`K_gain=-0.355`；postprop reference 下变为 `K_better_fraction=0.318`、`K_gain=-0.030`，`ESS fraction=0.651`。stress-window 位置/速度 RMSE 仍与 CKF 基本重合，OC 变体的变化仍可由 CKF+OC-like 控制解释。
- 结论：postprop reference 会把 RF09 负结果从“明显负”缓和为“接近但仍未过线”，但没有让 RF-SUF-only 通过机制筛选标准 `0.60 / 0.02`。由于 ESS 没有严重退化，该负结果不应主要归因于重采样退化。因此，Gaussian `P_pred` reference 不是 RF09 失败的主要解释；当前 `rho/theta/phi+3rhodot` 量测统计仍没有把 RF 点云形状转化为更好的 `K`。
- 对推理链的影响：T05 reference 疑问已经基本收窄。RF09 的问题不只是“reference 尺子偏向 CKF”，而是当前 tracking 量测结构对 RF 点云形状的统计响应仍太弱、方向仍不利。下一步应转向更接近 SAR `range + Doppler` 的第 3 章量测设计，或把当前 tracking 量测写成能力边界负例。
- 建议下一步：设计 SAR-like 第 3 章量测场景，优先复现 SAR 正例中 `Pzz/Pxz/K` 对 RF 点云的强统计响应。

## EXP-004：RF10 SAR-like `range+Doppler` 两维量测 screen

- 实验目的：在 EXP-003 排除 reference 口径主因后，验证“更接近 SAR 的 `range + Doppler` 量测统计结构”是否能把 RF 点云形状转化为更强的 `Pzz/Pxz/K` 响应。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 `rd` 量测模型和 `rf10_range_doppler_only` 场景；同时把量测角度 residual/mean 从硬编码第 2、3 维改成 `cfg.angle_indices`，避免 `range+Doppler` 的 Doppler 维被错误 wrap。
- 运行设置：先跑 RF10 `debug` 1 次 MC，再跑 RF10 `screen` 10 次 MC；为防共享量测函数改动影响旧场景，额外跑 RF09 `angle_indices_regression` 1 次 MC。RF10 保留 RF08/RF09 的 S-turn、outage、非线性 RF propagation 和雷达位置，只把量测改成单站 `range+Doppler`。
- 结果归档：[EXP-004](artifacts/EXP-004)。
  - Debug summary：[debug/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-004/debug/ch03_rfoc_tracking_smoke_summary.md)
  - Screen summary：[screen/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_summary.md)
  - Screen report：[screen/rf10_range_doppler_only_screen_report.md](artifacts/EXP-004/screen/rf10_range_doppler_only_screen_report.md)
  - RF09 regression summary：[angle_indices_regression/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-004/angle_indices_regression/ch03_rfoc_tracking_smoke_summary.md)
  - 图：[screen/ch03_rfoc_tracking_smoke_rmse.png](artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_rmse.png)
  - 图：[screen/ch03_rfoc_tracking_smoke_diagnostics.png](artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_diagnostics.png)
- 关键结果：10 次 MC 下，RF10 `RF-SUF-only` 的 `K_better_fraction=0.566`、`K_gain=0.116`，接近但未达到 screen 机制线 `0.60 / 0.02`；`Pzz/Pxz/K` used-vs-std diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01`，比 RF09 的 `1e-4` 量级强很多。stress-window 位置/速度 RMSE 相对 CKF 改善约 `0.4% / 2.8%`，NEES/coverage 也比 CKF 更接近合理区间，但性能收益仍偏弱。RF09 回归 smoke 中 RF-SUF-only 仍为 `K_better_fraction=0.033`、`K_gain=-0.444`，说明量测 residual 泛化没有破坏旧场景。
- 结论：RF10 不是通过场景，但它是当前第 3 章 tracking runner 里最强的 RFOC 机制苗头。该结果支持“量测统计结构是关键边界”：仅把 `rho/theta/phi+3rhodot` 改为 `range+Doppler`，就能把 RF 点云对 `Pzz/Pxz/K` 的响应从 `1e-4` 提升到 `1e-1` 量级，并让 `K_gain` 转正。
- 对推理链的影响：当时判断下一步不应退回继续堆速度 rank，而应在 RF10 基础上加入 SAR-like 视线/匹配区切换或多地标几何变化，检查是否能把 `K_better_fraction` 从 `0.566` 推过 `0.60`，并把 stress RMSE 收益推到更明确的水平；该方向已由 EXP-005 的 RF11 debug 和 T04 R 尺度复核继续收缩。
- 建议下一步：设计 RF11，保留 `range+Doppler`，加入 SAR-like 几何/匹配区切换。

## EXP-005：RF11 switching 与 RF10 R 尺度复核

- 实验目的：在 RF10 已出现机制苗头但未过线后，验证两个自然解释：一是固定单站是否限制了 RF 激活，加入 SAR-like 视线 / 匹配区 switching 是否能增强机制；二是 RF10 是否只是被 R 尺度卡在筛选线附近。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 update-specific `radar_position` 支持和 RF11 `switching_range_doppler` 场景；同时新增 `range+Doppler` 场景的 phase modifier，支持 `rscale0p5`、`rscale2`、`rscale4` 噪声尺度复核。滤波器和 RF-SUF 后验重构公式未改。
- 运行设置：RF11 `debug` 1 次 MC；RF10 `t04_rscale0p5_debug` 1 次 MC、`t04_rscale2_debug` 1 次 MC、`t04_rscale0p5_screen` 10 次 MC。
- 结果归档：[EXP-005](artifacts/EXP-005)。
  - RF11 debug summary：[rf11_debug/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-005/rf11_debug/ch03_rfoc_tracking_smoke_summary.md)
  - RF10 `R x0.5` screen summary：[rf10_t04_rscale0p5_screen/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-005/rf10_t04_rscale0p5_screen/ch03_rfoc_tracking_smoke_summary.md)
  - RF10 `R x0.5` screen report：[rf10_t04_rscale0p5_screen/rf10_range_doppler_only_t04_rscale0p5_screen_report.md](artifacts/EXP-005/rf10_t04_rscale0p5_screen/rf10_range_doppler_only_t04_rscale0p5_screen_report.md)
  - RF10 `R x2` debug report：[rf10_t04_rscale2_debug/rf10_range_doppler_only_t04_rscale2_debug_report.md](artifacts/EXP-005/rf10_t04_rscale2_debug/rf10_range_doppler_only_t04_rscale2_debug_report.md)
- 关键结果：RF11 switching debug 中，RF-SUF-only 只有 `K_better_fraction=0.164`、`K_gain=0.039`，`Pzz/Pxz/K` used-vs-std diff 降到 `5.424e-04 / 4.990e-04 / 3.711e-03`，远弱于 RF10 的 `1e-1` 量级。RF10 `R x0.5` 单次 debug 曾达到 `0.656 / 0.301`，但 10 次 screen 回落为 `K_better_fraction=0.543`、`K_gain=0.100`，stress-window 位置/速度 RMSE 仅小幅优于 CKF `0.4% / 2.6%`。RF10 `R x2` debug 的 RF-SUF-only 虽有单次 stress RMSE 改善，但机制指标为 `0.443 / -0.254`。
- 结论：任意 switching 有效观测站不是 RF10 的直接放大器，反而可能破坏 `range+Doppler` 对 RF 点云的统计响应；简单缩放 R 也不能把 RF10 稳定推过机制筛选线。RF10 的边界更像“特定量测统计结构有响应，但响应方向和稳定性不够”，不是单一几何切换或 R 尺度问题。
- 对推理链的影响：T02 的几何变化不能再写成“切换越强越好”，必须区分北京 SAR 匹配区切换的真实定义和 tracking runner 中随意切换 reference station 的 proxy。T04 初步排除“R 标量调一下即可过线”。下一步应围绕 RF10 做局部时段 / 几何贡献分析，或做更贴近北京 SAR 匹配区语义的切换，而不是继续盲目调 R。
- 建议下一步：优先分析 RF10 中哪些 update 贡献了 `K_better_fraction` 和 `K_gain`，按高贡献/低贡献时段对比几何、range、Doppler、outage 恢复段，再决定是做局部窗口场景、Q 尺度复核，还是回到北京 SAR 匹配区定义重建更可信的 switching proxy。

## EXP-006：RF10 update-level / geometry-level 贡献分析

- 实验目的：在 EXP-005 排除“任意 switching”和“简单 R 缩放”后，回到 RF10 本体，分析 RF-SUF-only 的正 `K_gain` 到底来自哪些 update、几何量和 outage/stress 时段。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 update-level profile 输出。该输出把已有 `diag_out` 中的 reference、shape、Fisher 指标按时刻聚合，并写入 `ch03_rfoc_tracking_update_profile.csv/md`；不改变滤波更新、RF-SUF 重构或实验参数。
- 运行设置：先跑 `t07_update_profile_debug` 1 次 MC 验证输出，再跑 `t07_update_profile_screen` 10 次 MC；场景仍为 RF10 单站 `range+Doppler`。
- 结果归档：[EXP-006](artifacts/EXP-006)。
  - Profile summary：[t07_update_profile_screen/ch03_rfoc_tracking_update_profile.md](artifacts/EXP-006/t07_update_profile_screen/ch03_rfoc_tracking_update_profile.md)
  - Profile CSV：[t07_update_profile_screen/ch03_rfoc_tracking_update_profile.csv](artifacts/EXP-006/t07_update_profile_screen/ch03_rfoc_tracking_update_profile.csv)
  - Screen report：[t07_update_profile_screen/rf10_range_doppler_only_t07_update_profile_screen_report.md](artifacts/EXP-006/t07_update_profile_screen/rf10_range_doppler_only_t07_update_profile_screen_report.md)
- 关键结果：10 次 MC profile screen 保持 RF10 全局结果：RF-SUF-only `K_better_fraction=0.566`、`K_gain=0.116`。逐 update profile 显示，top K-gain updates 主要集中在 `9.6-14.4 s` 的接近段，`range≈1814-2410 m`、`rhodot≈-136 到 -107 m/s`；第二次 outage 后 `46.4 s` 也有强正响应，`K_better_fraction=1.000`、per-update `K_gain=0.599`。负响应集中在 `20.8-30.4 s`，其中第一次 outage 后恢复段 `29.6-30.4 s` 的 per-update `K_gain≈-0.68 到 -0.70`。stress window 和 outage recovery 的整体分组均值并不强，mean per-update `K_gain` 分别只有 `0.008` 和 `0.032`。
- 结论：RF10 的机制苗头不是全局 `range+Doppler`、stress window 或 outage recovery 自动带来的，而是来自局部几何 / 时段组合。正响应段与负响应段在 range/rhodot 演化上有明显分离，后续实验应围绕正响应局部窗口设计，而不是继续整体加压。
- 对推理链的影响：当前能力边界进一步收窄为：“`range+Doppler` 是必要入口之一，但只有某些 range/rhodot 几何演化段会让 RF 点云继承变成更好的 `K` 统计”。这给下一步提供了更具体的设计方向：构造 RF12 局部窗口候选，围绕 `9.6-14.4 s` 接近段或 `46.4 s` 恢复点拉长/重复正响应几何，并避开 `20.8-30.4 s` 的负响应几何。
- 建议下一步：当时建议设计 RF12 local-positive-window 场景，优先把 RF10 的 `9.6-14.4 s` 正响应几何扩展成更长 stress window；该方向已由 EXP-007 复核，未能稳定通过 screen。

## EXP-007：RF12 local-positive-window 复核

- 实验目的：验证 EXP-006 定位出的 RF10 局部正响应几何，能否通过截取 / 平移成短窗口场景后稳定通过机制筛选线。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 `truth_time_offset`，用于从 RF10 的指定时刻继续同一 S-turn acceleration phase；新增 RF12 local-positive-window 和 RF12-b tight-positive-kernel 两个场景。滤波器、RF-SUF 重构和量测模型不变。
- 运行设置：RF12 `debug` 1 次 MC；RF12-b `debug` 1 次 MC；RF12-b `screen` 10 次 MC。RF12 从 RF10 `t=4.8s` 状态开始，RF12-b 从 RF10 `t=12.0s` 状态开始。
- 结果归档：[EXP-007](artifacts/EXP-007)。
  - RF12 debug report：[rf12_debug/rf12_local_positive_window_debug_report.md](artifacts/EXP-007/rf12_debug/rf12_local_positive_window_debug_report.md)
  - RF12-b debug report：[rf12b_debug/rf12b_tight_positive_kernel_debug_report.md](artifacts/EXP-007/rf12b_debug/rf12b_tight_positive_kernel_debug_report.md)
  - RF12-b screen report：[rf12b_screen/rf12b_tight_positive_kernel_screen_report.md](artifacts/EXP-007/rf12b_screen/rf12b_tight_positive_kernel_screen_report.md)
  - RF12-b screen profile：[rf12b_screen/ch03_rfoc_tracking_update_profile.md](artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_update_profile.md)
- 关键结果：RF12 debug 的 RF-SUF-only 为 `K_better_fraction=0.438`、`K_gain=0.416`，说明粗局部窗口仍有强 `K_gain` 但 better fraction 不过线。RF12-b debug 曾达到 `K_better_fraction=0.714`、`K_gain=0.157`，但 10 次 screen 回落到 `K_better_fraction=0.429`、`K_gain=0.099`；stress-window 位置/速度 RMSE 相对 CKF 约为 `-0.1% / 0.0%`。
- 结论：局部正响应窗口不能稳定复现为第 3 章正例。RF10/RF12 共同说明：`range+Doppler` 和特定 range/rhodot 几何会产生正 `K_gain`，但在当前 tracking runner 中 `K_better_fraction` 不稳定，也没有可靠性能收益。
- 对推理链的影响：不应继续无限缩短窗口来挑选过线片段。当前可以把 RF10-RF12 写成能力边界证据：RFOC 有可观察的局部统计响应，但尚不能作为稳定优势场景。若继续探索，应换维度，例如初始协方差 / reference 采样稳定性，或回到北京 SAR 匹配区定义构建更真实 proxy。
- 建议下一步：进入回撤/缩圆：整理 RF10-RF12 的能力边界表述，或选择一个新维度做最后一轮验证，而不是继续裁剪 RF10 轨迹。

## EXP-008：RF13 SAR matching-area landmark schedule proxy

- 实验目的：在 RF11 任意 switching 失败、RF12 局部窗口不稳定之后，验证北京 SAR/INS 正例中的“地面匹配区 schedule”语义是否能在 tracking runner 中复现 RF-SUF 机制优势。重点不是再做任意站位切换，而是让每个 `range+Doppler` 更新对应一个预加载地面 landmark / matching area。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 `rf13_sar_matching_proxy` 场景和 `measurement_station_mode='landmark_schedule'`；根据真值轨迹生成候选地面 landmark 网格，按近似 `range+Doppler` Fisher 信息量预加载 50 个候选，并为每个 radar update 选择一个 active landmark。报告和 update profile 新增 active landmark index、visible count、switch flag、switch/keep 分组等诊断。
- 运行设置：先跑 RF13-A `debug` 1 次 MC 检查 schedule 连通性，再跑 RF13-A `screen` 10 次 MC。RF13-A 仍复用 runner 现有 m/s `rd` 两维量测和固定 R；尚未引入 SAR Hz Doppler、`lambda=0.03` 或 landmark_std 等效 `R_eq`。
- 结果归档：[EXP-008](artifacts/EXP-008)。
  - Debug report：[rf13_debug/rf13_sar_matching_proxy_debug_report.md](artifacts/EXP-008/rf13_debug/rf13_sar_matching_proxy_debug_report.md)
  - Debug profile：[rf13_debug/ch03_rfoc_tracking_update_profile.md](artifacts/EXP-008/rf13_debug/ch03_rfoc_tracking_update_profile.md)
  - Screen summary：[rf13_screen/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-008/rf13_screen/ch03_rfoc_tracking_smoke_summary.md)
  - Screen report：[rf13_screen/rf13_sar_matching_proxy_screen_report.md](artifacts/EXP-008/rf13_screen/rf13_sar_matching_proxy_screen_report.md)
  - Screen profile：[rf13_screen/ch03_rfoc_tracking_update_profile.md](artifacts/EXP-008/rf13_screen/ch03_rfoc_tracking_update_profile.md)
  - 图：[rf13_screen/ch03_rfoc_tracking_geometry.png](artifacts/EXP-008/rf13_screen/ch03_rfoc_tracking_geometry.png)
  - 图：[rf13_screen/ch03_rfoc_tracking_smoke_diagnostics.png](artifacts/EXP-008/rf13_screen/ch03_rfoc_tracking_smoke_diagnostics.png)
- 关键结果：RF13-A schedule 连通性成立：252 个候选、50 个预加载、14 个 active unique landmarks，landmark switch fraction 为 `0.627`，达到设计要求的 `0.6-0.9`。但 10 次 MC screen 中，`RF-SUF-only` 只有 `K_better_fraction=0.225`、`K_gain=-0.062`，stress-window 位置 RMSE 相对 CKF 基本不变，速度 RMSE 仅约 `0.6%` 小幅改善。`Pzz/Pxz/K` used-vs-std diff 为 `3.098e-03 / 2.434e-03 / 1.173e-02`，高于 RF11 的 `1e-3` 量级，但远低于 RF10 的 `1e-1` 量级。
- 结论：最小地面 landmark schedule proxy 未能复现北京 SAR/INS 中 RF-SUF 的强正机制。它证明“匹配区 schedule 形式”和“切换比例”本身仍不是充分条件；在没有 full SAR Doppler Hz 统计、look-angle/beam 可见性和 landmark_std 等效 R 的情况下，RF 点云形状虽然进入了 `Pzz/Pxz/K`，但方向仍不利，`K_gain` 为负。
- 对推理链的影响：RF13-A 进一步缩小了能力边界：RF10 的正苗头不能通过简单 ground landmark schedule 放大；RF11 的失败也不能完全归咎于“没有 matching-area 名字”。当前若严格按 RF13 设计 gate，不应直接进入 RF13-B，除非我们明确把 RF13-B 作为“完整 SAR 统计是否是必要条件”的新一轮验证，而不是 RF13-A 的自然升级。
- 建议下一步：默认回到能力边界写作和最终模板整合；若仍继续实验，需单独设计 RF13-B 的 `sar_rd + R_eq + SAR 视场可见性`，并在实验前说明它是在检验“完整 SAR 统计是否必要”，不是延续已失败的 RF13-A。后续已按该新问题完成 EXP-009，结论仍为负。

## EXP-009：RF13-B full SAR statistics 必要性复核

- 实验目的：在 RF13-A 证明 matching-area schedule 形式不充分之后，验证 RF13-A 未包含的 full SAR statistics 是否是北京 SAR/INS 正例的必要条件。重点检查 Hz Doppler、`lambda=0.03` 和 landmark_std 等效 `R_eq` 是否能恢复 RF-SUF 的正向机制。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 `sar_rd` 量测模型和 `rf13b_sar_matching_stats` 场景；量测改为 `rho=||landmark-p||`、`fd=(2/lambda)v^Tu`；滤波和仿真均按 update 计算 `R_eq=diag([sigma_R^2,sigma_fd^2])+landmark_std^2 J_lmJ_lm^T`。profile 新增 `fd_hz`、`R trace`、`R_11/R_22` 等诊断。
- 运行设置：RF13-B `debug` 1 次 MC，随后因数值稳定且 `Pzz/K` diff 回到 `1e-1` 量级，继续跑 RF13-B `screen` 10 次 MC。默认参数为 `sigma_R=3 m`、`sigma_fd=20 Hz`、`lambda=0.03 m`、`landmark_std=8 m`，沿用 RF13-A 的 landmark schedule 框架。
- 结果归档：[EXP-009](artifacts/EXP-009)。
  - Debug report：[rf13b_debug/rf13b_sar_matching_stats_debug_report.md](artifacts/EXP-009/rf13b_debug/rf13b_sar_matching_stats_debug_report.md)
  - Debug profile：[rf13b_debug/ch03_rfoc_tracking_update_profile.md](artifacts/EXP-009/rf13b_debug/ch03_rfoc_tracking_update_profile.md)
  - Screen summary：[rf13b_screen/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-009/rf13b_screen/ch03_rfoc_tracking_smoke_summary.md)
  - Screen report：[rf13b_screen/rf13b_sar_matching_stats_screen_report.md](artifacts/EXP-009/rf13b_screen/rf13b_sar_matching_stats_screen_report.md)
  - Screen profile：[rf13b_screen/ch03_rfoc_tracking_update_profile.md](artifacts/EXP-009/rf13b_screen/ch03_rfoc_tracking_update_profile.md)
  - 图：[rf13b_screen/ch03_rfoc_tracking_geometry.png](artifacts/EXP-009/rf13b_screen/ch03_rfoc_tracking_geometry.png)
  - 图：[rf13b_screen/ch03_rfoc_tracking_smoke_diagnostics.png](artifacts/EXP-009/rf13b_screen/ch03_rfoc_tracking_smoke_diagnostics.png)
- 关键结果：RF13-B schedule 更激进，8 个 active unique landmarks，switch fraction=`1.000`。RF-SUF-only 的 `Pzz/Pxz/K` used-vs-std diff 为 `1.238e-01 / 4.640e-02 / 1.520e-01`，说明 full SAR statistics 确实把 RF 点云到量测统计的响应放回 RF10 的 `1e-1` 量级。但 RF-SUF-only screen 机制仍失败：`K_better_fraction=0.167`、`K_gain=-0.136`。stress-window 位置/速度 RMSE 相对 CKF 分别约为 `-1.5% / -0.6%`，NEES/coverage 也没有形成 RF-SUF-only 优势。
- 结论：full SAR statistics 能恢复“响应幅度”，但没有恢复“响应方向”。这说明北京 SAR/INS 正例的 RF-SUF 优势不只是 Hz Doppler、landmark_std `R_eq` 和 matching-area schedule 的简单组合；当前 tracking runner 的动力学、状态误差结构、候选匹配区选择流程或 reference 对照仍与北京正例存在关键差异。
- 对推理链的影响：EXP-009 把能力边界进一步缩到“量测统计响应幅度仍不充分”。现在可以更有力地写：RF 点云是否有效不仅取决于量测统计能否放大差异，还取决于这种差异是否朝更接近 reference 的方向变化。RF13-B 的负结果也说明继续在 tracking runner 中追逐 SAR proxy 的性价比变低。
- 建议下一步：默认回到论文能力边界收口；若继续实验，应转向 RF14 多帧 OC / 信息权重新机制，而不是继续调 RF13 的 schedule 或 R 标量。后续已按该方向完成 EXP-010，结论仍为负。

## EXP-010：RF14-A sliding multi-frame information OC 复核

- 实验目的：在 RF13-A/B 已关闭为负边界后，验证 RF10 `range+Doppler` 中已经存在的 RF-SUF 统计苗头是否只是缺少更合理的 OC 权重。具体问题是：把 OC 权重从单次 update 的 `H/R/K` 扩展为最近多帧 Fisher 信息和更新能量的滑动记忆，能否把 RF10 的 `K` 机制苗头转化为可归因的 RFOC 性能收益。
- 改动内容：在 `run_ch03_rfoc_tracking_smoke.m` 中新增 `rf14_multiframe_oc_info` 场景，沿用 RF10 的轨迹、`range+Doppler`、outage 和 nonlinear RF propagation；新增 `RF-SUF+MultiFrameOC-15D` 与 `CKF+MultiFrameOC-like-15D` 两个算法变体。MultiFrameOC 使用 `Ibar_k=decay*Ibar_{k-1}+diag(H^T R^{-1}H)` 和 `Ebar_k=decay*Ebar_{k-1}+diag(KRK^T)./diag(P_post)` 生成速度/间接状态 OC 权重，位置块默认不补偿。
- 运行设置：先跑 RF14-A `debug` 1 次 MC，确认 16 个算法变体正常输出且 MultiFrameOC 的 OC trace 非零；debug 中 `RF-SUF+MultiFrameOC` 的 `K_better_fraction=0.590`、`K_gain=0.162`，相对 CKF 与 CKF+MultiFrameOC-like 均有单次 RMSE 正信号，因此继续跑 RF14-A `screen` 10 次 MC。
- 结果归档：[EXP-010](artifacts/EXP-010)。
  - Debug report：[rf14_debug/rf14_multiframe_oc_info_debug_report.md](artifacts/EXP-010/rf14_debug/rf14_multiframe_oc_info_debug_report.md)
  - Debug summary：[rf14_debug/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-010/rf14_debug/ch03_rfoc_tracking_smoke_summary.md)
  - Screen report：[rf14_screen/rf14_multiframe_oc_info_screen_report.md](artifacts/EXP-010/rf14_screen/rf14_multiframe_oc_info_screen_report.md)
  - Screen summary：[rf14_screen/ch03_rfoc_tracking_smoke_summary.md](artifacts/EXP-010/rf14_screen/ch03_rfoc_tracking_smoke_summary.md)
  - Screen profile：[rf14_screen/ch03_rfoc_tracking_update_profile.md](artifacts/EXP-010/rf14_screen/ch03_rfoc_tracking_update_profile.md)
  - 图：[rf14_screen/ch03_rfoc_tracking_smoke_diagnostics.png](artifacts/EXP-010/rf14_screen/ch03_rfoc_tracking_smoke_diagnostics.png)
  - 图：[rf14_screen/ch03_rfoc_tracking_smoke_rmse.png](artifacts/EXP-010/rf14_screen/ch03_rfoc_tracking_smoke_rmse.png)
- 关键结果：RF14-A screen 未通过。`RF-SUF+MultiFrameOC-15D` 的 `K_better_fraction=0.487`、`K_gain=0.020`，没有达到 screen 机制线；stress-window 位置/速度 RMSE 相对 CKF 的增益为 `-4.2% / 0.1%`。与归因控制 `CKF+MultiFrameOC-like-15D` 相比，RF 版本也没有收益：stress position 为 `416.075 m` vs `407.202 m`，stress velocity 为 `21.398 m/s` vs `21.360 m/s`。NEES/coverage 有一定保守化改善，但 CKF control 同样改善，且 RF 版本不更好。
- 结论：RF14-A 的 debug 苗头不能稳定复现。把 OC 权重改成滑动多帧信息记忆，并不能把 RF10 的 RF-SUF 统计苗头转化为可交付 RFOC 性能优势；screen 中的主要一致性改善仍更像 OC/covariance compensation，而不是 RF-SUF 点云继承。
- 对推理链的影响：EXP-010 关闭了一个低成本新机制方向：现有 tracking runner 中，问题不只是 OC 权重“太单帧”。即便 MultiFrameOC 让权重更平滑，RF-SUF+OC 仍不能相对 CKF+OC-like 形成优势。当前更应坚持 T08-B 能力边界结论；若继续实验，不能继续微调 RF14-A 权重，而应转向更高保真北京链条复核，或停止实验进入正式写作。
- 建议下一步：默认回到论文能力边界收口；若必须继续实验，应先重读北京完整 INS/SAR pipeline，确认 candidate selection、误差状态和 reference 差异，而不是继续调 MultiFrameOC 权重。
