# RFOC 最终模板迁移包

更新时间：2026-07-06

本文档把 T08-B 的“最终 Word/LaTeX 模板整合”拆成可执行步骤。当前工作限定在 `/Users/haolin6/Documents/paper-rfoc-explore`，不修改 `/Users/haolin6/Documents/paper`。

## 1. 当前判断

当前 worktree 内已经有正式第 4 章正文主稿、LaTeX 章节片段、稳定图件副本和 BibTeX 条目；模板前静态核验已确认核心图路径和 citation key 可追踪。但没有发现最终学校 Word/LaTeX 主模板，`论文解析填写模板.md` 只是论文阅读解析模板。因此目前只能完成“模板迁移包”和静态核验，不能标记为最终交付完成。

默认章号采用 `thesis_workflow/thesis_outline.md` 的正式论文结构：

```text
工作流 chapters/ch03 -> 正式论文第 4 章
```

如果后续导师要求 RFOC 仍作为正文第 3 章，则回退到 `rfoc_boundary_manuscript_section_v1.md`、`rfoc_figure_table_manifest.md` 和图 3-x / 表 3-x 口径；实验 artifact 和证据 ID 仍保留 `CH03`，不随正式章号改名。

## 2. 迁移输入

| 用途 | 文件或目录 | 当前状态 |
| --- | --- | --- |
| Markdown 主稿 | `chapter04_rfoc_formal_manuscript_v1.md` | 可进入 Word 或通用正文模板 |
| LaTeX 片段 | `chapter04_rfoc_formal_manuscript_v1.tex` | 可进入 LaTeX 模板 |
| Standalone 检查入口 | `chapter04_rfoc_standalone_check.tex` | 可在有 XeLaTeX 环境时做章节级编译 |
| 图件副本 | `../../assets/figures/ch04_rfoc/` | 图 4-1 到图 4-8 已复制 |
| 图表落版包 | `rfoc_formal_ch04_figure_table_pack.md` | 已给出正文/附录取舍和图注 |
| 引用映射 | `rfoc_citation_landing_map.md` | 已把 CH03-Lxxx 映射到 BibTeX key |
| BibTeX | `../../assets/bib/references.bib` | 已含核心条目 |
| 完成审计 | `rfoc_t08_formal_delivery_audit.md` | 当前状态仍为部分完成 |
| 静态核验 | `rfoc_t08_static_landing_check.md` | 模板前图路径、citation key、旧占位和编译环境检查记录 |

## 3. LaTeX 模板迁移步骤

若最终论文使用 LaTeX 模板，按以下顺序操作：

1. 把 `chapter04_rfoc_formal_manuscript_v1.tex` 放入最终模板的章节目录，或在主文件中用 `\input{...}` 引入该片段。
2. 若最终模板已经在主文件中写了 `\chapter{...}`，则删除片段开头的 `\chapter{...}`，只保留 `\section` 及以下内容；若模板按章节文件自带标题组织，则保留当前 `\chapter`。
3. 当前公式使用手动 `\tag{4-x}` 固定编号。若学校模板自动按章编号，优先改为自动编号并保留 `\label`；若模板要求正文先固定编号，可暂时保留 `\tag{4-x}`，最终全文统一时再去掉。
4. 当前核心图路径相对 `chapters/ch03` 为 `../../assets/figures/ch04_rfoc/<file>.png`。最终模板若有统一 figures 目录，应从 `thesis_workflow/assets/figures/ch04_rfoc/` 二次复制，并把 `\includegraphics` 路径改为模板约定路径。
5. 把 `thesis_workflow/assets/bib/references.bib` 中本章条目合并到最终论文 `.bib`，或保持独立 bib 文件并在主文件中引用。
6. 编译后检查图、表、长表和公式是否跨页或溢出，再决定是否把图 4-3、图 4-5、图 4-6、图 4-8 移入附录。

最低编译核验命令建议：

```bash
xelatex <main>.tex
bibtex <main>
xelatex <main>.tex
xelatex <main>.tex
```

当前本机没有 `xelatex`、`latexmk` 或 `tectonic`，所以这一步尚未执行。

## 4. Word 模板迁移步骤

若最终论文使用 Word 模板，按以下顺序操作：

1. 以 `chapter04_rfoc_formal_manuscript_v1.md` 作为正文主源，不从旧草稿重新拼接。
2. 公式按式 (4-1) 到式 (4-15) 逐条转为 Word 公式对象；迁移时保持符号、下标和矩阵结构一致。
3. 图件从 `thesis_workflow/assets/figures/ch04_rfoc/` 插入，图题采用 `rfoc_formal_ch04_figure_table_pack.md` 的正式图注。
4. 正文优先保留图 4-1、图 4-2、图 4-4、图 4-7；图 4-3、图 4-5、图 4-6、图 4-8 可按篇幅放入附录。
5. 表 4-2、表 4-3、表 4-4 优先进入正文；表 4-1 若篇幅紧张可转为附录或删去。
6. BibTeX citation key 在 Word 中替换为最终参考文献编号；替换前保留 `rfoc_citation_landing_map.md` 作为追踪依据。

## 5. 最小正文组合

若模板篇幅有限，保留以下最小组合即可支撑 T08-B：

| 类型 | 编号 | 用途 |
| --- | --- | --- |
| 图 | 图 4-1 | 信息结构与多帧 Fisher/pseudo-CRLB 解释 |
| 图 | 图 4-2 | RF09 负例机制定位 |
| 图 | 图 4-4 | RF10 `range+Doppler` 机制苗头 |
| 图 | 图 4-7 | RF12-b 10MC 复核失败 |
| 表 | 表 4-2 | 量测通道能力边界 |
| 表 | 表 4-3 | RF 点云 shape 正负对照 |
| 表 | 表 4-4 | 最终能力边界结论 |

这组材料能支撑的结论是：RFOC 在当前 `rho/theta/phi` tracking 场景下没有稳定正向性能证据，但失败不是由 reference 口径、速度 rank、单个 R 标量或 OC 子空间任一因素单独造成，而是受量测统计结构和几何演化共同限制。

## 6. 验收标准

只有同时满足以下条件，T08-B 才能从“部分完成”改为“最终写作交付完成”：

- 章节主稿已经进入最终 Word/LaTeX 模板；
- 图件已经按最终模板路径插入或确认可被模板引用；
- citation key 已替换为最终参考文献编号，或最终 `.bib` 已能成功生成编号；
- 公式、图、表编号与全文一致，没有 `CH03-Lxxx`、旧图号或占位文本残留；
- 至少完成一次正式编译、导出或人工排版检查；
- 正文仍保持能力边界口径，没有写成“RFOC 稳定优于 CKF”。

## 7. 回撤与下一步

若短期内拿不到最终模板，不建议继续把同一内容改写多遍。当前可做的收口动作只有：

1. 等最终模板进入 `paper-rfoc-explore` 后按本文档迁移。
2. 若导师要求最后一轮实验，只能重新立题做更高保真北京 INS/SAR 链条复核；不继续 RF10/RF12 局部窗口、任意 switching、RF13 小变体、RF14-A 权重微调或简单 R 缩放。
3. 若正式论文最终改回第 3 章口径，则使用 `rfoc_boundary_manuscript_section_v1.md` 和 `rfoc_figure_table_manifest.md`，不要手动改实验 artifact 编号。
