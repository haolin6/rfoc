# RFOC 能力边界正式章节整合包

更新时间：2026-07-05

本文档用于把当前 `chapters/ch03/` 的 RFOC 能力边界材料搬入正式论文正文。当前已生成正式第 4 章 Markdown 正文载体 `chapter04_rfoc_formal_manuscript_v1.md`，但还没有进入最终 Word/LaTeX 模板。因此本文件仍作为“落版操作包”：规定编号选择、正文入口、图表入口、引用替换和最终检查顺序。

## 1. 当前可落版材料

| 用途 | 文件 | 状态 |
| --- | --- | --- |
| 正式正文主入口 | `rfoc_boundary_manuscript_section_v1.md` | 已有连续公式编号、图号建议和完整实验结论 |
| 正式第 4 章正文入口 | `chapter04_rfoc_formal_manuscript_v1.md` | 已采用 4.1 到 4.7 小节、式 (4-1) 到式 (4-15)、核心图表占位和 BibTeX citation key |
| 正式第 4 章 LaTeX 入口 | `chapter04_rfoc_formal_manuscript_v1.tex` | 已采用 `\chapter`、`\section`、`\label`、`\includegraphics`、`longtable` 和 BibTeX citation key |
| 正式第 4 章正文节底稿 | `rfoc_formal_ch04_section_v1.md` | 已采用式 (4-1) 到式 (4-15)、图 4-1 到图 4-8 和 BibTeX citation key，可作为主稿回溯来源 |
| 证据追踪入口 | `rfoc_writing_evidence_index.md` | 已映射公式、图表、实验 artifact 和正文段落 |
| 引用替换入口 | `rfoc_citation_landing_map.md` | 已把 `CH03-Lxxx` 映射到 BibTeX key |
| 文献元数据 | `literature_matrix.md`、`rfoc_reference_verification_notes.md`、`thesis_workflow/assets/bib/references.bib` | 当前正文必需引用已基本核齐 |
| 图表源文件 | `rfoc_figure_table_manifest.md`、`rfoc_formal_ch04_figure_table_pack.md`、`thesis_workflow/experiments/figures_index.md`、`thesis_workflow/assets/figures/ch04_rfoc/` | 图 3-1 到图 3-8 的源路径已登记，正式第 4 章图 4-1 到图 4-8 已复制为稳定资产副本 |
| 完成状态 | `rfoc_task_completion_audit.md`、`rfoc_capability_boundary_status.md` | 已说明 T08 仍差正式模板整合和最终编号替换 |

## 2. 正式章节编号决策

当前工作流目录名是 `chapters/ch03/`，但 `thesis_outline.md` 中记录的正式论文结构是：

```text
工作流 ch03 -> 正式论文第 4 章：INS + 雷达 r/theta/phi 场景下 RFOC 与可观性验证
```

因此落版时需要先选定编号口径：

| 口径 | 适用情况 | 公式/图号 |
| --- | --- | --- |
| 工作流第 3 章口径 | 如果导师和当前论文草稿直接把 RFOC 章称为第 3 章 | 保持式 (3-1) 到式 (3-15)，图 3-1 到图 3-8 |
| 正式论文第 4 章口径 | 如果保留绪论、第 2 章、第 3 章后，RFOC 是正式第 4 章 | 改为式 (4-1) 到式 (4-15)，图 4-1 到图 4-8 |

建议：正式论文最终交付时优先采用 `thesis_outline.md` 的正式章号，即 RFOC 章为第 4 章；但在当前 RFOC 探索文档中继续保留 `CH03` 作为工作流证据 ID，不要改实验 artifact 编号。

## 3. 正文搬运顺序

搬入正式模板时，按以下顺序操作：

1. 若采用正式第 4 章口径，优先从 `chapter04_rfoc_formal_manuscript_v1.md` 复制正文主干；若最终模板为 LaTeX，则优先并入 `chapter04_rfoc_formal_manuscript_v1.tex`。
2. 若采用工作流第 3 章口径，则从 `rfoc_boundary_manuscript_section_v1.md` 复制正文主干。
3. 根据第 2 节选定章号，将公式、图号、表号统一替换为正式编号。
4. 按 `rfoc_citation_landing_map.md` 替换 `CH03-Lxxx` 文献占位；`chapter04_rfoc_formal_manuscript_v1.md` 已完成这一步。
5. 按 `rfoc_figure_table_manifest.md` 或 `rfoc_formal_ch04_figure_table_pack.md` 选择正文图件。若采用正式第 4 章口径，优先保留图 4-1、图 4-2、图 4-4、图 4-7，其余图可放附录或删去。
6. 用 `rfoc_task_completion_audit.md` 的 T00-T08 表格生成一张压缩表，说明哪些任务完成、哪些是边界关闭；`chapter04_rfoc_formal_manuscript_v1.md` 已合入压缩版表 4-1。
7. 落版后再统一全文参考文献编号和图表编号。

## 4. 建议小节结构

| 小节 | 建议标题 | 来源 |
| --- | --- | --- |
| 4.1 / 3.x.1 | 场景建模与迁移验证问题 | `chapter04_rfoc_formal_manuscript_v1.md` 第 4.1 节 |
| 4.2 / 3.x.2 | RF-SUF 与 OC 的诊断指标 | `chapter04_rfoc_formal_manuscript_v1.md` 第 4.2 节 |
| 4.3 / 3.x.3 | Fisher 信息与可观性解释 | `chapter04_rfoc_formal_manuscript_v1.md` 第 4.3 节 |
| 4.4 / 3.x.4 | 实验组织与任务完成状态 | `chapter04_rfoc_formal_manuscript_v1.md` 第 4.4 节 |
| 4.5 / 3.x.5 | 实验结果与能力边界 | `chapter04_rfoc_formal_manuscript_v1.md` 第 4.5 节 |
| 4.6 / 3.x.6 | 本章小结 | `chapter04_rfoc_formal_manuscript_v1.md` 第 4.6 节 |

## 5. 引用替换快速表

| 当前位置 | 正式引用 key |
| --- | --- |
| `[CH03-L001-CH03-L003]` | `\cite{Cui2023ROCRCKF,Cui2019SigmaPointUpdate,Cui2021HighDegreeRFSUF}` |
| `[CH03-L005, CH03-L006]` | `\cite{Arasaratnam2009CubatureKalmanFilters,Julier2004UnscentedFiltering}` |
| `[CH03-L001]` | `\cite{Cui2023ROCRCKF}` |
| `[CH03-L007, CH03-L008]` | `\cite{Huang2010ObservabilityRules,Huang2009FirstEstimatesJacobian}` |
| `[CH03-L010]` | `\cite{Kay1993EstimationTheory}` |
| `[CH03-L009]` | `\cite{BarShalom2002EstimationTrackingNavigation}` |
| `[CH03-L011]` | `\cite{Li2025RangeAzimuthElevationTracking}` |
| `[CH03-L012]` | `\cite{Duan2005RangeRateTracking}` |

## 6. 图件落版建议

| 工作流图号 | 若正式第 4 章 | 建议文件名 | 源路径 |
| --- | --- | --- | --- |
| 图 3-1 | 图 4-1 | `ch04_rfoc_multiframe_observability_proxy.png` | `results/observability_proxy/ch03_multiframe_observability_proxy.png` |
| 图 3-2 | 图 4-2 | `ch04_rfoc_rf09_shape_diagnostics.png` | `experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 3-3 | 图 4-3 | `ch04_rfoc_rf09_shape_rmse.png` | `experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_rmse.png` |
| 图 3-4 | 图 4-4 | `ch04_rfoc_rf10_rd_diagnostics.png` | `experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 3-5 | 图 4-5 | `ch04_rfoc_rf10_rd_rmse.png` | `experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_rmse.png` |
| 图 3-6 | 图 4-6 | `ch04_rfoc_rf10_update_profile.png` | `experiment_history/artifacts/EXP-006/t07_update_profile_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 3-7 | 图 4-7 | `ch04_rfoc_rf12b_diagnostics.png` | `experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 3-8 | 图 4-8 | `ch04_rfoc_rf12b_rmse.png` | `experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_rmse.png` |

当前已将图 4-1 到图 4-8 复制到 `thesis_workflow/assets/figures/ch04_rfoc/`，并将正式第 4 章 Markdown / LaTeX 主稿中的核心图路径切换到该目录。进入正式提交包时，若学校模板有指定 figures 目录，再从该稳定资产目录二次复制或改路径。

表格落版建议见 `rfoc_formal_ch04_figure_table_pack.md`。正式第 4 章优先考虑表 4-2、表 4-3 和表 4-4；表 4-1 更适合保留为内部任务闭环或附录材料。

## 7. 可直接使用的本章小结

本章围绕 INS 辅助雷达 `rho/theta/phi` 跟踪场景，系统检验了 RFOC 从 SAR/INS `range+Doppler` 正例迁移到三维位置类量测时的适用边界。实验结果表明，RF-SUF 的收益不能只由速度可观性、几何压力、过程/量测噪声缩放或局部窗口选择单独解释。RF09 的多视线 `rhodot` 尝试虽然将速度 Fisher rank 提升到 3，但 RF-SUF-only 仍未形成更接近 high-sample reference 的 Kalman gain；RF09 shape 诊断进一步说明，RF 点云确实发生形状变化，但该变化没有被当前量测统计转化为更好的 `Pzz/Pxz/K`。与之相对，SAR `range+Doppler` 正例和 RF10 tracking proxy 均显示，只有当量测统计结构能够显著放大后验点云传播形状时，RF 机制才可能出现正响应。

因此，本章更适合形成能力边界结论，而不是强行宣称 RFOC 在当前 `rho/theta/phi` tracking 场景中稳定优于 CKF。当前证据支持的表述是：RFOC 的有效性依赖“后验点云传播形状、量测非线性统计结构和合适几何/匹配区演化”的共同作用；在纯三维位置量测和简单 `rhodot` 扩展下，RFOC 尚不能作为稳定性能优势主线。RF13-A/B 和 RF14-A 进一步说明，低成本匹配区 proxy、full SAR statistics 补齐和多帧 OC 权重也不足以替代真实北京 INS/SAR 链条。若后续继续寻找正向场景，应转向更高保真北京链条复核，而不是继续裁剪 RF10/RF12、补 RF13 小变体或微调 RF14-A 权重。

## 8. 落版前最终检查

- 正文是否仍误写“RFOC 稳定优于 CKF”：必须否。
- 是否把 RF12-b 单次 debug 当成正式正例：必须否。
- 是否把 CKF+OC-like 也能复现的收益归因给 RF-SUF：必须否。
- 是否说明 Fisher/pseudo-CRLB 只是信息结构解释：必须是。
- 是否保留 RF10 正响应但未过筛的边界口径：必须是。
- 是否说明 CH03-L011/CH03-L012 只是量测场景背景，不是 RFOC 机制证据：必须是。
