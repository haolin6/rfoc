# RFOC 后续实验决策矩阵

更新时间：2026-07-06

本文档用于回答：在 T08-B 已经能支撑能力边界写作、但最终模板尚未到位的情况下，如果还要继续做一轮实验，下一步应该做什么，什么不应该再做。

## 1. 当前入口

当前实验结论已经足以支撑能力边界表述：

- RF09 证明多视线 `rhodot` 和速度 Fisher rank 满秩不是充分条件。
- SAR `range+Doppler` 正例与 RF09 负例对照证明，关键在量测统计结构能否利用 RF 点云形状。
- RF10 是最强 tracking proxy 苗头，但没有通过 screen。
- RF11 任意 switching、RF10 简单 R 缩放和 RF12 局部窗口裁剪都不能构成可交付正例。
- RF13-A 最小 SAR matching-area landmark schedule proxy 已完成 EXP-008，schedule 连通性成立但 screen 未通过。
- RF13-B full SAR statistics 必要性复核已完成 EXP-009，`sar_rd + R_eq` 恢复了 `Pzz/K` 响应幅度，但 RF-SUF-only 的响应方向为负，screen 未通过。
- RF14-A sliding multi-frame information OC 已完成 EXP-010，debug 有苗头但 screen 未通过，且相对 CKF+MultiFrameOC-like 控制无 RF 可归因收益。
- T03/T04/T06 的低成本证据表已经补强，足以支撑“不把可观性、R 标量或 OC-alone 写成 RF-SUF 收益”的边界论证。

因此，若目标是尽快完成论文写作，优先级仍是最终模板整合；若目标是最后再找一个正向实验苗头，必须换维度。

## 2. 候选路线对比

| 候选 | 研究问题 | 预期价值 | 成本 | 风险 | 当前建议 |
| --- | --- | --- | --- | --- | --- |
| RF13 真实 SAR 匹配区 proxy | 北京正例中的匹配区语义和 SAR 统计能否在 tracking runner 中复现 | 最高；直接对应正负锚点差异 | 已完成主要必要性复核 | RF13-A/RF13-B 均失败，继续小修会变成追参 | 关闭为负边界，不再继续 RF13 小变体 |
| RF14 多帧 OC / 信息权重 | OC 权重是否应由多帧 Fisher、累计信息或恢复段信息增益驱动 | 已形成低成本负证据 | 已完成 RF14-A | RF14-A debug 苗头不能稳定复现，继续调权重会变成新扫参 | 关闭 RF14-A，不再微调 decay/weight |
| 强机动 independent formal | 补 T03 “强机动三档”缺口 | 中；能补审计完整性 | 中 | 预期不产生 RFOC 正例，只是补洞 | 仅在导师要求 T03 完整时做 |
| Q/R 全地图 | 补 T04 完整敏感性地图 | 低到中 | 中 | 没有新机制苗头时容易变成无效扫参 | 不单独做；只在 RF13/RF14 出现苗头后局部扫 |
| 最终模板整合 | 把当前结论真正变成可提交章节 | 最高；直接完成 T08 | 取决于模板是否到位 | 当前 worktree 无最终模板 | 默认优先级最高 |

## 3. RF13 已执行定义

RF13 已不再按“switching range+Doppler”理解，而是拆成两个层级执行：

```text
RF13-A: SAR matching-area landmark schedule proxy
RF13-B: full SAR statistics necessity check
```

核心原则：

1. 不重复 RF11 的任意 reference station switching。
2. 从北京 SAR/INS 正例中抽取“匹配区如何影响量测中心、几何、Doppler 或可见区域”的语义。
3. 保留 RF10 的 `range+Doppler` 量测统计，因为这是当前 tracking runner 中唯一产生强 `Pzz/Pxz/K` 响应的方向。
4. 必须保留 CKF、RF-SUF-only、RF-SUF+OC 和 CKF+OC-like 控制组，继续隔离 RF 与 OC。
5. 先做 1MC debug，只看机制诊断是否不低于 RF10；再做 10MC screen，满足机制和性能标准后才考虑 50MC formal。

已使用的 phase 命名：

| 阶段 | phase | 目的 |
| --- | --- | --- |
| debug | `rf13_sar_matching_proxy_debug` / `rf13b_sar_matching_stats_debug` | 1MC，验证量测/几何语义和 diagnostics 是否正常 |
| screen | `rf13_sar_matching_proxy_screen` / `rf13b_sar_matching_stats_screen` | 10MC，判断是否值得 formal |
| formal | 未启动 | RF13-A/RF13-B screen 均未通过，因此不进入 formal |

## 4. RF13 通过标准

RF13 debug 只作为连通性检查，不作为结论。RF13 screen 至少需要满足：

- RF-SUF-only `K_better_fraction >= 0.60`；
- RF-SUF-only `K_gain >= 0.02`；
- `Pzz/Pxz/K` 中至少两个统计响应保持 RF10 量级或更强；
- stress-window 位置或速度 RMSE 至少优于 CKF `3%`，且全时段 RMSE 不明显恶化；
- 若 OC 有收益，CKF+OC-like 控制必须用于判断收益是否来自 RF。

若 RF13 screen 失败，应执行回撤：

```text
真实 SAR 匹配区语义仍不能在当前 tracking runner 中稳定激活 RFOC；
当前论文保持能力边界结论，不再继续追逐正向 RFOC 场景。
```

## 4.1 RF13-A 已执行结果

RF13-A 已按上述流程完成 EXP-008：

- debug 1MC：schedule 连通，landmark switch fraction 为 `0.627`；
- screen 10MC：`RF-SUF-only` 的 `K_better_fraction=0.225`、`K_gain=-0.062`；
- `Pzz/Pxz/K` used-vs-std diff 为 `3.098e-03 / 2.434e-03 / 1.173e-02`，高于 RF11 但远弱于 RF10；
- stress-window RMSE 基本没有可交付改善。

因此 RF13-A 没有达到 RF13 screen 通过标准。当前不能进入 formal，也不能写成“真实匹配区 schedule 激活了 RFOC”。它应作为新的负边界：matching-area schedule 形式和切换比例不是充分条件。

## 4.2 RF13-B 已执行结果

RF13-B 已作为 EXP-009 完成，定位是“full SAR statistics 是否是北京正例必要条件”的复核，而不是 RF13-A 的自然升级：

- debug 1MC 后数值链路稳定，schedule switch fraction=`1.000`；
- screen 10MC：RF-SUF-only `K_better_fraction=0.167`、`K_gain=-0.136`；
- `Pzz/Pxz/K` used-vs-std diff 为 `1.238e-01 / 4.640e-02 / 1.520e-01`，恢复到 RF10 的 `1e-1` 量级；
- stress-window 位置/速度 RMSE 相对 CKF 约为 `-1.5% / -0.6%`。

因此 RF13-B 没有达到 screen 通过标准。它提供的新边界是：full SAR Hz Doppler 和 landmark_std 等效 `R_eq` 可以恢复量测统计响应幅度，但不能保证响应方向朝 high-sample reference 改善。RF13 线当前应关闭，不再继续调 schedule、`R_eq` 或 Doppler 尺度来追正例。

## 5. RF14-A 已执行结果

RF14-A 已作为 EXP-010 完成，定位是“多帧信息权重 OC 是否能把 RF10 苗头转成可归因收益”的低成本新机制复核：

- debug 1MC：`RF-SUF+MultiFrameOC` 为 `K_better_fraction=0.590`、`K_gain=0.162`，且 stress RMSE 有单次正信号；
- screen 10MC：`RF-SUF+MultiFrameOC` 回落为 `K_better_fraction=0.487`、`K_gain=0.020`；
- stress-window 位置/速度 RMSE 相对 CKF 为 `-4.2% / 0.1%`；
- 相对 `CKF+MultiFrameOC-like` 控制没有收益，位置和速度 RMSE 都略差。

因此 RF14-A 没有达到 screen 通过标准。它提供的新边界是：即便把 OC 权重从单帧 `H/R/K` 扩展为滑动多帧 Fisher 信息和更新能量记忆，也不能相对 CKF+OC-like 控制形成 RF 可归因收益。RF14-A 线当前应关闭，不再继续调 `decay`、velocity weight 或 indirect weight。

## 6. 当前不再启动的路线

除非用户或导师明确要求，不再启动：

- RF10/RF12 局部正窗口继续裁剪；
- RF11 任意 switching 变体；
- 单独 `R x4`、`R x0.25` 或无新机制苗头的 R 标量扫描；
- 把 RF12-b debug 单次过线扩大成 formal；
- 用现有 OC 权重微调来解释 RF-SUF 收益；
- RF14-A 的 `decay`、velocity weight、indirect weight 小范围扫参。

## 7. 下一步触发条件

默认下一步：

```text
等待或定位最终论文模板，按 rfoc_final_template_migration_packet.md 完成 T08。
```

如果用户要求继续实验，RF13-A/RF13-B/RF14-A 已经完成并分别归档为 EXP-008/EXP-009/EXP-010。下一步不再是实现 RF13-A、补 RF13-B 或调 RF14-A，而是在以下方向中明确选择：

- 更高保真北京链条复核：只在导师要求“必须解释北京正例差异”时启动，应迁移完整 INS/SAR 动力学、candidate selection 和误差结构，而不是继续修改 RF13 tracking proxy。

若目标是论文交付，优先回到最终模板整合。
