# 第 3 章 RFOC 机制逻辑草案

更新时间：2026-07-05

本文档记录当前可以从实验现象中抽出的 RFOC 机制逻辑。它不是最终论文结论，而是下一轮实验和后续章节表述的工作草案。

## 1. 当前最小机制链

当前证据支持的最小机制链是：

```text
上一拍后验点云
  -> 预测传播后的 RF 点云形状
  -> 当前量测模型下的 Pzz / Pxz / K 统计响应
  -> 相对 reference 的 Kalman gain 改善或恶化
  -> 是否能转化为 RMSE / NEES / coverage 收益
```

这里最关键的中间环节不是“RF 点云是否发生形状变化”，而是“这种形状变化进入当前量测统计后是否能得到更接近 reference 的 `Pzz/Pxz/K`”。

## 2. 已有证据

| 现象 | 实验证据 | 机制含义 |
| --- | --- | --- |
| RF09 中速度 Fisher rank 已经达到 `3`，但 RF-SUF-only 仍失败 | RF09 `screen` 与 `t05_ref_whitened_screen` | 速度子空间直接满秩可观不是充分条件 |
| RF09 中 RF 点云确实变形 | `t05_shape_screen`：`sigma_gram_diff=0.164`，`pair_symmetry_err=0.157` | 失败不是因为 RF 点云完全没有动起来 |
| RF09 变形没有转成有用量测统计 | `t05_shape_screen`：`Pzz/Pxz/K` used-vs-std diff 只有 `1.55e-4 / 1.49e-4 / 1.98e-4`，`K_gain=-0.355` | `rho/theta/phi+3rhodot` 当前统计结构没有利用 RF 点云形状 |
| SAR 正例给出相反链条 | `t05_sar_shape_screen`：`Pzz/Pxz/K` used-vs-std diff 为 `1.432e-02 / 5.093e-03 / 1.885e-02`，`K_better_fraction=0.983`，`K_gain=0.587` | SAR `range+Doppler` 能把 RF 点云形状转成更好的量测统计 |
| Postprop reference 不能扭转 RF09 负结果 | `t05_postprop_ref_screen`：RF-SUF-only 从 Gaussian `0.031 / -0.355` 变为 postprop `0.318 / -0.030`，`ESS=0.651` | Gaussian reference 不是 RF09 失败的主要解释；reference 口径会缓和负结果，但无法制造机制通过 |
| RF10 给出第 3 章 tracking 机制苗头 | `rf10_range_doppler_only/screen`：RF-SUF-only `K_better_fraction=0.566`、`K_gain=0.116`，`Pzz/Pxz/K` diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01` | `range+Doppler` 能显著放大量测统计响应；固定单站仍未过筛，下一步需要 SAR-like 视线/匹配区切换 |
| RF11 任意 switching 反而削弱响应 | `rf11_switching_range_doppler/debug`：RF-SUF-only `K_better_fraction=0.164`、`K_gain=0.039`，`Pzz/Pxz/K` diff 为 `5.424e-04 / 4.990e-04 / 3.711e-03` | tracking runner 中随意切换 reference station 不是北京 SAR 匹配区切换的等价机制 |
| RF10 R 尺度不是简单解 | `t04_rscale0p5_screen`：RF-SUF-only `K_better_fraction=0.543`、`K_gain=0.100`；`R x2` debug 中 `K_gain=-0.254` | RF10 卡线不是单一 R 标量问题；需要找出哪些 update/几何时段贡献正响应 |
| RF10 正响应是局部几何/时段现象 | `t07_update_profile_screen`：top K-gain updates 集中在 `9.6-14.4 s` 接近段和 `46.4 s` 恢复点，bottom updates 集中在 `20.8-30.4 s` | `range+Doppler` 是机制入口，但不是全局充分条件；下一步应把正响应几何拉长或重复 |
| RF12 局部窗口不能稳定复现正例 | `rf12b_tight_positive_kernel/screen`：RF-SUF-only 从 debug `0.714 / 0.157` 回落到 screen `0.429 / 0.099` | 不能继续靠裁剪局部窗口挑正响应；RF10-RF12 更适合写成能力边界 |
| 多个 OC 变体被 CKF+OC-like 复现 | RF00-VelOC、RF00-PosObservableOC、RF00-PaperNonPVOC、RF09 | 当前 OC 变化主要像协方差保守化或一致性修正，不能直接写成 RF 点云贡献 |

## 3. 当前可表述判断

当前可以谨慎表述为：

1. RFOC 的有效性不只取决于是否存在直接速度量测，也不只取决于速度 Fisher rank 是否满秩。
2. RF 点云继承产生了不同于 CKF 标准点云的传播形状，但这种形状必须经过量测非线性统计结构转化为更准确的 `Pzz/Pxz/K`，才可能形成可观测的滤波收益。
3. 在 SAR `range+Doppler` 正例中，这个转化链条是存在的；在当前 RF09 `rho/theta/phi+3rhodot` tracking 场景中，这个转化链条是断裂的。
4. Postprop reference 复核后，当前 RF09 失败不能主要归因于 Gaussian `P_pred` reference 偏向 CKF；若要寻找正向场景，应向更接近 SAR `range+Doppler` 的量测结构移动。
5. RF11 和 T04 复核后，RF10 的缺口不能靠任意 station switching 或 R 标量缩放简单补上。
6. EXP-006 表明 RF10 的正响应来自局部几何/时段组合。
7. EXP-007 表明裁剪这些局部窗口不能稳定转成 screen 正例。
8. 因此第 3 章如果继续使用当前 tracking 量测结构，RFOC 更适合被写成能力边界或诊断负例。

## 4. 不能过度表述的地方

- 不能说“RFOC 已经在第 3 章 tracking 场景有效”，因为 RF09 和现有 `rho/theta/phi` 变体都没有通过机制和性能双验收。
- 不能说“有 Doppler 就一定有效”，因为 RF08 单站 `rhodot` 和 RF09 多视线 `rhodot` 都失败。
- 不能说“匹配区切换足够有效”，因为 SAR 轨迹加 `rho/theta/phi` 替换消融仍失败。
- 不能把 OC-alone 或 CKF+OC-like 能复现的收益归因于 RF-SUF。
- 不能把当前 T05 smoke/screen 直接写成正式论文表格；它目前是机制诊断证据。

## 5. 已收窄的问题

此前最危险的未闭合问题是 reference 口径：

> Gaussian `P_pred` high-sample reference 是否错误地把“上一拍后验点云传播”这种 RF 目标判成了失败？

`T05-postprop-reference` 已经完成。结果显示，postprop reference 会缓和 RF09 负结果，但不会让 RF-SUF-only 通过机制筛选。因此后续不宜继续把主要精力放在 reference 尺子本身，而应转向量测结构。

## 6. 决策规则

- 若继续找正向 RFOC 场景，不应继续裁剪 RF10 局部窗口；应先整理能力边界，或换到初始协方差 / reference 稳定性 / 更真实 SAR 匹配区 proxy 等新维度。
- 若继续坚持 `rho/theta/phi+3rhodot`，应把它写成能力边界负例，不再作为正向性能优势候选。
- 若后续只有 OC 变体改善而 RF-SUF-only 不改善，则不能写成 RF 机制优势，只能进入 T06 的 OC 子空间归因。
