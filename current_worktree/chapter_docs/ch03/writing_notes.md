# Chapter 03 Writing Notes

更新时间：2026-07-05

## 1. 写作重点

- 先清楚描述 INS + 雷达跟踪场景。
- 再引出为什么旧 SAR `range+Doppler` 中的 RFOC 正例不能直接外推到 `rho/theta/phi` tracking 场景。
- 用 RF 点云传播形状、量测统计响应、reference `K` 误差、RMSE/NEES/coverage 串成机制诊断链。
- 最后用 CRLB / Fisher 信息类分析支撑可观性论述，但不要把 Fisher rank 直接写成 RFOC 生效证明。

## 2. 待补素材

| 素材 | 来源 | 状态 |
| --- | --- | --- |
| RFOC 方法说明 | 北京项目材料 / 文献 / `rfoc_formula_landing_draft.md` | 已有公式初稿和引用映射，后续进入正文模板时统一编号 |
| 雷达量测模型 | `rfoc_formula_landing_draft.md` | 已有 `rho/theta/phi` 与 `range+Doppler` 公式初稿 |
| CRLB 验证图表 | 实验 / `rfoc_writing_evidence_index.md` | 已有 Fisher/pseudo-CRLB 口径和图件入口，仍需正文整合 |
| T03 多帧 proxy 与 RF 指标对照 | `rfoc_t03_multiframe_proxy_vs_rf_metrics.md` | 已补正式对照表；用于说明 Fisher rank/pCRLB 改善不等于 RF-SUF 机制激活 |
| T04 R 尺度边界对照 | `rfoc_t04_noise_scale_boundary.md` | 已补正式对照表；用于说明 RF10 不是简单 R 标量调参问题 |
| T06 OC 归因隔离对照 | `rfoc_t06_oc_isolation_boundary.md` | 已补正式对照表；用于说明 OC 一致性收益不能归因于 RF-SUF |
| RFOC 能力边界口径 | `rfoc_capability_boundary_statement.md` | 已有初稿 |
| RF 激活证据矩阵 | `rf_activation_findings.md` | 已更新到 RF12 |
| EXP-007 局部窗口复核 | `experiment_history/artifacts/EXP-007/` | 已归档 |
| RFOC 能力边界正文草稿 | `rfoc_boundary_writing_draft.md` | 已有初稿 |
| RFOC 能力边界整合正文节 | `rfoc_boundary_integrated_section_v1.md` | 已有 v1，下一步进入论文模板整合 |
| RFOC 能力边界正式落版节 | `rfoc_boundary_manuscript_section_v1.md` | 已有 v1，优先从这里进正式正文 |
| 公式、图表和证据路径索引 | `rfoc_writing_evidence_index.md` | 已有初稿 |
| 公式落版草稿 | `rfoc_formula_landing_draft.md` | 已有初稿 |
| 最小正文文献矩阵 | `literature_matrix.md`、`rfoc_reference_verification_notes.md` | 已有候选集；Cui 2023/2019/2021 核到本地 PDF DOI，OC/FEJ、tracking 教材、range-azimuth-elevation 和 range-rate 场景文献已由 Crossref/DOI API 核到 |
| 最终落版核验清单 | `rfoc_finalization_checklist.md` | 已有 v1，图件存在性已核验 |
| 图表落版清单 | `rfoc_figure_table_manifest.md`、`experiments/figures_index.md`、`assets/figures/ch04_rfoc/` | 已登记图 3-1 到图 3-8 和图注草案；正式第 4 章图 4-1 到图 4-8 已复制到 assets |
| 正式第 4 章图表落版包 | `rfoc_formal_ch04_figure_table_pack.md` | 已登记图 4-1 到图 4-8、表 4-1 到表 4-4、推荐文件名、正文/附录取舍和过度表述边界 |
| BibTeX 资产 | `thesis_workflow/assets/bib/references.bib` | 已补核心方法、OC/FEJ、tracking 教材、CRLB 教材和雷达场景条目；Cui 2019 卷期页与 Kay 1993 ISBN/出版地已核 |
| 引用落版映射 | `rfoc_citation_landing_map.md` | 已把 CH03-Lxxx 证据占位映射到 BibTeX key，供正式模板替换 |
| 正式章节整合包 | `rfoc_formal_chapter_integration_pack.md` | 已说明工作流 ch03 与正式论文第 4 章编号关系，并给出搬运顺序和本章小结 |
| 正式第 4 章正文节 | `rfoc_formal_ch04_section_v1.md` | 已改为第 4 章公式/图号和 BibTeX citation key，可直接搬入正式模板 |
| 正式第 4 章 Markdown 正文载体 | `chapter04_rfoc_formal_manuscript_v1.md` | 已采用 4.1 到 4.7 小节、核心图表占位、表 4-1 到表 4-4 和 BibTeX citation key，是当前进入最终模板的主入口 |
| 正式第 4 章 LaTeX 正文片段 | `chapter04_rfoc_formal_manuscript_v1.tex` | 已采用 `\chapter`、`\section`、`\label`、`\includegraphics` 和 `longtable`，可作为最终 LaTeX 模板章节片段 |
| LaTeX standalone 检查入口 | `chapter04_rfoc_standalone_check.tex` | 已补章节级编译入口；当前本机无 LaTeX 编译器，尚未完成真实编译 |

## 3. 当前写作口径

- 当前不写“第 3 章 RFOC 已经稳定提升 tracking 性能”。
- 当前写“第 3 章揭示 RFOC 对量测统计结构的依赖边界”。
- 核心句：RF 点云形状变化不是充分条件，只有当量测模型能把该形状稳定转化为更好的 `Pzz/Pxz/K` 时，RFOC 才可能形成性能收益。
- RF10 可以作为机制苗头，RF12-b debug 不能作为正例；必须同时说明 RF12-b 10MC screen 失败。
- 下一步写作不要再从实验日志重拼，优先使用 `rfoc_boundary_manuscript_section_v1.md` 的正式落版结构。
- 若要进入正式正文，优先从 `rfoc_boundary_manuscript_section_v1.md` 继续，而不是重新拼散文档。
- 图表、公式和证据路径优先使用 `rfoc_writing_evidence_index.md` 和 `rfoc_formula_landing_draft.md`。
- T03 的多帧 proxy 对照优先使用 `rfoc_t03_multiframe_proxy_vs_rf_metrics.md`，只写成可观性边界证据，不写成 RFOC 性能证明。
- T04 的噪声尺度对照优先使用 `rfoc_t04_noise_scale_boundary.md`，只写成“简单 R 标量问题被排除”，不写成“Q/R 全地图完成”。
- T06 的 OC 归因隔离优先使用 `rfoc_t06_oc_isolation_boundary.md`，只写成“OC 一致性修正边界”，不写成“RF-SUF 精度优势”。
- 图件落版优先使用 `rfoc_figure_table_manifest.md`；若采用正式第 4 章口径，优先使用 `rfoc_formal_ch04_figure_table_pack.md` 和 `assets/figures/ch04_rfoc/`。
- 下一步主要缺将 `chapter04_rfoc_formal_manuscript_v1.md` 或 `.tex` 搬入最终 Word/LaTeX 模板，并按模板要求微调小节样式、最终图件路径和最终参考文献编号，不是重新设计同类 RF10/RF12 局部窗口实验。
