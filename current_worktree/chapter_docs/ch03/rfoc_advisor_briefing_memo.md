# RFOC 能力边界导师沟通备忘录

更新时间：2026-07-06

本文档用于把 EXP-010 后的 RFOC 探索结论压缩成可和导师讨论的一页式口径。它不替代正式正文 `chapter04_rfoc_formal_manuscript_v1.md`，也不替代实验记录；作用是快速说明：我们发现了什么、证据在哪里、下一步为什么不应继续小调参。

## 1. 一句话结论

当前没有找到可作为第 4 章正向性能优势的 RFOC tracking 场景；但已经形成一个有实验现象支撑的能力边界结论：

```text
RFOC 的 RF-SUF 收益不由速度 rank、点云形状变化、匹配区切换或 OC 补偿任一因素单独决定。
关键在于后验点云传播形状能否被量测非线性统计稳定转化为更接近 high-sample reference 的 Pzz/Pxz/K。
在当前 rho/theta/phi 及简单 rhodot tracking 场景下，这个条件不成立；range+Doppler 方向有机制苗头，但仍不足以形成可交付正例。
```

## 2. 可以直接对外讲的实验链

| 环节 | 实验现象 | 说明 |
| --- | --- | --- |
| 基础 `rho/theta/phi` | RF00-RF07 中 RF-SUF 与 CKF 基本重合，`K_gain` 近 0 | 纯三维位置量测没有自然激活 RF-SUF |
| 速度通道放宽 | RF09 将速度 Fisher rank 提到 3，但白化 reference 后 `K_better_fraction=0.031`、`K_gain=-0.355` | 速度可观性增强不是充分条件 |
| 点云 shape 诊断 | RF09 `sigma_gram_diff=0.164`，但 `Pzz/Pxz/K` diff 只有 `1e-4` 量级 | RF 点云确实变了，但量测统计没有用上这种变化 |
| SAR 正例对照 | clean SAR `range+Doppler` 中 `K_better_fraction=0.983`、`K_gain=0.587` | 正例说明量测统计结构可以把 RF 点云转成正机制响应 |
| RF10 tracking `range+Doppler` | `K_better_fraction=0.566`、`K_gain=0.116`，`Pzz/Pxz/K` diff 到 `1e-1` 量级 | 这是当前 tracking runner 最强机制苗头，但未过筛 |
| RF11/RF12/RF13/RF14 | 任意 switching、局部窗口、matching-area schedule、full SAR statistics、MultiFrameOC 均未稳定通过 | 不能靠小调参或低成本 proxy 构造正例 |

## 3. 最稳妥的论文口径

建议论文写成“适用边界验证”，而不是“RFOC 正向性能证明”。

可以写：

- RFOC 在当前 `rho/theta/phi` tracking 场景下没有稳定形成 RF-SUF reference 优势。
- 失败不是由 reference 口径、点云没有变化、速度 rank 不足、单个 R 标量或 OC 子空间任一因素单独造成。
- SAR 正例和 RF10 说明 `range+Doppler` 量测统计更接近 RF-SUF 激活条件，但固定单站与当前 tracking 几何仍不足以形成正式正例。
- 因此，RFOC 的适用条件应表述为“量测统计结构能够稳定利用后验传播点云形状”，而不是“只要加入 Doppler / 匹配区切换 / OC 就有效”。

不能写：

- RFOC 在本章 tracking 场景中稳定优于 CKF。
- 速度 Fisher rank 满秩即可激活 RFOC。
- RF12-b debug 单次过线可以作为正式正例。
- RF13-A/RF13-B 可以代表北京 SAR 正例。
- OC-like 的一致性改善可以归因于 RF-SUF 点云继承。

## 4. 导师可能追问与回答

| 追问 | 建议回答 |
| --- | --- |
| 既然没有正向性能优势，这章还能写吗？ | 可以写成能力边界验证。它解释了为什么北京 SAR/INS 正例不能直接迁移到 `rho/theta/phi` tracking，并给出了 RF-SUF 何时可能失效的实验证据。 |
| 会不会只是 reference 选错了？ | 已做白化 Gaussian reference 和 postprop reference。Postprop 会缓和 RF09 负结果，但仍不过筛，因此 reference 口径不是主因。 |
| 会不会只是速度信息不够？ | RF09 已把速度 Fisher rank 提到 3 仍失败；RF10 `range+Doppler` 有苗头，说明关键不是 rank 本身，而是量测统计结构如何利用 RF 点云。 |
| 会不会只是没有真实匹配区切换？ | RF13-A 引入 matching-area landmark schedule，switch fraction 达到 `0.627`，但 `K_gain` 为负；RF13-B 补 full SAR statistics 后仍负。匹配区形式本身不是充分条件。 |
| 要不要继续做实验找正例？ | 若要继续，应重建更高保真北京 INS/SAR 链条，重点看 candidate selection、完整误差状态和 reference 差异；不应继续 RF10/RF12 裁剪、RF13 小变体或 RF14-A 权重微调。 |
| 当前对论文最有价值的下一步是什么？ | 不是继续小实验，而是把 `chapter04_rfoc_formal_manuscript_v1.md` / `.tex` 迁入最终学校模板，完成参考文献编号、图件路径和排版检查。 |

## 5. 若导师要求继续实验

只有一种实验方向值得重新立题：

```text
高保真北京链条复核：
复用或迁移北京 INS/SAR 的 candidate selection、完整误差状态、匹配区生成、SAR Doppler 统计和 reference 诊断，解释正例内部为什么成立。
```

不建议继续：

- RF10/RF12 局部窗口裁剪；
- RF11 任意 reference station switching；
- RF13-A/RF13-B 小变体；
- RF14-A decay / velocity weight / indirect weight 扫描；
- 单独扩大或缩小 R 标量。

这些路线已经有足够负证据，继续做的边际收益很低。

## 6. 当前交付状态

| 项目 | 状态 |
| --- | --- |
| 实验探索 | EXP-001 到 EXP-010 已归档，主线已收口 |
| 论文结论 | 能力边界口径已形成 |
| 正式第 4 章正文源 | `chapter04_rfoc_formal_manuscript_v1.md` / `.tex` 已形成 |
| 图件 | 图 4-1 到图 4-8 已复制到 `assets/figures/ch04_rfoc/` |
| 引用 | 核心 citation key 已在 `references.bib` 中，旧 `CH03-Lxxx` 占位已清理 |
| 模板前静态核验 | 已完成 |
| 未完成 | 最终 Word/LaTeX 模板整合、最终参考文献编号、正式编译/排版验证 |
