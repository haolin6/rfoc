# 第 3 章 RFOC 能力边界任务完成审计

更新时间：2026-07-06

本文档对照 `rfoc_capability_boundary_tasks.md` 和当前状态文档，审计 T00-T08 的完成状态。这里的“完成”不等于找到正向 RFOC 场景；它只表示该任务是否已经有足够证据支撑当前 T08-B 能力边界结论。

状态定义：

- `完成`：任务目标已由实验或文档证据直接支撑，可以作为当前结论依据。
- `边界关闭`：没有完成正向路线，但已有足够负证据支持回撤/缩圆，不建议继续同一路线。
- `部分完成`：已有证据，但仍缺任务文档中某些层级；若论文需要更强闭环，可补实验或补写。
- `未完成`：缺关键证据，不能支撑结论。

## 1. 总览

| 任务 | 当前状态 | 证据 | 是否阻碍 T08-B |
| --- | --- | --- | --- |
| T00 正负锚点和变量差异 | 完成 | `rfoc_t00_anchor_variable_matrix.md` | 否 |
| T01 量测通道能力边界 | 完成 | RF08、RF09、RF10、SAR-vs-RF09 | 否 |
| T02 几何变化与匹配区切换边界 | 边界关闭 | SAR `rho/theta/phi` 替换负例、RF11 arbitrary switching 负例、RF13-A/B matching-area / full SAR statistics 负例 | 否；低成本 matching-area proxy 已关闭，若继续只能做高保真北京链条复核 |
| T03 动力学耦合与多帧可观性边界 | 部分完成 / 边界关闭 | RF03、RF04、RF08、observability proxy、`rfoc_t03_multiframe_proxy_vs_rf_metrics.md`、RF10 profile | 不阻碍 T08-B；阻碍“动力学正向充分验证” |
| T04 Q/R 噪声尺度与一致性边界 | 部分完成 / 边界关闭 | RF10 `R x0.5` screen、`R x2` debug、`rfoc_t04_noise_scale_boundary.md` | 不阻碍 T08-B；阻碍“完整 Q/R 地图” |
| T05 RF 实现与 reference 诊断 | 完成 | RF09 whitened reference、shape screen、SAR 正负对照、postprop reference | 否 |
| T06 OC 子空间与权重设计边界 | 完成到当前边界 | VelOC-like、WeakVelOC、IndirectOC、PaperPVOC、NonPVOC 与 CKF+OC-like 控制、RF14-A MultiFrameOC、`rfoc_t06_oc_isolation_boundary.md`、`rf14_multiframe_info_oc_design.md` | 否；RF14-A 已作为低成本新设计验证并失败 |
| T07 候选有效场景组合与正式验证 | 边界关闭 | RF10 机制苗头、EXP-006 profile、EXP-007 RF12/RF12-b screen 失败 | 否 |
| T08 最终算法逻辑与论文表述收口 | 部分完成 | `rfoc_capability_boundary_statement.md`、`rfoc_boundary_writing_draft.md`、`rfoc_boundary_integrated_section_v1.md`、`rfoc_boundary_manuscript_section_v1.md`、`rfoc_formal_ch04_section_v1.md`、`rfoc_formal_ch04_figure_table_pack.md`、`chapter04_rfoc_formal_manuscript_v1.md`、`chapter04_rfoc_formal_manuscript_v1.tex`、`rfoc_t03_multiframe_proxy_vs_rf_metrics.md`、`rfoc_t04_noise_scale_boundary.md`、`rfoc_t06_oc_isolation_boundary.md`、`rfoc_t08_formal_delivery_audit.md`、`rfoc_t08_static_landing_check.md`、`rfoc_advisor_briefing_memo.md`、`rfoc_finalization_checklist.md`、`rfoc_figure_table_manifest.md`、`rfoc_writing_evidence_index.md`、`rfoc_formula_landing_draft.md`、`literature_matrix.md`、`rfoc_reference_verification_notes.md`、`rfoc_citation_landing_map.md` | 仍需最终 Word/LaTeX 模板整合、最终模板图件路径适配、最终参考文献编号替换和正式编译/排版验证 |

## 2. 逐项审计

### T00：整理正负锚点和变量差异

判定：完成。

证据：

- 已输出 `rfoc_t00_anchor_variable_matrix.md`。
- 已把北京 SAR `range+Doppler` 正例、第 3 章 `rho/theta/phi` 负例、SAR 量测替换负例放到同一张变量表中。
- 已标注量测通道、几何切换、Q/R、OC 子空间、reference 等变量的证据状态。

后续动作：无需补实验。

### T01：量测通道能力边界

判定：完成。

证据：

- RF08：单站 `rhodot` 把 velocity Fisher rank 从 `0` 提升到 `1`，但 RF-SUF-only 未通过。
- RF09：多视线 `rhodot` 把 velocity Fisher rank 提升到 `3`，但 RF-SUF-only 未通过。
- RF09-T05：白化 reference 后 RF09 变成明确负结果，`K_better_fraction=0.031`、`K_gain=-0.355`。
- SAR-vs-RF09：SAR `range+Doppler` 正例中 `K_better_fraction=0.983`、`K_gain=0.587`，RF09 负例中同类统计为负。
- RF10：tracking runner 改为 `range+Doppler` 后出现机制苗头，`K_better_fraction=0.566`、`K_gain=0.116`。

结论：

直接速度通道或速度 Fisher rank 满秩不是充分条件；`range+Doppler` 的量测统计结构比简单 `rhodot` 更接近 RF 激活条件。

后续动作：无需继续沿单站/多视线 `rhodot` 调参。

### T02：几何变化与匹配区切换边界

判定：边界关闭。

证据：

- 已知 SAR 轨迹加 `rho/theta/phi` 替换消融仍失败，说明匹配区切换本身不是充分条件。
- RF11 arbitrary switching `range+Doppler` debug 未通过，且 `Pzz/Pxz/K` 统计响应弱于 RF10。
- EXP-006/RF10 profile 显示正响应来自局部几何/时段，但 EXP-007 证明裁剪局部窗口不能稳定复现正例。
- RF13-A 引入 matching-area landmark schedule，switch fraction 达到 `0.627`，但 RF-SUF-only `K_better_fraction=0.225`、`K_gain=-0.062`。
- RF13-B 补入 full SAR statistics 和动态 `R_eq` 后，`Pzz/Pxz/K` 响应恢复到 `1e-1` 量级，但 RF-SUF-only `K_better_fraction=0.167`、`K_gain=-0.136`。

不足：

- RF13-A/B 仍只是 tracking runner 中的低成本 proxy，不等于完整北京 INS/SAR 链条；但它已经足够关闭“只要有 matching-area schedule 或补齐 SAR 统计就能复现正例”的简化解释。

结论：

任意几何切换、局部窗口裁剪、最小 matching-area schedule 或单独补齐 SAR 统计都不足以激活 RFOC。如果论文还需要最后一轮验证，T02 的合理方向不是继续 RF11/RF13 小变体，而是重新立题做更高保真北京 INS/SAR 链条复核。

### T03：动力学耦合与多帧可观性边界

判定：部分完成 / 边界关闭。

证据：

- RF03：低雷达更新率 + INS drift 未通过，RF-SUF-only `K_better_fraction=0.497`、`K_gain≈0`。
- RF04：S-turn maneuver 未通过，RF-SUF-only `K_better_fraction=0.506`、`K_gain≈0`。
- RF08：S-turn + outage + 单站 `rhodot` 未通过，RF-SUF-only `K_better_fraction=0.484`、`K_gain≈0`。
- `observability_proxy/ch03_multiframe_observability_proxy_report.md` 显示单帧速度 rank 为 `0`，多帧累计后速度 rank 可到 `3`，但该报告明确不能作为 RF-SUF 性能优势证据。
- `rfoc_t03_multiframe_proxy_vs_rf_metrics.md` 已把多帧 Fisher / pseudo-CRLB proxy 与 RF03、RF04、RF08、RF09、RF10、RF12-b 的 `K_better_fraction`、`K_gain` 和性能现象放入同一张证据表，明确“可观性增强不等于 RF-SUF 机制激活”。
- RF10 profile 显示 outage recovery 不是整体充分条件；第二次恢复点有正响应，第一次恢复段反而强负响应。

不足：

- 未完成“CV、S-turn、强机动三档”中的强机动独立 formal。
- 新增对照表属于写作证据补强，不是动力学路线的正向充分验证。

结论：

已有证据足够支撑 T08-B：多帧动态传播和普通机动可以解释可观性路径，但不能证明 RFOC 已激活。新增“多帧 proxy vs RF 指标”对照表后，T03 的写作证据链已补强；若导师要求动力学正向充分验证，才需要另做强机动 independent formal。

### T04：Q/R 噪声尺度与一致性边界

判定：部分完成 / 边界关闭。

证据：

- RF10 `R x0.5` 10MC screen 未把机制指标推过筛选线，RF-SUF-only 为 `K_better_fraction=0.543`、`K_gain=0.100`。
- RF10 `R x2` debug 的单次 RMSE 改善不伴随 RF 机制，`K_gain=-0.254`。
- `rfoc_t04_noise_scale_boundary.md` 已把 RF10 baseline、`R x0.5` 10MC 和 `R x2` debug 放到同一张证据表，明确 RF10 缺口不是简单 R 标量过大或过小造成。

不足：

- 未完成 Q scale `0.5/1/2/4` 地图。
- 未完成 range / angle / Doppler 分通道 R 地图。
- 新增对照表属于已有实验整理，不等于 Q/R 全局敏感性地图。

结论：

已有证据支持“RF10 缺口不是简单 R 标量缩放问题”，不能支持“Q/R 全部排查完毕”。在当前 T08-B 路线下，这不阻碍边界结论；若要追求正向场景，Q/R 地图应放到更高保真北京链条复核重新出现机制苗头之后，再围绕有机制苗头的组合局部扫描。

### T05：RF 实现与 reference 诊断口径

判定：完成。

证据：

- RF09 whitened reference screen 对齐 SAR 正例 reference 口径，RF09 负结果变得更明确。
- RF09 shape screen 显示 RF 点云确实变形，但 `Pzz/Pxz/K` 统计没有改善。
- SAR-vs-RF09 shape chain 给出正负对照：SAR `range+Doppler` 能把 RF 点云形状转成正 `K_gain`，RF09 不能。
- Postprop reference 复核显示 Gaussian reference 会让 RF09 负结果更尖锐，但不是主因。

结论：

当前负结果不能主要归因于 reference 口径或 RF 点云完全没有变化；关键瓶颈在量测统计结构是否利用点云形状。

### T06：OC 子空间与权重设计边界

判定：完成到当前边界。

证据：

- VelOC-like formal：`RF-SUF+VelOC-like` 与 `CKF+VelOC-like` 几乎完全重合，且 RMSE 恶化，说明不是 RF 激活。
- Position-observable OC formal：`WeakVelOC` / `IndirectOC` 的 RF 版本与 CKF 控制版本重合；可改善 NEES/coverage，但基本不改善 RMSE。
- PaperPVOC / NonPVOC formal：原文 `position/velocity=1.01` 不能直接迁移；`NonPVOC` 只表现为一致性修正。
- 所有关键 OC 变体均保留了 CKF+OC-like 控制组，满足归因隔离要求。
- `rfoc_t06_oc_isolation_boundary.md` 已将 VelOC-like、WeakVelOC、IndirectOC、PosOC、GeomOC、PaperPVOC 和 NonPVOC 放入同一张证据表，明确哪些现象只能写成协方差补偿或一致性修正。
- EXP-010 / RF14-A 已实现 sliding multi-frame information OC，并保留 `CKF+MultiFrameOC-like` 控制；screen 中 `RF-SUF+MultiFrameOC` 未通过，且相对 CKF control 没有收益。

不足：

- RF14-A 只是低成本滑动信息记忆 OC，不等于完整北京 INS/SAR 多帧可观性约束机制。
- 未设计位置-速度联合 OC 或更高保真北京链条中的 OC 机制。

结论：

当前 `rho/theta/phi` 边界和 RF10 `range+Doppler` proxy 下，OC 可以写成一致性修正或协方差补偿边界，不能写成 RF-SUF 精度优势。RF14-A 说明低成本多帧信息权重也不足以形成 RF 可归因收益；后续不应继续微调现有 OC 权重。

### T07：候选有效场景组合与正式验证

判定：边界关闭。

证据：

- RF10 是最强机制苗头，但未通过 screen 机制线。
- EXP-006 显示 RF10 正响应是局部几何/时段现象。
- EXP-007 显示 RF12-b debug 单次过线不能稳定复现，10MC screen 回落到 `K_better_fraction=0.429`、`K_gain=0.099`，RMSE 基本不动。

结论：

没有进入 50MC formal 的正向候选；这不是遗漏，而是因为没有候选满足 screen 进入条件。当前应进入 T08-B，而不是继续调小参数或裁剪窗口。

### T08：最终算法逻辑与论文表述收口

判定：部分完成。

已完成：

- `rfoc_capability_boundary_statement.md` 已整理能力边界口径。
- `rfoc_boundary_writing_draft.md` 已形成可进入第 3 章实验结果与分析部分的正文草稿。
- `writing_brief.md` 已从“证明 RFOC 一致性作用”改为“验证 RFOC 适用边界”。
- `rfoc_writing_evidence_index.md` 已整理公式、表格、图件和段落证据映射。
- `rfoc_formula_landing_draft.md` 已补状态、量测、RF-SUF、reference、OC 和 Fisher proxy 公式草稿。
- `rfoc_t03_multiframe_proxy_vs_rf_metrics.md` 已补多帧 Fisher / pseudo-CRLB proxy 与 RF 机制指标的正式对照表。
- `rfoc_t04_noise_scale_boundary.md` 已补 RF10 baseline、`R x0.5`、`R x2` 的噪声尺度边界证据表。
- `rfoc_t06_oc_isolation_boundary.md` 已补 OC 子空间与 RF 归因隔离证据表。
- `literature_matrix.md` 已补最小正文候选文献集；当前正文必需引用基本已核，CH03-L004 仅作为可选 RF-SUF 谱系背景待核。
- `rfoc_boundary_integrated_section_v1.md` 已将正文段落、公式引用、图表建议和文献占位整合成一份可继续进入论文模板的草稿。
- `rfoc_boundary_manuscript_section_v1.md` 已整理成带连续公式编号和图号建议的正式落版版正文节草稿。
- `rfoc_formal_ch04_section_v1.md` 已整理成正式第 4 章编号和 BibTeX citation key 的正文节底稿。
- `rfoc_formal_ch04_figure_table_pack.md` 已整理正式第 4 章图表落版包。
- `chapter04_rfoc_formal_manuscript_v1.md` 已形成正式第 4 章 Markdown 正文载体，合入 4.1 到 4.7 小节、核心图表占位和表 4-1 到表 4-4，并已同步 RF13-A/RF13-B/RF14-A 的 EXP-010 后负边界口径。
- `chapter04_rfoc_formal_manuscript_v1.tex` 已形成正式第 4 章 LaTeX 正文片段，合入章节、小节、公式、核心图表、longtable 表格和 citation key，并已同步 RF13-A/RF13-B/RF14-A 的 EXP-010 后负边界口径。
- `rfoc_t08_formal_delivery_audit.md` 已形成正式交付审计，明确当前不能标记最终完成的原因和最终完成条件。
- `rfoc_t08_static_landing_check.md` 已形成正式模板前静态核验记录；`chapter04_rfoc_formal_manuscript_v1.md` 和 `.tex` 已清理会进入正文的工作流说明，LaTeX 片段核心图路径、citation key 和旧 `CH03-Lxxx` 占位均已静态核验。
- `rfoc_advisor_briefing_memo.md` 已形成导师沟通一页式备忘录，将当前能力边界主张、证据链、不能写的结论和后续分叉压缩到讨论口径。
- `rfoc_finalization_checklist.md` 已记录图件存在性、文献核验缺口和过度表述边界。
- `rfoc_figure_table_manifest.md` 已登记图 3-1 到图 3-8、表 3-1 到表 3-4 的图注、源路径、论证用途和篇幅压缩建议。
- `thesis_workflow/experiments/figures_index.md` 已登记 CH03-RFOC-F01 到 CH03-RFOC-F08。

未完成：

- 正式第 4 章 Markdown/LaTeX 正文源已完成 workflow 内静态核验，但还没有进入最终 Word/LaTeX 模板。
- 文献引用的关键 DOI、卷期页、ISBN 和场景文献已核；仍需搬入论文模板后替换成最终参考文献编号。
- 关键图还没有复制成最终论文 figures 副本；但源文件存在性、图注草案和 figures index 登记已完成。
- 还没有形成最终论文段落的 Word/LaTeX 排版版本。

结论：

T08 已经完成“结论框架、正文初稿、整合正文节、正式落版版正文节、正式第 4 章 Markdown 正文载体、正式第 4 章 LaTeX 正文片段、模板前静态核验、导师沟通备忘录、证据索引、公式初稿、图件核验、图表落版清单和最小文献矩阵”，但未完成最终 Word/LaTeX 写作交付。

## 3. 当前是否算所有任务完成

不算。

更准确的说法是：

```text
实验探索主线已经足够支撑 T08-B 能力边界结论；
但任务文档中的 T03/T04 不是完整正向排查完成，T08 也还不是最终写作完成。
```

当前不建议补做的内容：

- 不建议继续裁剪 RF10 局部窗口。
- 不建议继续做任意 switching。
- 不建议继续简单缩放 R。

如果要继续补强，优先级如下：

1. 低成本写作补强：把 `chapter04_rfoc_formal_manuscript_v1.md` 整理进最终 Word/LaTeX 模板，并统一文献、公式、图号和图件路径。
2. 高成本最后验证：重建更高保真北京 INS/SAR 链条；只有导师明确要求解释北京正例内部差异时才做。
3. 新机制路线：若以后另开算法方向，可以重新设计多帧 OC/信息权重；但 RF14-A 已关闭，不能作为当前 RFOC 章节的继续调参入口。
