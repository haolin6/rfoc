# 第 3 章 RFOC 能力边界最终落版核验清单

更新时间：2026-07-06

本文档记录从 T08-B 写作材料进入正式论文正文前还需要核验的项目。当前不建议继续 RF10/RF12 同类局部窗口实验，除非导师明确要求最后一轮正向场景尝试。

## 1. 正文材料

| 项目 | 当前状态 | 下一步 | 优先级 |
| --- | --- | --- | --- |
| 能力边界主结论 | 已在 `rfoc_boundary_manuscript_section_v1.md` 固化 | 放入第 3 章模板后按全文语气再润色 | 高 |
| 公式编号 | 已整理为式 (3-1) 到式 (3-15) | 与论文前后章节统一编号 | 高 |
| 图号 | 已建议图 3-1 到图 3-8 | 复制或登记到最终 figures 目录，并确认图注 | 高 |
| 文献占位 | 已使用 CH03-L001 到 CH03-L012 | 将 CH03-Lxxx 替换为正式参考文献编号 | 高 |
| BibTeX 资产 | 已在 `thesis_workflow/assets/bib/references.bib` 补入 CH03-L001/L002/L003/L005/L006/L007/L008/L009/L010/L011/L012 对应条目 | 后续只需按学校格式统一大小写和参考文献编号 | 中 |
| 引用落版映射 | 已补 `rfoc_citation_landing_map.md` | 搬入论文模板时按映射替换 `CH03-Lxxx` 占位 | 高 |
| 正式章节整合包 | 已补 `rfoc_formal_chapter_integration_pack.md` | 搬入模板前先决定采用工作流第 3 章还是正式论文第 4 章编号 | 高 |
| 正式第 4 章正文节 | 已补 `rfoc_formal_ch04_section_v1.md` | 若最终论文采用第 4 章口径，可直接从该文件搬入模板 | 高 |
| 正式第 4 章图表包 | 已补 `rfoc_formal_ch04_figure_table_pack.md` | 若最终论文采用第 4 章口径，按该文件选择图 4-1 到图 4-8、表 4-1 到表 4-4 | 高 |
| 正式第 4 章图件副本 | 已复制图 4-1 到图 4-8 至 `thesis_workflow/assets/figures/ch04_rfoc/` 并登记 `asset_register.md` | 进入最终模板时按模板 figures 目录决定是否二次复制 | 高 |
| 正式第 4 章 Markdown 正文载体 | 已补 `chapter04_rfoc_formal_manuscript_v1.md`，核心图路径已切到 `assets/figures/ch04_rfoc/` | 下一步迁入最终 Word/LaTeX 模板 | 高 |
| 正式第 4 章 LaTeX 正文片段 | 已补 `chapter04_rfoc_formal_manuscript_v1.tex`，核心图路径已切到 `assets/figures/ch04_rfoc/` | 若最终论文使用 LaTeX，可直接并入模板后调整宏包和公式编号策略 | 高 |
| 正式模板前静态核验 | 已补 `rfoc_t08_static_landing_check.md`；正文源已清理可见工作流说明，核心图路径、citation key 和旧占位已静态通过 | 最终模板进入后仍需重新检查模板 figures 路径、参考文献编号和排版/编译结果 | 高 |
| LaTeX standalone 检查入口 | 已补 `chapter04_rfoc_standalone_check.tex` | 当前本机无 `xelatex` / `latexmk` / `tectonic`，只能先做静态路径检查；有编译器后再跑 | 中 |
| 最终模板迁移包 | 已补 `rfoc_final_template_migration_packet.md` | 最终学校 Word/LaTeX 模板进入当前 worktree 后，按该迁移包执行落版和验收 | 高 |
| 后续实验决策矩阵 | 已补并同步 EXP-010 的 `rfoc_next_experiment_decision_matrix.md` | 只有明确需要继续实验时使用；RF13-A/RF13-B/RF14-A 均已失败，后续只考虑更高保真北京链条 | 中 |
| RF13 真实 SAR 匹配区 proxy 设计 | 已补 `rf13_sar_matching_proxy_design.md` 与 `rf13b_full_sar_statistics_design.md`，EXP-008/EXP-009 均已归档 | RF13 线关闭为负边界；不再实现 RF13-A/RF13-B 小变体，不进入 formal | 中 |
| RF14 多帧信息 OC 设计 | 已补 `rf14_multiframe_info_oc_design.md`，EXP-010 已归档 | RF14-A 线关闭为负边界；不再微调 decay、velocity weight 或 indirect weight | 中 |
| T03 多帧 proxy vs RF 指标对照 | 已补 `rfoc_t03_multiframe_proxy_vs_rf_metrics.md` | 可作为正文补充表或附录证据；不改变当前主稿图表编号 | 中 |
| T04 R 尺度边界对照 | 已补 `rfoc_t04_noise_scale_boundary.md` | 可作为正文补充表或附录证据；只支撑“不是简单 R 标量问题”，不等于完整 Q/R 地图 | 中 |
| T06 OC 归因隔离对照 | 已补 `rfoc_t06_oc_isolation_boundary.md` | 可作为正文补充表或附录证据；只支撑“OC 是一致性修正边界”，不等于新 OC 机制完成 | 中 |
| T08-B 正式交付审计 | 已补 `rfoc_t08_formal_delivery_audit.md` | 按审计表确认最终完成条件；当前不能标记最终交付完成 | 高 |
| 过度表述检查 | 已明确不写“稳定优于 CKF” | 正式正文复查是否误写成正向性能优势 | 高 |

## 2. 图件存在性核验

以下图件已在当前 worktree 中确认存在，并已登记到 `thesis_workflow/experiments/figures_index.md`。工作流第 3 章图注和篇幅压缩建议见 `rfoc_figure_table_manifest.md`；正式第 4 章图表落版建议见 `rfoc_formal_ch04_figure_table_pack.md`。2026-07-05 已额外复制正式第 4 章稳定图件副本到 `thesis_workflow/assets/figures/ch04_rfoc/`。

| 建议图号 | 状态 | 路径 |
| --- | --- | --- |
| 图 3-1 | 已存在 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/observability_proxy/ch03_multiframe_observability_proxy.png` |
| 图 3-2 | 已存在 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 3-3 | 已存在 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_rmse.png` |
| 图 3-4 | 已存在 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 3-5 | 已存在 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_rmse.png` |
| 图 3-6 | 已存在 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-006/t07_update_profile_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 3-7 | 已存在 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 3-8 | 已存在 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_rmse.png` |

正式第 4 章图件副本：

| 正式图号 | 状态 | 副本路径 |
| --- | --- | --- |
| 图 4-1 | 已复制 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/assets/figures/ch04_rfoc/ch04_rfoc_multiframe_observability_proxy.png` |
| 图 4-2 | 已复制 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/assets/figures/ch04_rfoc/ch04_rfoc_rf09_shape_diagnostics.png` |
| 图 4-3 | 已复制 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/assets/figures/ch04_rfoc/ch04_rfoc_rf09_shape_rmse.png` |
| 图 4-4 | 已复制 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/assets/figures/ch04_rfoc/ch04_rfoc_rf10_rd_diagnostics.png` |
| 图 4-5 | 已复制 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/assets/figures/ch04_rfoc/ch04_rfoc_rf10_rd_rmse.png` |
| 图 4-6 | 已复制 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/assets/figures/ch04_rfoc/ch04_rfoc_rf10_update_profile.png` |
| 图 4-7 | 已复制 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/assets/figures/ch04_rfoc/ch04_rfoc_rf12b_diagnostics.png` |
| 图 4-8 | 已复制 | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/assets/figures/ch04_rfoc/ch04_rfoc_rf12b_rmse.png` |

## 3. 文献核验清单

| ID | 当前状态 | 还需做什么 | 是否阻碍正文草稿 |
| --- | --- | --- | --- |
| CH03-L001 Cui 2023 ROCRCKF | DOI `10.3390/rs15184591` 已由本地 PDF 链接核到 | 正式引用前再核期刊格式 | 否 |
| CH03-L002 Cui 2019 SUF | DOI、卷期页已由 Crossref/DOI API 核到 | 正式参考文献按学校格式统一大小写 | 否 |
| CH03-L003 Cui 2021 RF-SUF high-degree CKF | DOI、卷和 article number 已由 PDF metadata 核到 | 正式参考文献按学校格式统一大小写 | 否 |
| CH03-L004 Cui 2017 ICKF/TSP | 来源和 DOI 待核 | 若正文不需要 RF-SUF 谱系可暂不引用 | 否 |
| CH03-L005 CKF | DOI、卷期页已由 Crossref/DOI API 核到 | 正式参考文献按学校格式统一大小写 | 否 |
| CH03-L007/008 OC/FEJ | DOI、卷期页/章节页已由 Crossref/DOI API 核到 | 正式正文可优先引用 L007，L008 作为可选 FEJ 背景 | 否 |
| CH03-L009 Tracking textbook | DOI、Wiley 版本和 ISBN 已由 Crossref/DOI API 核到 | 正式参考文献统一 2001/2002 年份口径 | 否 |
| CH03-L010 Kay estimation theory | ISBN、出版社和出版地已由 Open Library 核到；Crossref 未检到本书 DOI | 正式参考文献按学校格式统一大小写 | 否 |
| CH03-L011 range-azimuth-elevation radar tracking 场景 | DOI、会议和页码已由 Crossref/DOI API 核到 | 只作为三维位置量测场景依据，不作为 RFOC 机制证据 | 否 |
| CH03-L012 range-rate radar tracking 场景 | DOI、会议和页码已由 Crossref/DOI API 核到 | 可选引用，用于支撑 `rhodot` / `range+Doppler` 量测通道背景 | 否 |

## 4. 决策边界

当前已可支撑的论文表述：

```text
RFOC 的 RF-SUF 收益不是由速度可观性、几何压力或局部窗口单独决定；
关键在于后验点云传播形状能否经量测非线性统计结构稳定转化为更好的 Pzz/Pxz/K。
当前 rho/theta/phi tracking 场景未形成稳定正向性能证据，适合作为能力边界验证。
```

当前不应写的表述：

```text
RFOC 已经在第 3 章 tracking 场景中稳定优于 CKF。
有 Doppler 或速度 Fisher rank 满秩即可激活 RFOC。
RF12-b 单次 debug 过线可作为正式正例。
OC-like 一致性收益可以归因于 RF-SUF。
```

## 5. 后续动作

1. 按 `rfoc_formal_chapter_integration_pack.md` 先确定正式章号；若采用总论文大纲中的正式第 4 章口径，优先搬入 `chapter04_rfoc_formal_manuscript_v1.md` 或 `chapter04_rfoc_formal_manuscript_v1.tex`。
2. 若采用正式第 4 章口径，正文主图表已在 `chapter04_rfoc_formal_manuscript_v1.md` 中合入；详细取舍仍以 `rfoc_formal_ch04_figure_table_pack.md` 为准。
3. 正式第 4 章稳定图件副本已复制到 `assets/figures/ch04_rfoc/`；进入学校模板时只需按模板约定引用该目录或二次复制到模板 figures 目录。
4. 将 CH03-Lxxx 占位替换为正式参考文献编号；`references.bib` 已有核心条目初稿，具体替换关系见 `rfoc_citation_landing_map.md`。
5. 最终模板进入当前 worktree 后，按 `rfoc_final_template_migration_packet.md` 选择 LaTeX 或 Word 迁移路线，确认是否保留手动公式编号、最终 figures 目录和参考文献生成方式。
6. T03 的低成本“多帧 proxy vs RF 指标”证据表、T04 的“R 尺度边界”证据表、T06 的“OC 归因隔离”证据表和 RF14-A 多帧信息 OC 复核已补；若仍需实验补强，只能按 `rfoc_next_experiment_decision_matrix.md` 重新立题更高保真北京链条复核；不继续 RF10/RF12 同类裁剪、RF13 小变体、RF14-A 权重微调或简单 R 标量放大/缩小。
7. 最终标记完成前，按 `rfoc_t08_formal_delivery_audit.md` 检查模板整合、参考文献编号和排版/编译验证；当前本机缺少 LaTeX 编译器，不能把 standalone 入口视作已编译通过。
