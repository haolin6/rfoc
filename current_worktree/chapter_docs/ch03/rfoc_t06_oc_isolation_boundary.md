# T06 OC 子空间与 RF 归因隔离证据表

更新时间：2026-07-06

本文档补强 T06“OC 子空间与权重设计边界”的证据链。核心目的不是重新证明 OC 有用，而是隔离两个容易混淆的现象：

```text
OC-like 协方差补偿能改善 NEES / coverage；
但这不等于 RF-SUF 点云继承被激活，也不等于 RFOC 产生 RMSE 优势。
```

当前第 3 章 `rho/theta/phi` 单雷达场景中，位置块单帧 Fisher rank 为 `3`，速度块单帧 Fisher rank 为 `0`。因此，本章 OC 不能直接照搬 GNSS/INS 中 position / velocity 权重，也不能把位置块作为主要补偿对象。

## 1. 证据来源

| 证据 | 路径 | MC | 用途 |
| --- | --- | ---: | --- |
| VelOC-like formal | `results/rf00_baseline/veloc_like_formal/rf00_baseline_veloc_like_formal_report.md` | 50 | 检查旧 SAR / GNSS 风格速度 OC 迁移到 `rho/theta/phi` 是否有效 |
| Position-observable OC formal | `position_observable_oc_analysis.md`、`results/rf00_baseline/position_observable_oc_formal/...` | 50 | 检查位置近全可观时，OC 是否应避开位置块 |
| Cui 2023 权重核对与 PaperPVOC / NonPVOC | `paper_oc_weight_check_and_nonpv_validation.md` | 50 | 核对原文 OC 权重并验证是否可直接迁移 |
| RF14-A MultiFrameOC screen | `results/rf14_multiframe_oc_info/screen/rf14_multiframe_oc_info_screen_report.md`、`experiment_history/artifacts/EXP-010/` | 10 | 检查滑动多帧信息权重 OC 是否能把 RF10 苗头转成 RF 可归因收益 |

## 2. 关键对照表

| 分支 | RF 版本与 CKF+OC-like 是否重合 | RMSE 现象 | 一致性现象 | RF 机制指标 | 判定 |
| --- | --- | --- | --- | --- | --- |
| RF-SUF-only | 与 CKF 基本重合 | pos / vel RMSE 与 CKF 重合 | NEES / coverage 与 CKF 重合 | `K_better_fraction≈0.491`，`K_gain≈0` | RF 点云未激活 |
| VelOC-like | `RF-SUF+VelOC-like` 与 `CKF+VelOC-like` 几乎完全重合 | 位置 RMSE 恶化约 `1.50%`，速度 RMSE 恶化约 `8.26%` | vel coverage 从 `0.930` 到 `0.995`，但 vel NEES 从 `3.418` 降到 `1.393`，明显偏保守 | `K_better_fraction=0.477`，`K_gain≈0` | 不是 RF 收益；是过保守协方差补偿 |
| WeakVelOC | RF 版本与 CKF 控制重合 | pos / vel RMSE 基本不变，约 `±0.05%` | vel NEES 到 `2.610`，vel coverage 到 `0.971` | `K_better_fraction=0.488`，`K_gain≈0` | 可作为弱一致性修正，不是精度优势 |
| IndirectOC | RF 版本与 CKF 控制重合 | pos / vel RMSE 基本不变，约 `±0.05%` | vel NEES 到 `2.563`，vel coverage 到 `0.973` | `K_better_fraction=0.488`，`K_gain≈0` | 当前最合理的 OC 边界：非位置弱补偿 |
| PosOC | 未设 CKF 控制，但 RF 机制未过 | 位置 RMSE 恶化约 `3.51%`，速度 RMSE 恶化约 `12.91%` | coverage 过高，NEES 偏低 | `K_better_fraction=0.467`，`K_gain≈0` | 位置块主补偿不适合 |
| GeomOC | 未设 CKF 控制，但 RF 机制未过 | 位置 RMSE 恶化约 `0.56%`，速度 RMSE 恶化约 `4.61%` | coverage 偏高，NEES 偏低 | `K_better_fraction=0.486`，`K_gain≈0` | 当前几何 OC 不能写成有效机制 |
| PaperPVOC | `RF-SUF+PaperPVOC` 与 `CKF+PaperPVOC` 重合 | 位置 RMSE 恶化约 `6.11%`，速度 RMSE 恶化约 `7.68%` | pos NEES `1.5866`，过保守 | 未形成 RF 差异 | 原文 position / velocity 权重不能直接迁移 |
| NonPVOC | `RF-SUF+NonPVOC` 与 `CKF+NonPVOC` 重合 | RMSE 基本不变 | NEES 更接近 3，coverage 略升 | 未形成 RF 差异 | 可作为一致性修正候选，不是 RF 激活 |
| MultiFrameOC | `RF-SUF+MultiFrameOC` 未优于 `CKF+MultiFrameOC-like` | screen 中 stress pos / vel 相对 CKF 为 `-4.2% / 0.1%`，且相对 CKF control 略差 | NEES / coverage 有保守化改善，但 CKF control 同样改善且更稳 | `K_better_fraction=0.487`，`K_gain=0.020` | 低成本多帧信息 OC 不能形成 RF 可归因收益 |

## 3. 对 OC 子空间的解释

在当前 `rho/theta/phi` 场景中，量测雅可比可写成：

```text
H = [H_p, 0, 0, 0, 0]
```

位置块已被三维位置量测直接约束。继续对位置块加入 OC 补偿，相当于把已经由量测收紧的后验协方差重新撑大，容易导致 RMSE 恶化。实验中的 `PosOC`、`GeomOC` 和原文 `PaperPVOC` 都表现出这一问题。

如果仍然保留 OC，它更合理的定位是：

```text
位置块不补；
只对速度、姿态、零偏等非直接量测状态做弱补偿；
补偿强度应由间接更新能量或很小固定权重控制；
其作用是改善一致性，而不是制造精度优势。
```

`WeakVelOC` 和 `IndirectOC` 支持这个边界：它们能把 NEES / coverage 拉向更合理范围，但 RF 版本与 CKF 控制版本重合，说明该现象来自协方差补偿，不来自 RF 点云继承。

## 4. 与 Cui 2023 原文的迁移边界

Cui 2023 ROCRCKF 的 OC 权重在 GNSS/INS 场景中为：

```text
position / velocity: eta = 1.01
attitude / sensor biases: eta = 0
```

这个设置适用于原文的 GNSS/INS 位置速度量测和对应可观性结构，不能机械迁移到本章 `rho/theta/phi` 位置近全可观场景。实验中的 `PaperPVOC` 正是该迁移失败的证据：RF 版本与 CKF 控制重合，且 RMSE 明显恶化。

## 5. 能写入论文的结论

可以写：

```text
在当前 rho/theta/phi 场景中，OC 的主要作用是协方差一致性修正；
WeakVelOC、IndirectOC 和 NonPVOC 可以改善 NEES / coverage，
但 RF 版本与 CKF+OC-like 控制几乎重合，因此不能归因于 RF-SUF 点云继承。
位置块主补偿和原文 position/velocity 权重迁移会使滤波过保守并恶化 RMSE。
```

不应写：

```text
OC-like coverage 改善证明 RFOC 有精度优势。
PaperPVOC 可直接迁移到当前 rho/theta/phi 场景。
RF-SUF+OC 优于 CKF，因为它的 NEES/coverage 更好。
```

## 6. 对后续任务的影响

补充本表和 RF14-A 后，T06 可以继续保持“完成到当前边界”。它已足够支撑 T08-B 的归因隔离结论：

```text
现有 OC 变体不能作为 RF-SUF 精度优势；
低成本多帧信息 OC 也未能把 RF10 机制苗头转成可归因收益；
任何 OC 收益都必须相对 CKF+OC-like 控制组成立。
```

因此，后续若继续实验，不应继续在当前 `rho/theta/phi` 单帧位置可观结构上调大位置 OC 权重，也不应继续微调 RF14-A 的 decay 或权重上限；若要继续，只能重新立题更高保真北京链条复核。
