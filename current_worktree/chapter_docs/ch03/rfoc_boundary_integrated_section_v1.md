# 第 3 章 RFOC 能力边界整合正文草稿 v1

更新时间：2026-07-05

本文档是在 `rfoc_boundary_writing_draft.md`、`rfoc_formula_landing_draft.md`、`rfoc_writing_evidence_index.md` 和 `literature_matrix.md` 之后形成的整合版正文草稿。目标是把“可直接进入论文”的段落、公式引用、图表引用和文献占位放在同一处，后续再按论文模板统一编号。

当前写作路线采用 T08 结果 B：没有找到稳定的 RFOC 正向性能场景，但已经得到可由实验现象支撑的能力边界。

## 1. 建议小节标题

可选标题：

1. `RFOC 在雷达三维位置量测下的适用边界分析`
2. `量测统计结构对 RFOC 点云继承机制的影响`
3. `从 SAR range-Doppler 到 rho-theta-phi 跟踪量测的迁移验证`

## 2. 整合正文草稿

### 2.1 场景差异与重新验证必要性

本章研究 INS 辅助雷达跟踪场景下 RFOC 的适用边界。系统状态采用 15 维 INS 误差状态，状态定义见式 (3-x1)。雷达基础量测为距离、方位角和俯仰角，即 `rho/theta/phi` 三维位置类量测，量测模型见式 (3-x2) 到式 (3-x3)。该量测形式主要直接约束目标相对位置，而不直接给出速度、姿态和 IMU 零偏信息。

已有北京 SAR/INS 正例中，RFOC 在 `range+Doppler` 量测和匹配区演化条件下表现出明显的 RF-SUF 统计优势，该方法背景可引用 ROCRCKF/RF-SUF 相关文献 [CH03-L001, CH03-L002, CH03-L003]。但 SAR 正例的量测结构并不等价于本章的 `rho/theta/phi` 雷达跟踪量测。`range+Doppler` 量测同时包含距离和径向速度，其形式见式 (3-x4) 到式 (3-x5)，因此不能把 SAR 场景中的 RFOC 收益直接外推到本章。

为避免过度归因，本文将 RFOC 的有效性拆分为一条机制链：RF-SUF 是否产生不同于 CKF 的预测点云；该点云形状是否在当前量测模型中转化为更好的 `Pzz/Pxz/K` 统计；Kalman gain 是否更接近高采样 reference；最终 RMSE、NEES 和 coverage 是否随之改善。只有这条链在机制指标和性能指标上同时闭合，才可以把收益归因于 RFOC。

### 2.2 RFOC 诊断指标

标准 CKF 在预测协方差上重新生成 cubature 点，见式 (3-x6)；RF-SUF 则将上一拍后验点云经过状态传播得到当前预测点云，见式 (3-x7)。两类点云进入同一量测模型后，分别计算量测均值、量测协方差、状态-量测互协方差和 Kalman gain，见式 (3-x8) 到式 (3-x12)。CKF 与 sigma-point 类滤波的基础可引用 [CH03-L005, CH03-L006]。

实验中不直接用单次 RMSE 波动判断 RF 是否有效，而是比较 RF 点云和标准 CKF 点云相对于 high-sample reference 的误差。`e_K^{used}`、`e_K^{std}`、`Kbetter` 和 `Kgain` 的定义见式 (3-x13) 到式 (3-x15)。当 RF 点云在大多数更新上更接近 reference，并且 `Kgain` 为正，才认为存在 RF-SUF 机制苗头。

OC 模块按式 (3-x16) 到式 (3-x17) 对后验协方差进行补偿。本章实验将 OC 与 RF-SUF 分开归因：若 CKF+OC-like 控制也能复现同类一致性改善，则该收益只能写作 OC 或协方差保守化作用，不能写成 RF 点云继承收益。OC/一致性背景可引用 [CH03-L007, CH03-L008]，但需说明这些文献主要来自 SLAM/一致性滤波语境，不等同于本章 RFOC 正例。

### 2.3 可观性与 Fisher 信息边界

为解释量测通道差异，本文使用 Fisher 信息或 pseudo-CRLB 代理分析 `rho/theta/phi`、`rhodot` 和 `range+Doppler` 对状态子空间的约束关系。单帧 Fisher 信息见式 (3-x18)，多帧累计代理见式 (3-x19)，位置和速度子块的 pseudo-CRLB 见式 (3-x20)。统计估计和 CRLB 理论可引用 [CH03-L010]，雷达跟踪评价和量测建模可引用 [CH03-L009]；`range-azimuth-elevation` 雷达跟踪场景可引用 [CH03-L011]，`range-rate` 量测背景可选引用 [CH03-L012]。

需要强调的是，Fisher rank 或 pseudo-CRLB 只能说明信息结构是否具备直接或间接约束能力，不能单独证明 RFOC 有效。RF09 已经显示，即使多视线 `rhodot` 使速度 Fisher rank 提升到 3，RF-SUF-only 仍没有形成更好的 reference `K`。因此，本章将 Fisher/CRLB 放在“解释量测信息结构”的位置，而不是放在“证明 RFOC 性能优势”的位置。

### 2.4 实验链条与主要现象

第一组实验验证纯 `rho/theta/phi` 量测边界。RF00-RF07 分别加入弱角度几何、近距离角度快速变化、低更新率、S-turn 机动、角度分支边界和非线性误差 sigma 传播等压力因素，但 `Kbetter` 基本在 0.5 附近，`Kgain` 接近 0，stress-window RMSE 也未形成稳定改善。该结果说明，在本章基础量测条件下，单纯增加几何压力或机动强度不足以激活 RF-SUF。

第二组实验验证速度通道假设。RF08 加入单站 `rhodot` 后，速度 Fisher rank 从 0 提升到 1；RF09 加入三个分离站位的 `rhodot` 投影后，速度 Fisher rank 提升到 3。但 RF09 经白化 reference 复核后得到明确负结果：`Kbetter=0.031`、`Kgain=-0.355`。这说明“速度可观”不是 RFOC 激活的充分条件。

第三组实验定位失败层面。RF09 shape 诊断显示 RF 点云确实产生形状变化，`sigma_gram_diff=0.164`、`pair_symmetry_err=0.157`，但该形状进入 `rho/theta/phi+3rhodot` 量测统计后，`Pzz/Pxz/K` 的 used-vs-std 差异只有约 `1e-4` 量级，且 Kalman gain 反而更远离 reference。上一拍后验传播 reference 会缓和 RF09 的负结果，但仍不能让 RF-SUF-only 过筛。

第四组实验将 SAR 正例与 RF09 负例放在同一条 shape 链条下对照。clean SAR `range+Doppler` 正例中，RF-SUF-only 的 `Pzz/Pxz/K` used-vs-std 差异达到 `1e-2` 量级，`Kbetter=0.983`、`Kgain=0.587`；RF09 中同类差异约为 `1e-4`，且 `Kgain` 为负。该对照说明，RF 点云形状变化不是充分条件，关键是量测统计结构是否能够把该形状转化为更好的 `Pzz/Pxz/K`。

第五组实验在 tracking runner 中构造 `range+Doppler` 放宽场景。RF10 的 `Kbetter=0.566`、`Kgain=0.116`，并且 `Pzz/Pxz/K` used-vs-std 差异提升到 `1e-1` 量级，是当前第 3 章最强机制苗头。但 RF10 仍未达到 screen 线，也没有形成稳定性能收益。RF11 任意 switching、RF10 简单 R 缩放和 RF12 局部窗口裁剪均未稳定通过筛选。尤其 RF12-b 虽然单次 debug 达到 `Kbetter=0.714`、`Kgain=0.157`，但 10MC screen 回落到 `Kbetter=0.429`、`Kgain=0.099`，RMSE 基本不动。

### 2.5 能力边界结论

综上，本章当前不能写成“RFOC 在 INS + 雷达 `rho/theta/phi` 跟踪场景中稳定优于 CKF”。更稳妥且有实验证据支撑的结论是：RFOC 的 RF-SUF 收益依赖“后验点云传播形状 + 量测非线性统计结构 + 合适几何/匹配区演化”的共同作用。若量测模型不能把 RF 点云形状转化为更准确的 `Pzz/Pxz/K`，则即使速度 Fisher rank 提高，RFOC 也不会自然产生性能优势。

因此，当前第 3 章适合表述为 RFOC 能力边界验证：在纯 `rho/theta/phi` 及简单 `rhodot` 扩展条件下，RFOC 不应作为稳定性能优势主线；`range+Doppler` 是更接近激活条件的方向，但固定单站、任意 switching、简单调 R、局部窗口裁剪、最小 matching-area schedule、单独补齐 SAR 统计和低成本多帧 OC 权重仍不足以形成可交付正例。后续如果继续寻找正向场景，应转向更高保真北京 INS/SAR 链条复核，而不是继续重复 RF10/RF12/RF13/RF14-A 的小变体。

## 3. 建议插入图表

| 位置 | 建议图表 | 来源 |
| --- | --- | --- |
| 2.3 后 | 图 3-x1 多帧可观性代理曲线 | `rfoc_writing_evidence_index.md` 图件索引 |
| 2.4 第三组实验 | 图 3-x2 / 图 3-x3 RF09 shape 诊断与 RMSE | EXP-001 |
| 2.4 第四组实验 | 表 3-x3 SAR 正例 vs RF09 负例 shape 对照 | EXP-002 |
| 2.4 第五组实验 | 图 3-x4 / 图 3-x5 RF10 `range+Doppler` 诊断与 RMSE | EXP-004 |
| 2.4 第五组实验 | 表 3-x6 / 表 3-x7 RF10 profile 与 RF12 复核 | EXP-006 / EXP-007 |
| 2.5 后 | 表 3-x8 最终收束表 | `rfoc_boundary_writing_draft.md` 第 3 节 |

## 4. 仍需补齐

1. 将本文中的式 (3-x*)、表 3-x*、图 3-x* 按论文模板统一编号。
2. 按 `rfoc_citation_landing_map.md` 将 `CH03-Lxxx` 占位替换为最终参考文献编号，并按学校格式统一参考文献大小写和作者缩写。
3. 将关键图从 experiment artifact 整理到论文 figures 目录，并命名成最终图号。
4. 若论文导师要求正向性能实验，只能重新立题做更高保真北京 INS/SAR 链条复核；不要继续 RF10/RF12 同类裁剪、RF13 小变体或 RF14-A 权重微调。
