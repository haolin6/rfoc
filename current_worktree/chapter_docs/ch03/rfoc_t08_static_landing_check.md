# T08-C 正式模板前静态核验记录

更新时间：2026-07-06

本文档记录 EXP-010 后进入正式模板前能完成的静态核验。它不替代最终 Word/LaTeX 模板整合，也不替代正式编译或排版检查。

## 1. 核验范围

- 工作目录：`/Users/haolin6/Documents/paper-rfoc-explore`
- 分支：`explore/ch03-rfoc-new-mechanism`
- 核验对象：
  - `chapter04_rfoc_formal_manuscript_v1.md`
  - `chapter04_rfoc_formal_manuscript_v1.tex`
  - `chapter04_rfoc_standalone_check.tex`
  - `thesis_workflow/assets/figures/ch04_rfoc/`
  - `thesis_workflow/assets/bib/references.bib`

## 2. 模板发现结果

当前 worktree 中搜索到的疑似模板或正文工程文件包括：

- `论文解析填写模板.md`
- `thesis_workflow/chapters/ch03/chapter04_rfoc_standalone_check.tex`
- `thesis_workflow/chapters/ch03/chapter04_rfoc_formal_manuscript_v1.tex`
- `thesis_workflow/chapters/ch01/chapter01_gross_error_experiment_report.docx`
- `thesis_workflow/experiments/ch01_cv_only_mc/code/门限对比.docx`

其中 `论文解析填写模板.md` 是阅读师姐论文时使用的“论文解析填写模板”，不是最终学校 Word/LaTeX 论文模板；其余 `.docx` 也不是第 4 章最终论文模板。因此当前仍不能标记为“最终模板整合完成”。

## 3. 静态检查结果

对 `chapter04_rfoc_formal_manuscript_v1.tex` 做了以下静态核验：

| 项目 | 结果 | 说明 |
| --- | --- | --- |
| 核心 `\includegraphics` 路径 | 通过 | 4 个正文核心图路径均存在 |
| `\cite{}` citation key | 通过 | 11 个 citation key 均能在 `references.bib` 中找到 |
| `CH03-Lxxx` 占位 | 通过 | LaTeX 正文中未发现旧证据占位 |
| 可见工作流说明 | 已清理 | `chapter04_rfoc_formal_manuscript_v1.md` 和 `.tex` 已删除会进入正文的生成时间/过程说明 |
| EXP-010 后正文口径 | 已同步 | Markdown/LaTeX 正文已纳入 RF13-A matching-area schedule、RF13-B full SAR statistics 和 RF14-A MultiFrameOC 的负边界结论 |

正文核心图路径核验结果：

| 图件 | 状态 |
| --- | --- |
| `../../assets/figures/ch04_rfoc/ch04_rfoc_multiframe_observability_proxy.png` | 存在 |
| `../../assets/figures/ch04_rfoc/ch04_rfoc_rf09_shape_diagnostics.png` | 存在 |
| `../../assets/figures/ch04_rfoc/ch04_rfoc_rf10_rd_diagnostics.png` | 存在 |
| `../../assets/figures/ch04_rfoc/ch04_rfoc_rf12b_diagnostics.png` | 存在 |

Citation key 核验结果：

| citation key | 状态 |
| --- | --- |
| `Arasaratnam2009CubatureKalmanFilters` | 已在 BibTeX 中 |
| `BarShalom2002EstimationTrackingNavigation` | 已在 BibTeX 中 |
| `Cui2019SigmaPointUpdate` | 已在 BibTeX 中 |
| `Cui2021HighDegreeRFSUF` | 已在 BibTeX 中 |
| `Cui2023ROCRCKF` | 已在 BibTeX 中 |
| `Duan2005RangeRateTracking` | 已在 BibTeX 中 |
| `Huang2009FirstEstimatesJacobian` | 已在 BibTeX 中 |
| `Huang2010ObservabilityRules` | 已在 BibTeX 中 |
| `Julier2004UnscentedFiltering` | 已在 BibTeX 中 |
| `Kay1993EstimationTheory` | 已在 BibTeX 中 |
| `Li2025RangeAzimuthElevationTracking` | 已在 BibTeX 中 |

## 4. 编译环境结果

当前本机命令行未发现以下 LaTeX 编译器或构建工具：

- `xelatex`
- `latexmk`
- `tectonic`

因此 `chapter04_rfoc_standalone_check.tex` 目前只能作为检查入口，尚不能视为已经编译通过。最终交付前仍需在有 LaTeX 环境或学校模板工程中完成一次正式编译/导出检查。

## 5. 当前结论

T08-B 现在比“只形成正文草稿”更进一步：正式第 4 章 Markdown/LaTeX 源已经清理掉可见工作流说明，核心图路径和 citation key 也完成静态核验；正文主稿也已同步 EXP-010 后的 RF13-A/RF13-B/RF14-A 负边界口径。

但最终状态仍然是：

```text
T08-B 部分完成 / 可进入最终模板整合；
尚未完成最终 Word/LaTeX 模板整合、参考文献编号生成和正式编译/排版验证。
```

后续不建议继续重写同一份正文。下一步只有两类：

1. 最终学校 Word/LaTeX 模板进入当前 worktree 后，按 `rfoc_final_template_migration_packet.md` 执行迁移和验收。
2. 若导师明确要求继续实验，再按 `rfoc_next_experiment_decision_matrix.md` 重新立题更高保真北京链条复核；不继续 RF10/RF12 裁剪、RF13 小变体、RF14-A 权重微调或简单 R 标量扫描。
