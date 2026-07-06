# Chapter 03 Writing Brief

更新时间：2026-07-05

## 1. 本章一句话主旨

本章在 INS + 雷达 `rho/theta/phi` 跟踪场景中验证 RFOC 的适用边界：通过 RF 点云传播形状、量测统计响应和 reference `K` 误差链条，说明旧 SAR `range+Doppler` 正例不能直接迁移到当前三维位置类量测场景。

## 2. 论证链

推荐论证链：

```text
INS + 雷达 tracking 场景建模
  -> `rho/theta/phi` 量测与 SAR `range+Doppler` 量测结构不同
  -> RFOC 的 RF 点云继承优势需要重新验证
  -> 用 Fisher / CRLB / reference 诊断拆分“可观性”和“RF 统计积分是否更好”
  -> 实验显示当前量测边界下未形成稳定正向性能优势
  -> 给出 RFOC 适用条件和第 3 章算法路线边界
```

## 3. 文献放置

- 场景部分放 INS + 雷达组合 / 跟踪文献。
- 方法部分放 OC / RFOC / FEJ 类文献。
- 验证部分放 CRLB / Fisher 信息和可观性分析文献。

## 4. 实验放置

实验必须围绕新场景，不直接复用旧 SAR 场景表述。

建议按“逐步放宽边界”的方式放置，而不是只放最终失败/成功表：

| 实验层 | 作用 | 当前材料 |
| --- | --- | --- |
| 基线 `rho/theta/phi` | 说明第 3 章原始 tracking 场景中 RF-SUF 与 CKF 接近 | RF00-RF07 |
| 加入速度通道 | 排查“只要速度可观就能激活 RF”的假设 | RF08/RF09 |
| reference 与 shape 诊断 | 判断失败是否来自 reference 口径或 RF 点云没有变形 | RF09-T05、shape、postprop |
| SAR 正例对照 | 给出为什么旧场景有效、当前场景无效的正负证据链 | SAR-vs-RF09-T05 |
| `range+Doppler` tracking 放宽 | 说明量测统计结构会放大 RF 响应，但固定单站仍不足 | RF10 |
| switching/R/局部窗口复核 | 排除任意切换、简单调 R、局部裁剪这三条补救路线 | RF11、RF10-T04、RF12 |

## 5. 可说与慎说

- 可以说：场景变化会影响可观性分析、量测统计响应和滤波一致性。
- 可以说：当前证据支持“RF 点云形状变化本身不是充分条件，关键是量测模型能否把该形状转化为更好的 `Pzz/Pxz/K`”。
- 可以说：`range+Doppler` 比 `rho/theta/phi` 及简单 `rhodot` 扩展更接近 RFOC 激活条件，但当前 tracking runner 里还没有形成稳定正向性能场景。
- 慎说：旧 SAR 场景结论可直接推广到 INS + 雷达 `rho/theta/phi` 场景。
- 慎说：第 3 章已经证明 RFOC 有稳定性能优势。
- 慎说：有 Doppler、速度 Fisher rank 满秩、匹配区切换、调 R 或裁剪局部窗口任意一个条件就足够激活 RFOC。

## 6. 推荐章节结构

1. 场景建模：INS + 雷达 tracking 状态、误差状态、`rho/theta/phi` 量测模型。
2. RFOC 方法与诊断指标：RF-SUF、OC 子空间、`K_better_fraction`、`K_gain`、RMSE/NEES/coverage。
3. 可观性与信息量分析：Fisher rank、CRLB 或 pseudo-CRLB，用于说明量测对状态子空间的直接/间接约束。
4. 能力边界实验：从 `rho/theta/phi` 到 `rhodot`、多视线 `rhodot`、`range+Doppler`、switching/R/局部窗口、RF13-A matching-area schedule 和 RF13-B full SAR statistics 的逐步验证。
5. 讨论与收口：说明当前量测条件下 RFOC 不适合作为正向性能优势主线，并给出更接近 SAR 正例的适用条件。

当前正文草稿入口：`rfoc_boundary_manuscript_section_v1.md`，最新恢复状态见 `rfoc_capability_boundary_status.md`。该文档已经把 EXP-010 后的能力边界结论整理成带公式编号、图号建议和文献占位的正式落版节；公式和图表证据入口见 `rfoc_writing_evidence_index.md` 与 `rfoc_formula_landing_draft.md`，关键引用核验见 `literature_matrix.md`、`rfoc_reference_verification_notes.md` 和 `rfoc_citation_landing_map.md`。后续应进入正式论文模板整合和最终参考文献编号替换。

## 7. 师姐论文可借鉴结构（非强制）

说明：以下内容只作为可借鉴的写作结构，不是本章必须照搬的固定模板。是否采用，要服从本章 INS + 雷达 `r/theta/phi` 场景和 RFOC 机制。

- 可借鉴第 3 章“先坐标/量测模型，后融合或滤波流程，再实验验证”的工程章写法。
- 可借鉴第 4 章用 Fisher 信息 / CRLB 支撑可观测度论述的方式，把“算法效果”与“系统信息量”分开解释。
- 本章可改造成自己的结构：`INS + 雷达场景建模 -> r/theta/phi 量测模型 -> RFOC 约束机制 -> CRLB/Fisher 信息验证 -> 新场景实验`。
- 不应照搬师姐论文第 3 章的多雷达/雷达-红外融合流程，也不应直接继承其传感器噪声独立假设；本章必须围绕 RFOC 和新量测模型重新验证。
