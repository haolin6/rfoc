# Chapter 03 Review Checklist

更新时间：2026-07-05

- [x] 是否明确 INS + 雷达 `r/theta/phi` 场景？
  - 见 `rfoc_boundary_manuscript_section_v1.md` 的场景建模部分。
- [x] 是否重新推导或确认量测模型？
  - 已写入 `rho/theta/phi` 与 `range+Doppler` 量测公式。
- [x] 是否说明 RFOC 在本章约束什么？
  - 已从“性能优势主线”收缩为 RF-SUF 点云统计响应和 OC 一致性边界。
- [x] 是否有 CRLB / Fisher 信息类验证？
  - 已有 Fisher/pseudo-CRLB 口径和多帧可观性代理图。
- [x] 是否把 CRLB / Fisher proxy 与 RF-SUF 机制指标隔离？
  - 已补 `rfoc_t03_multiframe_proxy_vs_rf_metrics.md`，明确 rank/pCRLB 改善不等于 RFOC 性能证明。
- [x] 是否把 Q/R 噪声尺度边界与完整调参地图隔离？
  - 已补 `rfoc_t04_noise_scale_boundary.md`，明确 RF10 不是简单 R 标量问题，但不声称 Q/R 全地图完成。
- [x] 是否把 OC 一致性收益与 RF-SUF 机制收益隔离？
  - 已补 `rfoc_t06_oc_isolation_boundary.md`，明确 CKF+OC-like 可复现的 NEES/coverage 改善不能写成 RF-SUF 精度优势。
- [x] 是否避免直接沿用旧 SAR 场景结论？
  - 已用 SAR 正例 vs RF09/RF10 tracking proxy 做迁移边界说明。
- [x] 图表是否支撑可观性或信息贡献论述？
  - 图 3-1 到图 3-8 已登记源路径和图注草案。
- [x] 是否已有正式第 4 章编号版本？
  - 已生成 `rfoc_formal_ch04_section_v1.md`，包含式 (4-1) 到式 (4-15)、图 4-1 到图 4-8 和 BibTeX citation key。
- [x] 是否已有正式第 4 章 Markdown 正文载体？
  - 已生成 `chapter04_rfoc_formal_manuscript_v1.md`，包含 4.1 到 4.7 小节、核心图表占位和表 4-1 到表 4-4。
- [x] 是否已有正式第 4 章 LaTeX 正文片段？
  - 已生成 `chapter04_rfoc_formal_manuscript_v1.tex`，包含 `\chapter`、`\section`、`\label`、`\includegraphics`、`longtable` 和 BibTeX citation key。
- [x] 是否已有正式第 4 章稳定图件副本？
  - 已复制图 4-1 到图 4-8 至 `thesis_workflow/assets/figures/ch04_rfoc/`，并将正文核心图路径切到该目录。
- [x] 是否已有章节级 LaTeX 检查入口？
  - 已生成 `chapter04_rfoc_standalone_check.tex`；当前本机无 `xelatex` / `latexmk` / `tectonic`，尚未完成真实编译。
- [x] 是否已有 T08-B 正式交付审计？
  - 已生成 `rfoc_t08_formal_delivery_audit.md`，明确当前可交付材料和最终未完成项。
- [ ] 是否已经进入正式论文模板并统一最终小节层级、图件路径和参考文献编号？
  - 未完成。下一步把 `chapter04_rfoc_formal_manuscript_v1.md` 或 `.tex` 搬入最终 Word/LaTeX 模板。
