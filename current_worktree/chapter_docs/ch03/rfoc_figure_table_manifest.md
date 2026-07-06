# 第 3 章 RFOC 能力边界图表落版清单

更新时间：2026-07-05

本文档登记 `rfoc_boundary_manuscript_section_v1.md` 中建议使用的图、表、图注和论证用途。当前阶段先登记原始 artifact 路径，不复制二进制图件；若进入正式论文提交包，再按 `assets/README.md` 规则复制到 `assets/figures/` 并登记 `asset_register.md`。

## 1. 推荐正文图件

| 建议图号 | 图名 | 建议图注 | 源文件 | 论证用途 | 状态 |
| --- | --- | --- | --- | --- | --- |
| 图 3-1 | 多帧可观性代理曲线 | `rho/theta/phi` 量测下多帧 Fisher/pseudo-CRLB 代理结果 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/observability_proxy/ch03_multiframe_observability_proxy.png` | 说明单帧位置量测不直接给出速度信息，但多帧动态传播可累积速度约束；该图只解释信息结构，不证明 RFOC 有效 | 已核存在 |
| 图 3-2 | RF09 shape screen 机制诊断图 | RF09 多视线 `rhodot` 场景下 RF-SUF 与 CKF 的 reference 机制诊断 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | 说明 RF09 中 RF 点云虽有形状差异，但未转化为更好的 `Pzz/Pxz/K` | 已核存在 |
| 图 3-3 | RF09 shape screen RMSE 图 | RF09 多视线 `rhodot` 场景下 CKF 与 RF-SUF 的 RMSE 对比 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_rmse.png` | 说明 RF09 机制负结果没有对应性能收益 | 已核存在 |
| 图 3-4 | RF10 `range+Doppler` screen 机制诊断图 | RF10 `range+Doppler` 放宽场景下 RF-SUF 与 CKF 的 reference 机制诊断 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_diagnostics.png` | 说明 `range+Doppler` 量测能显著增强 RF 点云的 `Pzz/Pxz/K` 统计响应 | 已核存在 |
| 图 3-5 | RF10 `range+Doppler` screen RMSE 图 | RF10 `range+Doppler` 放宽场景下 CKF 与 RF-SUF 的 RMSE 对比 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_rmse.png` | 说明 RF10 只有机制苗头，性能收益仍不足以构成正式正例 | 已核存在 |
| 图 3-6 | RF10 update-level profile 诊断图 | RF10 update-level profile 对 RF-SUF 正负响应时段的定位 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-006/t07_update_profile_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | 说明 RF10 的正响应集中在局部几何/时段，而不是整个 stress window 稳定成立 | 已核存在 |
| 图 3-7 | RF12-b screen 机制诊断图 | RF12-b tight-positive-kernel 复核场景下的机制诊断 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | 说明局部窗口裁剪不能稳定保持 RF10 的机制响应 | 已核存在 |
| 图 3-8 | RF12-b screen RMSE 图 | RF12-b tight-positive-kernel 复核场景下的 RMSE 对比 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_rmse.png` | 说明 RF12-b screen 没有把单次 debug 苗头转化为性能收益 | 已核存在 |

## 2. 推荐正文表格

| 建议表号 | 表名 | 内容 | 来源 | 状态 |
| --- | --- | --- | --- | --- |
| 表 3-1 | RFOC 能力边界任务完成审计表 | T00-T08 的完成、边界关闭和部分完成状态 | `rfoc_task_completion_audit.md` | 可直接整理 |
| 表 3-2 | 量测通道边界对照表 | `rho/theta/phi`、单站 `rhodot`、多视线 `rhodot`、`range+Doppler` 的 `Kbetter/Kgain/RMSE` | `rf_activation_findings.md`、EXP-001、EXP-004 | 待压缩成论文表 |
| 表 3-3 | RF 点云 shape 正负对照表 | RF09 tracking 负例 vs SAR `range+Doppler` 正例的 `Pzz/Pxz/K` 统计响应 | EXP-001、EXP-002 | 待压缩成论文表 |
| 表 3-4 | 最终边界结论表 | RF00-RF12 的压缩结论、保留假设和排除路线 | `rfoc_boundary_writing_draft.md`、`rfoc_task_completion_audit.md` | 可直接整理 |

## 3. 篇幅压缩建议

如果正文篇幅有限，优先保留：

1. 图 3-1：信息结构 / 可观性代理。
2. 图 3-2：RF09 负例机制定位。
3. 图 3-4：RF10 机制苗头。
4. 图 3-7：RF12-b 复核失败。
5. 表 3-4：最终边界结论表。

可放附录或不放：

- 图 3-3、图 3-5、图 3-8：RMSE 辅助图。
- 图 3-6：若正文已经用文字说明 RF10 局部时段，可转附录。
- 表 3-1：如果任务审计不适合放正式论文，可保留为内部写作依据。

## 4. 图件搬运规则

当前不复制图件，仅登记源路径。若进入正式论文提交包：

1. 复制图件到 `thesis_workflow/assets/figures/ch03_rfoc_boundary/`。
2. 使用稳定文件名，例如 `fig3_1_multiframe_observability_proxy.png`。
3. 在 `thesis_workflow/assets/asset_register.md` 登记 `Copied` 状态。
4. 在 `thesis_workflow/experiments/figures_index.md` 保留源实验、证明观点和最终资产路径。
