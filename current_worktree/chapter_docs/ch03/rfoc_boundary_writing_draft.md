# 第 3 章 RFOC 能力边界正文草稿

更新时间：2026-07-05

本文档把 EXP-007 后的 RFOC 能力边界结论改写为论文正文口径。它比 `rfoc_capability_boundary_statement.md` 更接近正式章节写法，但仍保留实验编号，便于后续回查图表和数据。

配套证据索引：`rfoc_writing_evidence_index.md`。该索引记录建议公式编号、表格编号、图件路径和每段正文对应的证据来源。公式落版草稿见 `rfoc_formula_landing_draft.md`。

## 1. 建议放置位置

建议把本节放在第 3 章实验结果与分析部分，位置在基础场景建模、RFOC 方法说明和 Fisher/CRLB 可观性分析之后。该节的作用不是单独宣称 RFOC 已经取得性能优势，而是说明：当 SAR/INS 中有效的 RFOC 迁移到雷达 `rho/theta/phi` 跟踪量测时，哪些条件被保留，哪些条件导致机制断裂。

建议小节标题可选：

- `3.x RFOC 在雷达三维位置量测下的适用边界分析`
- `3.x 量测统计结构对 RFOC 点云继承机制的影响`
- `3.x 从 SAR range-Doppler 到 rho-theta-phi 跟踪量测的迁移验证`

## 2. 正文草稿

### 2.1 迁移验证的必要性

原 SAR/INS 实验中，RFOC 在 `range+Doppler` 量测和匹配区演化条件下表现出较明显的参考点统计优势。该现象说明，RF 点云继承有可能在非线性量测更新中提供比标准 CKF 重采样点云更接近高采样 reference 的统计积分结果。然而，第 3 章研究的雷达跟踪场景采用 `rho/theta/phi` 三维位置类量测，其信息结构与 SAR `range+Doppler` 不同：前者主要直接约束目标相对位置，后者同时包含距离与径向速度相关信息，并且在 SAR 匹配区切换时会引入更复杂的观测几何变化。

因此，不能将 SAR/INS 中的 RFOC 正例直接外推到当前跟踪场景。本文将 RFOC 的有效性拆分为一条可诊断的机制链：上一拍后验点云经过状态传播形成 RF 点云形状，该点云形状进入当前量测模型后产生 `Pzz/Pxz/K` 统计响应，随后再观察 Kalman gain 是否更接近高采样 reference，并最终检查 RMSE、NEES 和 coverage 是否随之改善。只有当这条链条同时在机制指标和性能指标上闭合时，才能将收益归因于 RFOC。

### 2.2 纯 `rho/theta/phi` 量测下的负结果

在基础 `rho/theta/phi` 跟踪场景中，RF-SUF-only 与标准 CKF 的结果长期接近。RF00-RF07 分别增加弱角度几何、近距离快速角度变化、低更新率、S-turn 机动、角度分支边界以及非线性误差 sigma 传播等压力因素，但 `K_better_fraction` 始终在约 `0.5` 附近，`K_gain` 接近 `0`，stress-window RMSE 也未形成稳定改善。这说明，在当前单雷达三维位置类量测条件下，单纯增加几何压力、机动强度或预测时间，并不足以让 RF 点云继承相对 CKF 形成可观测优势。

OC 子空间实验也给出类似边界。VelOC-like、位置近全可观 OC、PaperPVOC 和 NonPVOC 等变体中，RF 版本与 CKF+OC-like 控制版本高度接近。部分弱非位置 OC 可以改善 NEES 或 coverage，但这种变化更像协方差保守化或一致性修正，不能作为 RF 点云继承带来性能优势的证据。

### 2.3 速度通道不是充分条件

为验证 RFOC 是否主要依赖直接速度量测，实验进一步将量测从 `rho/theta/phi` 扩展到包含 `rhodot` 的形式。RF08 加入单站径向速度后，速度 Fisher rank 从 `0` 提升到 `1`，但 RF-SUF-only 仍未通过机制指标。RF09 进一步加入三个分离站位的 `rhodot` 投影，使速度 Fisher rank 提升到 `3`，但原始 screen 中 RF-SUF-only 仍只有 `K_better_fraction=0.495`、`K_gain≈0`，stress-window 位置和速度 RMSE 与 CKF 基本重合。

这一结果排除了一个重要但容易过度简化的解释：RFOC 的激活并不是只要速度子空间直接可观即可。速度 Fisher rank 的提升只能说明量测对速度方向的信息约束增强，并不能保证 RF 点云传播形状在非线性量测统计中比标准 CKF 点云更优。

### 2.4 reference 与点云形状诊断

为了排除 reference 诊断口径造成假阴性的可能性，后续实验将 tracking runner 的 high-sample Gaussian reference 改为与 SAR 正例一致的反对称样本协方差白化口径。复核后，RF09 的 RF-SUF-only 由原先接近随机的 `K_better_fraction≈0.5` 变为更明确的负结果：`K_better_fraction=0.031`、`K_gain=-0.355`。这说明原 RF09 中接近 0.5 的 better fraction 更可能来自未白化 reference 的采样噪声，而不是 RF 机制苗头。

进一步的 shape 诊断显示，RF09 中 RF 点云并非完全没有变化。RF-SUF-only 的 `sigma_gram_diff=0.164`、`pair_symmetry_err=0.157`，说明 RF 点云相对标准 CKF 点云确实形成了不同的白化几何形状。但这种形状差异进入 `rho/theta/phi+3rhodot` 量测统计后，`Pzz/Pxz/K` 的 used-vs-std 差异只有约 `1e-4` 量级，且 Kalman gain 反而更远离 reference。因此，当前失败不是“RF 点云没有动起来”，而是“RF 点云形状没有被该量测统计结构转化为更好的 `Pzz/Pxz/K`”。

为了进一步检查 reference 是否偏向 CKF，实验又构造上一拍后验传播 reference。该 reference 将 RF09 的负结果从 Gaussian reference 下的 `0.031 / -0.355` 缓和到 `0.318 / -0.030`，但仍低于筛选线。由此可见，reference 口径会影响负结果强度，但不是 RF09 失败的主要原因。

### 2.5 与 SAR `range+Doppler` 正例的对照

将北京 SAR 正例与 RF09 负例放到同一条 shape 诊断链中，可以看到两类量测结构的关键差别。在 clean SAR `range+Doppler` 正例中，RF-SUF-only 的 `Pzz/Pxz/K` used-vs-std 差异达到 `1e-2` 量级，且 `K_better_fraction=0.983`、`K_gain=0.587`。相比之下，RF09 中同类差异只有 `1e-4` 量级，并且 `K_gain` 为负。

这一正负对照说明，RF 点云形状变化本身不是充分条件。只有当量测模型能够把该形状变化放大为更准确的量测协方差、状态-量测互协方差和 Kalman gain 时，RFOC 才可能形成有效收益。SAR `range+Doppler` 量测满足这一条件，而当前 `rho/theta/phi+3rhodot` tracking 场景尚未满足。

### 2.6 `range+Doppler` 放宽实验与后续排除

为了验证上述判断，RF10 将第 3 章 tracking runner 的量测改为 SAR-like `range+Doppler`。该场景中 RF-SUF-only 的 `K_better_fraction=0.566`、`K_gain=0.116`，`Pzz/Pxz/K` used-vs-std diff 提升到 `1e-1` 量级，明显强于 RF09。这说明量测统计结构确实是 RFOC 激活的重要入口；当量测模型换成 `range+Doppler` 后，RF 点云传播形状更容易进入 Kalman gain 统计。

不过，RF10 仍未达到 screen 机制线，也没有形成足够稳定的性能收益。随后三类补救实验进一步收窄了边界。第一，RF11 加入任意 switching reference centers 后，RF-SUF-only 的 `K_better_fraction` 降到 `0.164`，`Pzz/Pxz/K` diff 降到 `1e-3` 量级，说明任意切换观测站并不等价于北京 SAR 中的匹配区演化。第二，RF10 的 R 尺度复核显示，简单缩放量测噪声不能稳定把机制指标推过筛选线。第三，RF10 update-level profile 显示正响应集中在 `9.6-14.4 s` 接近段和 `46.4 s` 恢复点，但 RF12/RF12-b 对这些局部窗口的裁剪复核未能通过 10 次 MC screen。RF12-b 虽然在单次 debug 中达到 `K_better_fraction=0.714`、`K_gain=0.157`，但 10 次 screen 回落到 `0.429 / 0.099`，且 RMSE 基本不动。

因此，`range+Doppler` 和局部几何可以产生 RFOC 机制苗头，但在当前 tracking runner 中仍不足以构造稳定正例。RFOC 的适用条件应更严格地表述为：量测统计结构、几何演化和后验点云传播形状需要共同作用，并稳定地改善 `Pzz/Pxz/K`，而不能只依赖速度通道、任意 switching、R 尺度或局部窗口裁剪中的某一个因素。

### 2.7 本章可得出的边界结论

综合上述实验，本章更适合将 RFOC 写成能力边界验证，而不是正向性能优势证明。当前可以得到三点结论。

第一，在单雷达 `rho/theta/phi` 及简单 `rhodot` 扩展场景下，速度可观性增强并不等价于 RF-SUF 激活。Fisher rank 和 CRLB 类指标可以说明量测信息结构，但不能单独证明 RFOC 有效。

第二，RF 点云传播形状确实会不同于标准 CKF 点云，但形状变化必须经过量测非线性统计结构转化为更好的 `Pzz/Pxz/K`，才可能形成估计性能收益。RF09 的失败和 SAR 正例的成功正好构成这一判断的正负证据链。

第三，当前第 3 章 tracking runner 尚未找到同时满足机制和性能标准的稳定 RFOC 正例。RF10 表明 `range+Doppler` 是更接近 RFOC 激活的方向，但 RF11、R 尺度复核和 RF12 局部窗口复核说明，简单几何切换、噪声调参和窗口裁剪都不足以将该苗头转化为可交付场景。

因此，本文后续若继续沿 RFOC 路线推进，应转向更接近 SAR 匹配区语义的 `range+Doppler` proxy，或重新设计 OC 子空间与多帧可观性权重；若保持当前 `rho/theta/phi` 量测边界，则应将 RFOC 作为机制诊断和一致性边界分析，而不应声称其已经在该场景中稳定优于 CKF。

## 3. 建议配表

正文中建议保留一张收束表，而不是把 RF00-RF12 全部展开。可按如下形式组织：

| 实验组 | 主要目的 | 关键结果 | 结论 |
| --- | --- | --- | --- |
| RF00-RF07 | 基础 `rho/theta/phi` 与几何/机动压力 | `K_better_fraction≈0.5`、`K_gain≈0` | 纯位置类量测下 RF-SUF 未激活 |
| RF08/RF09 | 加入单站/多视线 `rhodot` | 速度 rank 到 `1/3`，但 RF-SUF 仍不过线 | 速度可观不是充分条件 |
| RF09-T05 | reference 与 shape 诊断 | 点云形状变化存在，`Pzz/Pxz/K` 统计不改善 | 失败位置在量测统计转化 |
| SAR-vs-RF09 | 正负对照 | SAR `K_better=0.983`，RF09 为负 | `range+Doppler` 结构能利用 RF 点云 |
| RF10 | tracking `range+Doppler` 放宽 | `K_better=0.566`、`K_gain=0.116` | 有机制苗头但未过筛 |
| RF11/T04/RF12 | switching、R 尺度、局部窗口复核 | 均未稳定通过 | 简单补救路线不足 |

## 4. 正文中应避免的表述

- 避免写“RFOC 在第 3 章场景已经证明有效”。
- 避免写“有 Doppler 或速度可观就能激活 RFOC”。
- 避免把 RF12-b 单次 debug 过线作为正例；必须同时说明 10MC screen 失败。
- 避免把 OC-only 或 CKF+OC-like 复现的收益写成 RF-SUF 贡献。
- 避免把 Fisher rank 或 CRLB 改善直接等价为滤波性能改善。

## 5. 公式、图表和证据索引

后续正式写作时，不再从实验日志临时拼图表。优先使用 `rfoc_writing_evidence_index.md` 中的建议编号：

- 公式：式 (3-x1) 到式 (3-x10)，覆盖状态、量测、RF 点云传播、`Pzz/Pxz/K`、`K_better_fraction/K_gain`、OC 补偿和 Fisher proxy。
- 表格：表 3-x1 到表 3-x8，覆盖任务审计、量测通道、shape 诊断、reference、OC 归因、RF10 profile、RF12 复核和最终收束。
- 图件：图 3-x1 到图 3-x8，优先使用多帧可观性代理、RF09 shape 诊断、RF10 诊断和 RF12-b screen 诊断图。
- 公式正文：优先使用 `rfoc_formula_landing_draft.md`，该文档已把状态、量测、RF-SUF、reference 指标、OC 和 Fisher proxy 分组整理。
