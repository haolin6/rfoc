# 第 3 章 RFOC 能力边界写作证据索引

更新时间：2026-07-05

本文档为 `rfoc_boundary_writing_draft.md` 和 `rfoc_boundary_manuscript_section_v1.md` 服务，目标是把已有实验材料转成论文写作可直接引用的公式、表格、图件和证据路径。早期编号为建议编号，正式落版版已在 `rfoc_boundary_manuscript_section_v1.md` 中整理为式 (3-1) 到式 (3-15)、图 3-1 到图 3-8。

## 1. 建议公式索引

| 建议编号 | 公式内容 | 放置位置 | 备注 |
| --- | --- | --- | --- |
| 式 (3-x1) | 15 维 INS 误差状态：`x=[delta p^T, delta v^T, delta theta^T, delta b_g^T, delta b_a^T]^T` | 场景建模 | 与 runner 状态顺序一致 |
| 式 (3-x2) | 雷达 `rho/theta/phi` 量测：`h(p)=[rho, theta, phi]^T`，其中 `rho=||p-r||`、`theta=atan2(y-r_y,x-r_x)`、`phi=atan2(z-r_z,sqrt((x-r_x)^2+(y-r_y)^2))` | 量测模型 | 需在正文中统一角度定义 |
| 式 (3-x3) | `range+Doppler/rhodot` 量测：`h_rd(p,v)=[rho, rhodot]^T`，`rhodot=(p-r)^T(v-v_r)/||p-r||` | 量测通道边界 | RF10/RF12 的 SAR-like tracking proxy 使用 |
| 式 (3-x4) | RF 点云传播：`X^-_{RF,k}=f(X^+_{RF,k-1})`，标准 CKF 点云：`X^-_{CKF,k}=sqrt(P^-_k) xi_i` | RFOC 方法 | 用于解释 RF 点云继承与 CKF 重采样差别 |
| 式 (3-x5) | 量测统计积分：`zbar=sum w_i h(X_i^-)`，`Pzz=sum w_i(z_i-zbar)(z_i-zbar)^T`，`Pxz=sum w_i(x_i-xbar)(z_i-zbar)^T` | 机制诊断 | 对应 `Pzz/Pxz/K` 统计响应 |
| 式 (3-x6) | Kalman gain：`K=Pxz(Pzz+R)^(-1)` | 机制诊断 | `K` 是 RF 是否改善 reference 的核心指标 |
| 式 (3-x7) | reference 误差：`e_K^{used}=||K_used-K_ref||_F/||K_ref||_F`，`e_K^{std}=||K_std-K_ref||_F/||K_ref||_F` | 机制指标 | `Pzz/Pxz` 同理 |
| 式 (3-x8) | `K_better_fraction=mean(e_K^{used}<e_K^{std})`，`K_gain=(e_K^{std}-e_K^{used})/e_K^{std}` | 机制指标 | 和实验报告字段一致 |
| 式 (3-x9) | OC 补偿：`Delta E = W^(1/2) K R K^T W^(1/2)`，`P^+_{OC}=P^+ + Delta E` | OC 子空间 | 当前实现口径；引用 Cui 2023 时需说明原文权重 |
| 式 (3-x10) | 单帧 Fisher：`I_1=H^T R^{-1}H`；多帧 proxy：`I_N=sum_k J_k^T R^{-1}J_k` | 可观性分析 | 只作为信息结构解释，不作为 RF 有效证明 |

## 2. 建议表格索引

| 建议编号 | 表名 | 内容 | 证据来源 |
| --- | --- | --- | --- |
| 表 3-x1 | 第 3 章 RFOC 边界任务完成审计表 | T00-T08 完成 / 边界关闭 / 部分完成状态 | `rfoc_task_completion_audit.md` |
| 表 3-x2 | 量测通道边界对照表 | `rho/theta/phi`、单站 `rhodot`、多视线 `rhodot`、`range+Doppler` 的 `K_better_fraction/K_gain/RMSE` | `rf_activation_findings.md`、EXP-004、EXP-006 |
| 表 3-x3 | RF 点云 shape 诊断正负对照表 | RF09 vs SAR `range+Doppler` 的 `sigma_gram_diff`、`Pzz/Pxz/K` diff、`K_better_fraction/K_gain` | EXP-001、EXP-002 |
| 表 3-x4 | reference 口径复核表 | RF09 Gaussian reference vs postprop reference | EXP-003 |
| 表 3-x5 | OC 子空间归因隔离表 | VelOC-like、WeakVelOC、IndirectOC、PaperPVOC、NonPVOC 与 CKF+OC-like 控制 | `position_observable_oc_analysis.md`、`paper_oc_weight_check_and_nonpv_validation.md` |
| 表 3-x6 | RF10 局部贡献 profile 表 | top/bottom K-gain update、range、rhodot、stress/recovery 标记 | EXP-006 `ch03_rfoc_tracking_update_profile.md` |
| 表 3-x7 | RF12 局部窗口复核表 | RF12 debug、RF12-b debug、RF12-b screen 结果 | EXP-007 README 与 reports |
| 表 3-x8 | 最终收束表 | RF00-RF12 的压缩版结论：假设、关键结果、边界判断 | `rfoc_boundary_writing_draft.md` 第 3 节 |

## 3. 建议图件索引

| 建议编号 | 图名 | 路径 | 用途 |
| --- | --- | --- | --- |
| 图 3-x1 | 多帧可观性代理曲线 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/observability_proxy/ch03_multiframe_observability_proxy.png` | 说明单帧速度不可直接观测，多帧动态传播可累积速度信息 |
| 图 3-x2 | RF09 shape screen 诊断图 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | 说明 RF09 中 RF 点云形状变化没有转化为更好 `K` |
| 图 3-x3 | RF09 shape screen RMSE 图 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_rmse.png` | 说明 RF09 RMSE 与 CKF 基本重合 |
| 图 3-x4 | RF10 `range+Doppler` screen 诊断图 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_diagnostics.png` | 展示 RF10 比 RF09 更强的 `Pzz/Pxz/K` 统计响应 |
| 图 3-x5 | RF10 `range+Doppler` screen RMSE 图 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_rmse.png` | 展示 RF10 小幅 RMSE 改善但不构成正式正例 |
| 图 3-x6 | RF10 update profile 诊断图 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-006/t07_update_profile_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | 配合表 3-x6，说明正响应是局部时段现象 |
| 图 3-x7 | RF12-b screen 诊断图 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | 说明局部窗口 screen 不稳定 |
| 图 3-x8 | RF12-b screen RMSE 图 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_rmse.png` | 说明 RF12-b screen 没有转成性能收益 |

## 4. 关键证据到正文段落映射

| 正文段落 | 需要证明的句子 | 推荐证据 |
| --- | --- | --- |
| 2.1 迁移验证必要性 | SAR 正例不能直接迁移到 `rho/theta/phi` | `rfoc_t00_anchor_variable_matrix.md`、`rfoc_tracking_vs_sar_analysis.md` |
| 2.2 纯 `rho/theta/phi` 负结果 | RF00-RF07 未激活 RF-SUF | `rf_activation_findings.md`、RF00 formal、RF03/RF04 reports |
| 2.2 OC 边界 | OC 主要是协方差补偿，不是 RF 点云收益 | `position_observable_oc_analysis.md`、`paper_oc_weight_check_and_nonpv_validation.md` |
| 2.3 速度通道不是充分条件 | 单站/多视线 `rhodot` 提升 rank 但 RF 未通过 | RF08/RF09 reports、`rf_activation_findings.md` |
| 2.4 reference 与 shape | RF09 点云变形但 `Pzz/Pxz/K` 未改善 | EXP-001 report、图 3-x2、表 3-x3 |
| 2.4 postprop reference | reference 口径会缓和负结果但不能转正 | EXP-003 report、表 3-x4 |
| 2.5 SAR 正负对照 | SAR `range+Doppler` 能利用 RF 点云，RF09 不能 | EXP-002 summary、表 3-x3 |
| 2.6 RF10/RF11/RF12 | `range+Doppler` 有苗头，但 switching/R/window 均不足 | EXP-004、EXP-005、EXP-006、EXP-007 |
| 2.7 边界结论 | 当前更适合写能力边界，而不是正向性能优势 | `rfoc_task_completion_audit.md`、`rfoc_capability_boundary_statement.md` |

## 5. 文献引用缺口

当前 `literature_matrix.md` 已补最小正文候选集，正式正文还需要继续核对以下内容：

| 引用主题 | 用途 | 当前状态 |
| --- | --- | --- |
| Cui 2023 ROCRCKF / RFOC 原文 | RFOC/OC 权重来源，说明 `Delta E` 和原文 `position/velocity=1.01` | 本地 PDF 已核 DOI `10.3390/rs15184591`，正式引用前再核期刊格式 |
| Cubature Kalman Filter / CKF | 标准 CKF 点云和 `Pzz/Pxz/K` 统计积分依据 | Arasaratnam & Haykin 2009 已核 DOI、卷期页 |
| Observability-constrained filtering / FEJ | OC 类方法背景 | Huang/Mourikis/Roumeliotis 的 OC 和 FEJ 条目已核 DOI/页码；正文可优先用 OC 主文献 |
| Fisher information / CRLB in tracking | Fisher rank 与 pseudo-CRLB 解释 | Kay 1993 已核 ISBN、出版社和出版地；tracking 教材 Bar-Shalom/Li/Kirubarajan 已核 DOI |
| Radar tracking / range-bearing-elevation measurement | 第 3 章场景建模依据 | 已补 Li & Jin 2025 的 range-azimuth-elevation tracking 文献；可选补 Duan et al. 2005 支撑 range-rate |

## 6. 下一步写作动作

1. 正式正文节草稿已写入 `rfoc_boundary_manuscript_section_v1.md`，后续优先从该文件进入论文模板。
2. 公式落版草稿已写入 `rfoc_formula_landing_draft.md`，正式稿当前使用式 (3-1) 到式 (3-15)。
3. 继续把 `literature_matrix.md` 中已核 DOI 转成正式参考文献编号；当前剩余低优先级缺口主要是 Kay 1993 的 ISBN/出版社格式。
4. 图件优先级为：图 3-1、图 3-2、图 3-4、图 3-7；其余图件可视篇幅放正文、附录或不放。
5. 最终落版前按 `rfoc_finalization_checklist.md` 检查图件、文献和过度表述。
