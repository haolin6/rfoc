# RF-OC tracking smoke 与旧 SAR 场景差异分析

更新时间：2026-07-02

## 1. 现象

旧 SAR `range + Doppler` 场景中，20 次 Monte Carlo 机制验证结果为：

| 算法 | 位置 RMSE / m | 速度 RMSE / m/s | 现象 |
| --- | ---: | ---: | --- |
| CKF-15D | 413.263254 | 9.020507 | 基线 |
| RF-SUF-only-15D | 395.962864 | 9.729236 | 位置改善，速度变差 |
| RF-SUF+VelOC-15D | 394.657318 | 8.031278 | 速度明显改善 |
| RF-SUF+GeomOC-15D | 393.645673 | 8.493771 | 位置略好，速度不如 VelOC |

新的 `rho/theta/phi` tracking smoke 中，已接回名义 INS 机械编排后，5 次 Monte Carlo 结果为：

| 算法 | 位置 RMSE / m | 速度 RMSE / m/s | 现象 |
| --- | ---: | ---: | --- |
| CKF-15D | 61.7974 | 4.2002 | 基线 |
| RF-SUF-only-15D | 61.7974 | 4.2002 | 与 CKF 几乎重合 |
| RF-SUF+PosOC-15D | 62.7125 | 4.3042 | 固定位置 OC 偏保守 |
| RF-SUF+GeomOC-15D | 61.8355 | 4.1587 | 速度略优，但仍非正式优势结论 |

新增机制诊断后，tracking smoke 的关键证据为：

| 算法 | K gain vs reference | K better fraction | 位置 NEES | 速度 NEES | Fisher rank pos/vel |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 4.3627 | 4.3550 | 3 / 0 |
| RF-SUF-only-15D | -0.000 | 0.4867 | 4.3627 | 4.3550 | 3 / 0 |
| RF-SUF+PosOC-15D | -0.000 | 0.4633 | 2.0099 | 1.3550 | 3 / 0 |
| RF-SUF+GeomOC-15D | -0.000 | 0.4833 | 3.0694 | 2.2422 | 3 / 0 |

## 2. 主要原因

### 2.1 新 smoke 场景还没有激发 RF-SUF 的核心作用

RF-SUF 的作用不是改变预测协方差本身，而是在同一个 `P(k|k-1)` 下保留上一帧后验 sigma 点经过动力学传播后的方向结构。它只有在“点云方向结构经过非线性量测后会明显改变 `Pzz/Pxz/K`”时才容易体现差异。

旧 SAR 场景中，这个差异很明显：

| 指标 | RF-SUF-only |
| --- | ---: |
| `Pzz` 差异 | `1.321e-02` |
| `Pxz` 差异 | `4.672e-03` |
| `K` 差异 | `2.180e-02` |
| `K` better fraction | `0.980` |
| `K` gain | `0.854` |

这说明旧 SAR 场景里 RF 点云确实改变了量测统计，并且更接近高采样 reference。

新的 tracking smoke 已经接回名义 INS 机械编排：用 IMU 量测推进姿态、速度和位置，并用 15 维误差状态转移描述位置、速度、姿态误差和 IMU 零偏之间的耦合。但真值轨迹仍采用受控 CV，用于先隔离验证 `rho/theta/phi` 量测链路和 RF-OC 迁移逻辑。也就是说，滤波器内部不再是单纯 CV 传播，但场景本身仍较平滑，雷达量测仍只直接依赖位置，高维 non-local sampling 问题还没有被充分放大。因此 RF-SUF-only 仍容易退化成和 CKF 接近的结果。

新增 reference 诊断也支持这个判断：RF-SUF-only 的 `K gain` 仍近似为 `0`，`K better fraction` 约为 `0.4867`，说明当前 RF 点云并没有像旧 SAR 场景那样比标准 CKF 点云更接近高采样 reference。换句话说，即使接回名义 INS 编排，本轮 tracking smoke 中 RF-SUF 的“点云继承优势”仍没有被明显激发出来。

### 2.2 旧 SAR 有 Doppler，新 `rho/theta/phi` 没有直接速度量测

旧 SAR 量测为：

```text
z = [range, Doppler]^T
```

Doppler 对径向速度有直接敏感性，所以速度子空间能通过量测直接更新。旧结果中 VelOC 把 `K R K^T` 的补偿主要加到速度块，速度 RMSE 从 RF-only 的 `9.729236 m/s` 改到 `8.031278 m/s`。

新 tracking smoke 量测为：

```text
z = [rho, theta, phi]^T
```

它直接约束的是位置，速度只能通过 INS/运动模型传播和多帧量测累积被间接约束。因此旧的 `VelOC` 不能原样搬过来。当前改成 `PosOC` 后，补偿主要进入位置块，但位置本身已经被 `rho/theta/phi` 直接观测，过强补偿容易变成保守化，未必降低 RMSE。

Fisher 代理进一步把这一点量化出来：单帧 `rho/theta/phi` 对位置块的 Fisher rank 为 `3`，对速度块的 Fisher rank 为 `0`，速度 pseudo-CRLB 为 `Inf`。这说明没有 Doppler/range-rate 时，单帧量测不直接提供速度信息，速度只能通过运动模型和多帧累积间接估计。

### 2.3 旧 SAR 有频繁匹配区切换，新 smoke 是固定单雷达几何

旧 SAR 机制验证中，匹配区切换比例为 `0.800`，平均 `48 / 60` 个 SAR 更新发生切换。量测几何和地标来源频繁变化，会让标准 CKF 每步重新采样的点云更容易丢失上一帧传播下来的方向结构。

新的 tracking smoke 只有一个固定雷达，几何变化平滑，没有匹配区切换。此时标准 CKF 从协方差重新采样已经足够稳定，RF-SUF 的优势不容易显现。

### 2.4 已接回名义 INS 编排，但还不是复杂机动/正式验证场景

旧场景使用完整 SAR/INS 误差状态传播，位置、速度、姿态、IMU 零偏之间存在更复杂的耦合。RF-SUF 在这种高维耦合下更可能影响非线性量测积分。

当前 tracking smoke 已经从单纯 CV 传播改为名义 INS 机械编排：

```text
p, v, q <- INS mechanization(acc_m - b_a, gyro_m - b_g)
delta_x <- Phi_INS delta_x + w
```

更新后，姿态和 IMU 零偏会通过名义状态推进、误差状态转移和量测反馈进入滤波链条。需要保留的边界是：真值轨迹仍是 CV，姿态变化很弱，雷达仍为单站 `rho/theta/phi`，没有 SAR 匹配区切换，也没有 Doppler/range-rate。因此它已经不是“6 维位置速度滤波 + 9 维占位”，但仍不是旧 SAR 场景那种强几何变化和强速度观测共同作用的复杂场景。

## 3. 当前结果应该怎么解释

这次 smoke 的正确结论是：

- RF-SUF / RF-OC 已经能在 `rho/theta/phi` 量测链路下运行。
- `rho/theta/phi` 场景下 OC 对象需要重新定义，不能沿用旧 Doppler 驱动的 `VelOC`。
- 当前 smoke 没有明显激发 RF-SUF 的优势，原因主要是 CV 真值轨迹较平滑、固定单雷达、无 Doppler/range-rate、几何变化弱；INS 编排已接回，但还没有复杂机动把高维耦合充分放大。
- 新增 reference 诊断显示 `K gain` 近似为 0，说明 RF 点云在当前场景下没有明显改善非线性统计积分。
- 新增 Fisher 代理显示位置 rank 为 3、速度 rank 为 0，说明 `rho/theta/phi` 单帧没有直接速度观测。
- 新增 NEES / coverage 显示 OC 会显著改变一致性表现，其中 PosOC 明显保守，GeomOC 相对温和；但这些仍只能作为 smoke 诊断，不能写成正式优势结论。
- 不能据此否定 RF-OC，只能说明“当前最小场景太干净 / 太线性 / 太弱耦合”。

## 4. 下一步路线建议

2026-07-04 修正：RF00-RF08 已说明，当前问题不是简单把 5 次 smoke 扩大为 50 次 Monte Carlo 就能解决，而是需要先决定第 3 章的写法和机制边界。

当前更稳妥的路线是：

1. 中期 PPT 只把本结果写成 `rho/theta/phi` 场景迁移、诊断接入和机制边界，不写成正式优势实验。
2. 若采用“可观性边界与一致性修正”路线，整理 RF00 formal、Position-observable OC formal 和已补的多帧 pseudo-CRLB / 可观性代理，再把 WeakVelOC / IndirectOC 定位为一致性修正候选。
3. 若仍追求“RF-OC 性能优势”路线，先重定义 reference 诊断、OC 权重和量测边界；screen 同时通过机制指标与性能指标后，才进入正式 Monte Carlo。
4. 如果研究允许增加径向速度 / Doppler / range-rate 或多雷达速度投影，需要明确这是放宽量测边界后的新实验，不能直接作为原 `rho/theta/phi` 场景结论。
