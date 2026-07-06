# T08-B RFOC 能力边界正式交付审计

更新时间：2026-07-06

本文档审计 T08-B 从“实验结论收口”到“正式论文交付”的完成状态。这里的目标不是重新判断 RFOC 是否有效，而是确认当前材料是否已经足够形成可交付的论文第 4 章，并明确剩余缺口。

## 1. 审计结论

当前结论：

```text
实验探索和论文逻辑已经足够支撑 T08-B 能力边界结论；
正式第 4 章 Markdown 主稿和 LaTeX 章节片段已经形成；
正式第 4 章图件副本已复制到 `assets/figures/ch04_rfoc/` 并完成 workflow 内登记；
最终模板迁移包已经形成；
正式模板前静态核验已经完成，正文源已清理可见工作流说明，核心图路径和 citation key 已通过静态检查；
最终质量门已经形成，RF10/RF12/RF11/RF13/RF14-A/R 标量旧入口均已关闭；
但尚未完成最终 Word/LaTeX 模板整合、最终模板 figures 路径确认、最终参考文献编号生成和正式编译/排版验证。
```

因此，T08-B 当前状态仍是：

```text
部分完成 / 可进入正式模板整合
```

不能标记为“最终写作交付完成”。

## 2. 交付需求逐项审计

| 需求 | 当前证据 | 判定 | 说明 |
| --- | --- | --- | --- |
| 有一条可写入论文的算法逻辑 | `rfoc_capability_boundary_statement.md`、`rfoc_boundary_writing_draft.md`、`chapter04_rfoc_formal_manuscript_v1.md` | 已满足 | 当前逻辑是能力边界，不是正向性能优势 |
| 每条结论有实验现象支撑 | `rfoc_task_completion_audit.md`、`rfoc_t03_multiframe_proxy_vs_rf_metrics.md`、`rfoc_t04_noise_scale_boundary.md`、`rfoc_t06_oc_isolation_boundary.md`、`rfoc_writing_evidence_index.md`、`rfoc_formal_ch04_figure_table_pack.md` | 已满足 | RF09、SAR 正例、RF10、RF12-b 形成主证据链；T03/T04/T06 表补充“可观性 proxy 不等于 RF 激活”“不是简单 R 标量问题”和“OC 一致性收益不等于 RF 收益”的证据 |
| 有正式第 4 章正文载体 | `chapter04_rfoc_formal_manuscript_v1.md` | 已满足 | 已采用 4.1 到 4.7 小节和核心图表 |
| 有 LaTeX 可并入片段 | `chapter04_rfoc_formal_manuscript_v1.tex` | 已满足 | 已包含 `\chapter`、`\section`、公式、图、longtable 和 citation key |
| 正式正文同步 EXP-010 | `chapter04_rfoc_formal_manuscript_v1.md`、`.tex`、`rfoc_formal_ch04_section_v1.md`、`rfoc_formal_ch04_figure_table_pack.md` | 已满足 | 已纳入 RF13-A matching-area schedule、RF13-B full SAR statistics 和 RF14-A MultiFrameOC 的负边界口径 |
| 模板前静态核验 | `rfoc_t08_static_landing_check.md` | 已满足到 workflow 层级 | 4 个正文核心图路径存在，11 个 citation key 均在 `references.bib` 中，旧 `CH03-Lxxx` 占位为 0，正文源可见过程说明已清理 |
| 最终质量门 | `rfoc_t08_final_quality_gate.md` | 已满足到 workflow 层级 | 已关闭 RF10/RF12、RF11、RF13-A/B、RF14-A 和单独 R 标量旧入口；若继续实验只保留高保真北京链条复核 |
| 有导师沟通口径 | `rfoc_advisor_briefing_memo.md` | 已满足 | 已压缩最终主张、证据链、不能写的表述、可能追问和继续实验分叉 |
| 有公式编号和方法公式 | `chapter04_rfoc_formal_manuscript_v1.md`、`.tex` | 已满足 | 式 (4-1) 到式 (4-15) 已固定；最终模板中需决定是否保留手动 `\tag` |
| 有图表落版建议 | `rfoc_formal_ch04_figure_table_pack.md` | 已满足 | 图 4-1 到图 4-8、表 4-1 到表 4-4 已登记 |
| 核心图源文件存在 | `rfoc_finalization_checklist.md`、`thesis_workflow/experiments/figures_index.md` | 已满足 | 源 artifact 已核 |
| 正式图件副本与正文路径 | `assets/figures/ch04_rfoc/`、`asset_register.md`、`chapter04_rfoc_formal_manuscript_v1.md`、`.tex` | 已满足到 workflow 交付包层级 | 图 4-1 到图 4-8 已复制；正文核心图路径已切换到稳定资产目录 |
| 文献引用从占位转为 citation key | `rfoc_citation_landing_map.md`、`chapter04_rfoc_formal_manuscript_v1.tex` | 已满足 | 正文主稿已无 `CH03-Lxxx` 占位 |
| 参考文献元数据 | `references.bib`、`rfoc_reference_verification_notes.md` | 基本满足 | 仍需最终学校格式、大小写和编号生成 |
| 过度表述边界 | `rfoc_finalization_checklist.md`、`chapter04_rfoc_formal_manuscript_v1.md`、`.tex` | 已满足 | 明确禁止“稳定优于 CKF”“速度 rank 满秩即可激活”等说法 |
| 最终模板迁移步骤 | `rfoc_final_template_migration_packet.md` | 已满足到操作包层级 | 已拆分 LaTeX/Word 迁移步骤、最小正文组合和验收标准 |
| 最终 Word/LaTeX 模板整合 | 无最终模板文件 | 未完成 | 当前 worktree 未发现最终论文主模板或正文工程 |
| 最终模板 figures 目录适配 | workflow 副本已在 `assets/figures/ch04_rfoc/` | 部分完成 | 若最终模板要求专门 figures 目录，仍需二次复制或改路径 |
| 最终编译或排版验证 | 已补 `chapter04_rfoc_standalone_check.tex`，但本机无 `xelatex` / `latexmk` / `tectonic` | 未完成 | 需要 LaTeX 编译器或最终 Word/LaTeX 模板后再验证 |

## 3. 当前可交付材料包

| 用途 | 文件 | 当前用途 |
| --- | --- | --- |
| 恢复入口 | `rfoc_capability_boundary_status.md` | 长程任务恢复和下一步判断 |
| 任务完成状态 | `rfoc_task_completion_audit.md` | 防止误判所有任务已完成 |
| T03 证据补强 | `rfoc_t03_multiframe_proxy_vs_rf_metrics.md` | 多帧 Fisher / pseudo-CRLB proxy 与 RF 机制指标对照 |
| T04 证据补强 | `rfoc_t04_noise_scale_boundary.md` | RF10 baseline、`R x0.5`、`R x2` 噪声尺度边界对照 |
| T06 证据补强 | `rfoc_t06_oc_isolation_boundary.md` | OC 子空间与 RF 归因隔离对照 |
| 正式章号整合 | `rfoc_formal_chapter_integration_pack.md` | 说明工作流 ch03 与正式第 4 章的编号关系 |
| Markdown 主稿 | `chapter04_rfoc_formal_manuscript_v1.md` | 进入 Word 或通用正文模板的主稿 |
| LaTeX 片段 | `chapter04_rfoc_formal_manuscript_v1.tex` | 进入 LaTeX 模板的章节片段 |
| LaTeX 检查入口 | `chapter04_rfoc_standalone_check.tex` | 有 XeLaTeX 环境后用于 standalone 编译检查 |
| 模板迁移包 | `rfoc_final_template_migration_packet.md` | 最终模板进入当前 worktree 后的操作步骤和验收标准 |
| 模板前静态核验 | `rfoc_t08_static_landing_check.md` | 记录模板发现、图路径、citation key、旧占位和编译环境缺口 |
| 最终质量门 | `rfoc_t08_final_quality_gate.md` | 记录旧实验入口关闭状态和恢复时的下一步边界 |
| 导师沟通备忘录 | `rfoc_advisor_briefing_memo.md` | 一页式说明当前结论、证据和下一步分叉 |
| 后续实验决策 | `rfoc_next_experiment_decision_matrix.md` | 若导师要求继续实验，RF13/RF14-A 均已关闭，只能重新立题更高保真北京链条复核并排除已失败路线 |
| 图件副本 | `thesis_workflow/assets/figures/ch04_rfoc/` | 图 4-1 到图 4-8 的稳定正文资产 |
| 图表包 | `rfoc_formal_ch04_figure_table_pack.md` | 选择图表和控制过度表述 |
| 引用映射 | `rfoc_citation_landing_map.md` | 从证据 ID 到 BibTeX key 的追踪 |
| BibTeX | `thesis_workflow/assets/bib/references.bib` | 正式参考文献系统输入 |

## 4. 不再建议做的事情

当前不建议继续：

- 裁剪 RF10/RF12 局部窗口；
- 做任意 switching reference centers；
- 简单缩放 R 或反复调 R；
- 把 RF12-b debug 单次过线当正式正例；
- 把 OC-like 一致性改善写成 RF-SUF 机制收益。
- 继续 RF13-A/B 小变体或 RF14-A 权重微调。

这些路线已经由 EXP-005 到 EXP-010 给出足够负证据或边界证据。继续做同类实验不会显著提高当前论文结论可信度。

## 5. 如必须继续补强，优先级

如果导师要求进一步补强，第 1 优先级不是新实验，而是正式模板整合：

1. 先按 `rfoc_final_template_migration_packet.md` 确认 LaTeX 或 Word 迁移路线，再把 `chapter04_rfoc_formal_manuscript_v1.tex` 并入最终 LaTeX 模板，或把 `chapter04_rfoc_formal_manuscript_v1.md` 迁入 Word 模板。
2. 确认最终 figures 目录；若学校模板不能直接引用 `assets/figures/ch04_rfoc/`，再将图件副本二次复制过去并更新图路径。
3. 用 `references.bib` 生成最终参考文献编号，并按学校格式统一大小写、期刊名和页码。
4. 编译或导出一次正式文档，检查公式、表格和图是否跨页/溢出。
5. 复查正文是否仍保持能力边界口径。

T03 的低成本“多帧 Fisher/pseudo-CRLB proxy vs RF 机制指标”对照表、T04 的“R 尺度边界”对照表和 T06 的“OC 归因隔离”对照表已经补完。若导师明确要求再做一轮实验，优先级如下：

1. 高成本最后验证：按 `rfoc_next_experiment_decision_matrix.md` 重新立题更高保真北京链条复核；只在导师明确要求解释北京正例内部差异时做。
2. 动力学路线补洞：强机动 independent formal；仅用于证明动力学路线也被排查过，不预期直接产生 RFOC 正例。
3. Q/R 路线补洞：只有在新几何或新机制场景重新出现 screen 级苗头后，再做局部分通道 Q/R 扫描；不建议单独继续 `R x4`。

## 6. 最终完成判定

T08-B 可以标记为“最终写作交付完成”的条件：

- `chapter04_rfoc_formal_manuscript_v1.md` 或 `.tex` 已进入最终论文模板；
- 核心图件已经复制到最终模板使用的 figures 目录或确认模板可直接引用 `assets/figures/ch04_rfoc/`；
- 参考文献编号已经由最终参考文献系统生成；
- 正文中没有 `CH03-Lxxx`、`4.x`、旧工作流图号或过度表述；
- 至少完成一次正式排版/编译/导出检查；
- 状态文档和审计文档更新为最终交付完成。

在这些条件满足前，T08-B 只能算“论文逻辑、正文载体和 workflow 图件交付包完成”，不能算“最终交付完成”。
