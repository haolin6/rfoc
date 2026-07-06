# 位置近全可观场景下的 OC 设计与验证

更新时间：2026-07-02

## 1. 问题

当前第 3 章跟踪场景固定为 15 维 INS 误差状态：

```text
x = [dp, dv, dtheta, dbg, dba]
```

量测固定为单雷达：

```text
z = [rho, theta, phi]
```

在这个量测模型下，单帧量测只显式依赖目标位置，不显式依赖速度、姿态和 IMU 零偏。线性化后可写成：

```text
H = [H_p, 0, 0, 0, 0]
```

本轮 50 次 MC 的 Fisher 诊断显示：

```text
position Fisher rank = 3
velocity Fisher rank = 0
```

因此，这不是“位置弱可观”的场景，而是“位置近全可观、速度及其他 INS 误差状态单帧不可直接观测”的场景。

## 2. OC 应该怎么做

现有 OC 的补偿形式为：

```text
Delta_E = W^(1/2) K R K^T W^(1/2)
```

其中 `W` 是状态维度上的 OC 权重。

在位置近全可观的 `rho/theta/phi` 场景中，不应该继续把位置块作为主要 OC 对象。原因是：

- `rho/theta/phi` 已经给了三维位置约束，位置块的信息秩为 3。
- 对位置块再加入 `K R K^T` 补偿，本质上是在后验中重新注入量测噪声，容易把已被量测收紧的位置协方差撑大。
- 位置协方差撑大后会通过预测和更新传播到速度，导致 RMSE 变差或滤波过保守。

因此，合理的 OC 规则应当是：

```text
W_position = 0
```

如果仍然需要 OC，只应当对“非直接量测、但通过状态相关性被更新”的状态做弱补偿。这里测试了两种方案：

1. `WeakVelOC`
   - 固定只补速度块。
   - 权重：`W_velocity = 0.20 I`，位置、姿态、零偏权重为 0。

2. `IndirectOC`
   - 位置权重强制为 0。
   - 对第 4 维以后的非位置状态，按 `K R K^T` 在该状态上的相对更新能量自适应给权重：

```text
eta_i = diag(K R K^T)_i / diag(P_plus)_i
W_i = w_max * eta_i / max(eta), i >= 4
w_max = 0.25
```

这个设计的含义是：位置直接可观，所以不补位置；速度、姿态、零偏只有在确实通过交叉协方差被量测残差更新时，才允许得到小幅一致性补偿。

## 3. 实验设置

- 场景：`rf00_baseline`
- 阶段：`position_observable_oc_formal`
- 运动：CV truth + nominal INS mechanization
- 量测：单雷达 `rho/theta/phi`
- MC：50 次
- 输出目录：

```text
/Users/haolin6/Documents/paper/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf00_baseline/position_observable_oc_formal/
```

新增对照：

- `RF-SUF+WeakVelOC-15D`
- `CKF+WeakVelOC-15D`
- `RF-SUF+IndirectOC-15D`
- `CKF+IndirectOC-15D`

其中 CKF 版本用于判断改善是否来自 RF 点云继承。如果 RF 版本和 CKF 版本重合，则只能说明是协方差补偿效果，不能说明 RF 起作用。

## 4. 50 次 MC 结果

| 算法 | pos RMSE / m | vel RMSE / m/s | pos NEES | vel NEES | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 49.4749 | 4.7061 | 3.2858 | 3.4181 | 0.9303 |
| RF-SUF-only-15D | 49.4749 | 4.7061 | 3.2858 | 3.4178 | 0.9303 |
| RF-SUF+WeakVelOC-15D | 49.4485 | 4.7086 | 3.0752 | 2.6096 | 0.9714 |
| CKF+WeakVelOC-15D | 49.4485 | 4.7086 | 3.0752 | 2.6099 | 0.9714 |
| RF-SUF+IndirectOC-15D | 49.4486 | 4.7086 | 3.0596 | 2.5630 | 0.9730 |
| CKF+IndirectOC-15D | 49.4486 | 4.7086 | 3.0596 | 2.5632 | 0.9730 |
| RF-SUF+PosOC-15D | 51.2134 | 5.3135 | 1.7385 | 1.8556 | 0.9929 |
| RF-SUF+GeomOC-15D | 49.7528 | 4.9228 | 2.3841 | 2.2682 | 0.9856 |

相对 CKF：

- `WeakVelOC` 位置 RMSE 变化约 `-0.05%`，速度 RMSE 变化约 `+0.05%`，基本可认为精度不变。
- `IndirectOC` 位置 RMSE 变化约 `-0.05%`，速度 RMSE 变化约 `+0.05%`，基本可认为精度不变。
- `PosOC` 位置 RMSE 恶化约 `3.51%`，速度 RMSE 恶化约 `12.91%`。
- `GeomOC` 位置 RMSE 恶化约 `0.56%`，速度 RMSE 恶化约 `4.61%`。

## 5. 结论

在位置近全可观的 `rho/theta/phi` 场景中，OC 不应该补位置块。`PosOC` 和当前 `GeomOC` 都会把后验推向过保守，并带来明显 RMSE 恶化。

更合理的 OC 是：

```text
位置块不补；
非位置块只做弱补偿；
补偿强度由间接更新能量或很小固定权重控制；
把它定位为一致性修正，而不是精度提升机制。
```

本轮实验验证了这个判断：`WeakVelOC` 和 `IndirectOC` 能把 NEES 从 CKF 的偏高状态拉近理论维度 3，coverage 也更接近或略高于 0.95；但它们几乎不改善 RMSE，且 RF 版本与 CKF 控制版本重合。因此，该结果不能作为 RF-SUF / RF-OC 的正向激活证据，只能作为“位置全可观场景下 OC 应弱化为一致性补偿”的机制边界。

后续如果要继续让 RF-OC 成为第 3 章正向成果，不能只在这个场景上调整 OC 权重，而应重新定义能让 `rho/theta/phi` 多帧间接可观性进入 OC 的机制。
