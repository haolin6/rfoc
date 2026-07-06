# SRC 三 sigma 场景三类严谨候选对比

- 日期: 2026-05-13
- 场景: `measurement_scenario=outlier_only`, `outlier_model=variance_burst`, `outlier_sigma_scale=3.0`, `outlier_mean_shift=[0;0]`
- 对比基线: `CKF-15D`
- 主结果: 20 次 Monte Carlo
- 主图: `src_retained_filter_rmse_all_three_rigorous_candidates_credgate_oracle9r_sigma3_mc20.png`
- 阈值扫描图: `src_retained_filter_rmse_all_block_huber_rfoc_cscan_oracle9r_sigma3_mc20.png`

## 1. Covariance Intersection 融合

对两个局部滤波器 `Huber-CKF` 和 `RCKF-RFOC` 的 `p/v` 六维输出做 CI:

```text
Y_CI = w P_H^{-1} + (1-w) P_R^{-1}
P_CI = Y_CI^{-1}
x_CI = P_CI (w P_H^{-1} x_H + (1-w) P_R^{-1} x_R)
```

其中 `w` 通过最小化 `trace(P_CI)` 在固定网格上选择。CI 的优点是不用知道两个局部估计误差的互相关, 因而数学上最保守。实测问题是协方差选择偏向位置收益, 速度收益不稳。

20 次结果:

| Filter | whole pos | whole vel | final pos | final vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF | 187.824 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| CI-Huber-RFOC | 187.735 | 8.24488 | 41.2060 | 9.08363 | 37.2688 | 7.12024 | 46.4980 | 7.98748 |

结论: 若按 p/v 综合指标评价, CI 不是稳定收益候选。但它在位置口径上是连续收益: whole / final / outlier / recovery position 均低于 CKF。因此 CI 不应丢掉, 更适合定位为“位置鲁棒融合”主线, 后续论文写法也更自然。

## 2. Federated / track-to-track 信息融合

按独立局部估计的 information fusion 写作:

```text
Y_F = P_H^{-1} + P_R^{-1}
P_F = Y_F^{-1}
x_F = P_F (P_H^{-1} x_H + P_R^{-1} x_R)
```

这个公式本身清楚, 但严格成立需要两个局部估计误差近似独立。本项目里两个局部滤波器使用同一套 SAR/IMU 数据, 所以这个独立性假设并不完全成立。

20 次结果:

| Filter | whole pos | whole vel | final pos | final vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF | 187.824 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Federated-Huber-RFOC | 187.545 | 8.16058 | 42.0215 | 8.51664 | 37.1081 | 6.96664 | 45.9034 | 7.81855 |

结论: 位置和恢复段有收益, 但 whole/final velocity 不稳; 严谨性还受同源量测相关性限制。

## 3. 状态分块鲁棒更新

构造单滤波器内部的分块增益。令 `K_H` 为 Huber-CKF 量测增益, `K_C` 为名义 CKF/RFOC 量测增益, `S_p` 为只保留位置三行的选择矩阵:

```text
K_B = S_p K_H + (I - S_p) K_C
dx = K_B nu
P+ = P- - K_B Pxz' - Pxz K_B' + K_B S K_B'
```

其中 `nu=z-z_pred`, `S=Pzz+R`。`BlockHuber-RFOC` 在这个分块增益外还保留 RFOC 的 sigma propagation / observability constraint 闭环。它是三类里面最像“一个滤波器”的方案。

20 次阈值扫描:

| Filter | whole pos | whole vel | final pos | final vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF | 187.824 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| BlockHuber-RFOC c0.8 | 187.353 | 8.02443 | 41.6651 | 8.45068 | 38.0594 | 6.41058 | 44.9711 | 7.52141 |
| BlockHuber-RFOC c1.0 | 187.412 | 7.99281 | 41.5937 | 8.35765 | 38.3619 | 6.43054 | 45.9088 | 7.43826 |
| BlockHuber-RFOC c1.2 | 187.464 | 7.97381 | 41.6216 | 8.26942 | 38.6867 | 6.45229 | 46.5332 | 7.39525 |
| BlockHuber-RFOC c1.5 | 187.522 | 7.95853 | 41.7102 | 8.16354 | 39.0749 | 6.47963 | 47.0967 | 7.37069 |

结论: `BlockHuber-RFOC c1.0` 是三类严谨候选中最平衡的版本, whole position / whole velocity / final position / outlier velocity / recovery position / recovery velocity 都优于 CKF。但它的 final velocity 和 outlier position 没有赢 CKF, 因而不能说全指标统治。

## 总结

如果要求“数学表达严谨 + 有稳定整体收益”, 当前推荐 `BlockHuber-RFOC c1.0` 作为后续主线。它是单滤波器内部的分块增益, 比此前 `HuberPos-RFOCVel-Fusion` 更适合写成算法。

如果要求“whole/final/outlier/recovery 的 p/v 全部都赢 CKF”, 三类严谨版本目前都没有满足。此前的 `HuberPos-RFOCVel-Fusion` 输出 RMSE 最好, 但本质更接近 block-endpoint selector, 理论闭合性弱于 `BlockHuber-RFOC`。

## CI 后续关注点

CI 可以作为论文后期重点保留, 但叙述目标应改为 position-focused CI, 不要声称速度也稳定提升。当前可写的稳健结论是:

```text
在三 sigma variance-burst 粗差窗口下, CI-Huber-RFOC 在 whole / final / outlier / recovery 的位置 RMSE 上均优于 CKF, 且不需要已知粗差窗口。代价是速度 RMSE 变差。
```

下一步更合理的 CI 版本不是继续做 6 维 p/v 同权融合, 而是做 position-subspace CI:

```text
Y_p = w P_{H,p}^{-1} + (1-w) P_{R,p}^{-1}
P_p = Y_p^{-1}
p = P_p (w P_{H,p}^{-1} p_H + (1-w) P_{R,p}^{-1} p_R)
```

其中 `w` 只按 `trace(P_p)` 或位置 NEES/RMSE 的验证目标选择。这样论文表述会更诚实: CI 解决位置子空间的未知相关鲁棒融合, 速度子空间另行处理或保留基线滤波器输出。

补充消融见 `src_sigma3_posci_huber_rfoc_ablation_summary.md`。该消融显示: `PosCI(CKF, Huber)` 基本退化为 CKF, `PosCI(CKF, RFOC)` 只有很小 whole/clean 位置收益, 真正有连续位置收益的是 `PosCI(Huber, RFOC)`。
