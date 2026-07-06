# Chapter 03 Brief

## 1. 暂定章节主题

INS + 雷达 `r/theta/phi` 场景下 RFOC 与可观性验证。

## 2. 本章定位

本章将 RFOC 放到惯导辅助跟踪场景中，使用雷达距离、方位角、俯仰角量测，并考虑通过 CRLB / Fisher 信息矩阵等方式验证可观性或信息贡献。

## 3. 已确认边界

- 本章继续围绕 RFOC / 自适应 OC，但不能直接沿用旧 SAR `range + Doppler` 场景。
- 新场景应为惯导状态修正 + 雷达 `r/theta/phi` 三维量测。
- 场景变化后，可观性结论可能变化，因此需要重新分析。
- 需要补充 CRLB / Fisher 信息类证据，用于支撑 OC 论述中的可观性验证。
- 中期前需要跑出新 `r/theta/phi` 场景下的初步结果，不能只展示旧 SAR 场景结果或理论设计。

## 4. 待确认研究问题

- 状态量如何定义？
- INS 误差状态和目标跟踪状态如何耦合？
- 雷达 `r/theta/phi` 量测模型如何写？
- RFOC 在该场景中约束什么？
- CRLB / Fisher 信息验证与 OC 论述如何对应？
- 自适应 OC 的权重根据什么指标生成？
- 新场景初步结果的最小可运行实验范围是什么？

## 5. 输入材料

- 导师意见补充对话：`SRC-003`。
- 北京项目惯导主包：`SRC-BJ-001`。
- RFOC 说明和已有实验：`SRC-BJ-002`、`SRC-BJ-004`、`SRC-BJ-005`。
- 师姐论文解析包：`samples/senior_thesis_analysis.md`、`samples/senior_thesis/ch03/analysis_ch03.md`、`samples/senior_thesis/ch04/analysis_ch04.md`，仅作为可借鉴结构和写法参考，不作为固定模板。

## 6. 预期输出

- 场景建模。
- 量测模型。
- RFOC 方法说明。
- CRLB / Fisher 信息验证设计。
- 新 `r/theta/phi` 场景初步实验结果与可观性解释。

## 7. 验收标准

- 明确新量测模型，不把旧 SAR 结论直接搬入。
- 说明 RFOC / 自适应 OC 在新场景中约束的对象。
- 给出 CRLB / Fisher 信息与可观性论述之间的对应关系。
- 中期前至少形成一版新场景可运行结果，并清楚标注其初步性。

## 8. Brief v1 锚定

- 所属总主线位置：`量测异常 -> Q/R 失配 -> RFOC/可观性 -> 双雷达未知相关融合` 中的“RFOC/可观性”。
- 与第 4 章关系：暂定共享北京项目平台，但本章聚焦 INS + 单雷达/雷达量测场景下的 RFOC 约束与可观性验证；第 4 章才处理双雷达未知相关融合。
- 当前已定：本章必须使用 INS + 雷达 `r/theta/phi` 新场景，不能直接沿用旧 SAR `range + Doppler` 结论。
- 当前暂定：CRLB / Fisher 信息作为可观性或信息贡献的主要验证工具；具体指标可随建模和实验结果调整。
- 后续待定：状态量定义、INS 误差状态耦合方式、最小可运行实验范围和中期展示图表。

## 9. 2026-07-05 状态更新

- 状态量、量测模型、RF-SUF/OC 诊断指标和 Fisher/pseudo-CRLB 口径已在 `rfoc_boundary_manuscript_section_v1.md` 与 `rfoc_formula_landing_draft.md` 中形成正文草稿。
- 实验探索已从正向场景搜索回撤到 T08-B 能力边界表述；当前结论不是“RFOC 稳定优于 CKF”，而是“RFOC 对量测统计结构和几何演化有明确适用边界”。
- 关键实验和记录已归档到 `thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/`，恢复时优先读 `rfoc_capability_boundary_status.md`。
- 正式章节整合应从 `rfoc_formal_chapter_integration_pack.md` 开始；若采用总论文大纲中的正式第 4 章口径，可直接使用 `rfoc_formal_ch04_section_v1.md`，再按模板微调小节编号、图件路径和参考文献编号。
- 当前进入最终模板的主入口已升级为 `chapter04_rfoc_formal_manuscript_v1.md`：该文件已采用正式第 4 章小节层级、核心图表占位和 BibTeX citation key；后续主要剩最终 Word/LaTeX 模板迁移与图件复制。
