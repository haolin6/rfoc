# SAR RF-OC 机制验证实验

- 生成时间：2026-06-25 05:28:44
- 蒙特卡洛次数：2
- 高采样参考：每个 SAR 更新帧 256 个反对称 Gaussian 样本，仅作为数值近似 reference。
- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列，无 VB。
- 匹配区切换比例：0.800；平均切换数：48.0 / 60.0 SAR 更新。
- RF 机制验证口径：先看是否同协方差，再比较当前点云/标准 CKF 点云到高采样 reference 的 `Pzz/Pxz/K` 误差，最后看真实先验误差修正方向。
- OC 机制验证口径：先看 `Delta E_k` 是否按子空间补偿，再用 NEES/coverage 检查最终后验协方差是否更一致。
- Fisher/CRLB 口径：`H^T R_used^{-1} H` 只作为单帧局部几何敏感性代理，不作为严格多帧可观性证明。
- 归档编号：[EXP-026](../../experiment_history/artifacts/EXP-026)

## 全程 RMSE

| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) |
|---|---:|---:|---:|
| CKF-15D | ok | 228.953208 | 9.058549 |
| RF-SUF-only-15D | ok | 215.245220 | 13.695849 |
| RF-SUF+VelOC-15D | ok | 207.931441 | 8.505448 |
| RF-SUF+GeomOC-15D | ok | 208.223472 | 9.207354 |

## RF 机制诊断：全部 SAR 更新帧

| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | Doppler非线性残差RF/CKF |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.096e-15 | 2.096e-15 | 0.000e+00 | 0.000e+00 | 1.724e-17 | 1.932e+01 / 1.932e+01 | 1.488e+02 / 1.488e+02 |
| RF-SUF-only-15D | 1.720e-15 | 2.209e-05 | 1.457e-02 | 5.085e-03 | 2.473e-02 | 1.059e+01 / 1.490e+01 | 9.455e+01 / 1.269e+02 |
| RF-SUF+VelOC-15D | 1.808e-15 | 2.167e-05 | 1.241e-02 | 4.263e-03 | 2.507e-02 | 1.266e+01 / 1.606e+01 | 1.080e+02 / 1.340e+02 |
| RF-SUF+GeomOC-15D | 1.797e-15 | 4.983e-05 | 1.271e-02 | 4.293e-03 | 4.748e-02 | 1.218e+01 / 1.563e+01 | 1.033e+02 / 1.311e+02 |

## RF 机制诊断：匹配区切换帧

| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | Doppler非线性残差RF/CKF |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.064e-15 | 2.064e-15 | 0.000e+00 | 0.000e+00 | 2.071e-17 | 1.751e+01 / 1.751e+01 | 9.491e+01 / 9.491e+01 |
| RF-SUF-only-15D | 1.692e-15 | 2.223e-05 | 1.697e-02 | 5.403e-03 | 3.017e-02 | 6.788e+00 / 1.199e+01 | 3.977e+01 / 6.753e+01 |
| RF-SUF+VelOC-15D | 1.809e-15 | 2.175e-05 | 1.425e-02 | 4.381e-03 | 3.059e-02 | 9.371e+00 / 1.344e+01 | 5.651e+01 / 7.621e+01 |
| RF-SUF+GeomOC-15D | 1.818e-15 | 5.695e-05 | 1.465e-02 | 4.411e-03 | 5.859e-02 | 8.764e+00 / 1.290e+01 | 5.068e+01 / 7.269e+01 |

## RF 补证：高采样 reference 对照（全部 SAR 更新帧）

指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。

| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 3.815e-02 / 3.815e-02 | 7.226e-03 / 7.226e-03 | 2.941e-02 / 2.941e-02 | 0.050 | -0.001 |
| RF-SUF-only-15D | 3.296e-03 / 2.240e-02 | 1.501e-03 / 5.101e-03 | 6.960e-03 / 2.813e-02 | 0.983 | 0.852 |
| RF-SUF+VelOC-15D | 1.015e-02 / 2.659e-02 | 2.576e-03 / 5.644e-03 | 1.403e-02 / 2.724e-02 | 0.983 | 0.830 |
| RF-SUF+GeomOC-15D | 8.089e-03 / 2.362e-02 | 2.354e-03 / 5.436e-03 | 1.275e-02 / 2.476e-02 | 0.992 | 0.837 |

## RF 补证：高采样 reference 对照（匹配区切换帧）

指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。

| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 4.539e-02 / 4.539e-02 | 8.385e-03 / 8.385e-03 | 3.606e-02 / 3.606e-02 | 0.062 | -0.001 |
| RF-SUF-only-15D | 2.847e-03 / 2.570e-02 | 1.182e-03 / 5.728e-03 | 8.493e-03 / 3.447e-02 | 0.990 | 0.855 |
| RF-SUF+VelOC-15D | 1.142e-02 / 3.092e-02 | 2.528e-03 / 6.410e-03 | 1.733e-02 / 3.335e-02 | 0.979 | 0.818 |
| RF-SUF+GeomOC-15D | 8.843e-03 / 2.723e-02 | 2.248e-03 / 6.142e-03 | 1.573e-02 / 3.024e-02 | 0.990 | 0.828 |

## 更新方向补证：全部 SAR 更新帧

指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.4099 | 0.1332 | 0.0556 | 0.3280 | 0.0938 | 0.0298 |
| RF-SUF-only-15D | 0.3863 | 0.1099 | 0.0428 | 0.3757 | 0.0595 | 0.0211 |
| RF-SUF+VelOC-15D | 0.2671 | 0.1404 | 0.0473 | 0.3181 | 0.1226 | 0.0564 |
| RF-SUF+GeomOC-15D | 0.2466 | 0.1562 | 0.0528 | 0.2626 | 0.1070 | 0.0513 |

## 更新方向补证：匹配区切换帧

指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.4055 | 0.1422 | 0.0504 | 0.3431 | 0.1146 | 0.0355 |
| RF-SUF-only-15D | 0.3933 | 0.1321 | 0.0538 | 0.4015 | 0.0719 | 0.0250 |
| RF-SUF+VelOC-15D | 0.2630 | 0.1599 | 0.0516 | 0.3422 | 0.1469 | 0.0670 |
| RF-SUF+GeomOC-15D | 0.2628 | 0.1753 | 0.0560 | 0.2996 | 0.1286 | 0.0605 |

## OC 机制诊断

| 算法 | DeltaE_pos | DeltaE_vel | DeltaE_att | DeltaE_bg | DeltaE_ba | Pkk速度收缩比 | A+速度收缩比 | Pkk位置收缩比 | A+位置收缩比 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.851764 | 0.851764 | 0.821734 | 0.821734 |
| RF-SUF-only-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.849154 | 0.849154 | 0.830738 | 0.830738 |
| RF-SUF+VelOC-15D | 3.000e-10 | 2.711e+00 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.813887 | 0.879257 | 0.801382 | 0.801382 |
| RF-SUF+GeomOC-15D | 1.600e+02 | 5.237e-01 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.837918 | 0.856805 | 0.785601 | 0.838921 |

## OC 补证：NIS / NEES / coverage（全部 SAR 更新帧）

指标含义：NIS 自由度为 2，位置/速度 NEES 自由度为 3；95% coverage 越接近 0.95 越说明协方差覆盖与误差更一致。`active` 是实际传入下一帧的后验协方差，`Pkk` 是未加 OC 目标的标准 Kalman 后验协方差。

| 算法 | NIS | NIS 95% | active NEES pos/vel | active 95% pos/vel | Pkk NEES pos/vel | Pkk 95% pos/vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 4.8806 | 0.717 | 26.1139 / 243.3866 | 0.342 / 0.233 | 26.1139 / 243.3866 | 0.342 / 0.233 |
| RF-SUF-only-15D | 13.5191 | 0.483 | 164.5699 / 470.4405 | 0.200 / 0.108 | 164.5422 / 469.7159 | 0.200 / 0.117 |
| RF-SUF+VelOC-15D | 3.0972 | 0.850 | 9.1488 / 30.4640 | 0.542 / 0.292 | 9.1477 / 32.2056 | 0.542 / 0.283 |
| RF-SUF+GeomOC-15D | 2.6448 | 0.858 | 4.5367 / 53.3690 | 0.808 / 0.267 | 5.1268 / 55.8540 | 0.783 / 0.267 |

## Fisher / pseudo-CRLB 局部几何代理

| 算法 | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.000 | 1.000 | 2.725e-02 | 1.476e+00 | 1.477e+02 | 2.376e+00 |
| RF-SUF-only-15D | 2.000 | 1.000 | 2.726e-02 | 1.467e+00 | 1.476e+02 | 2.412e+00 |
| RF-SUF+VelOC-15D | 2.000 | 1.000 | 2.724e-02 | 1.480e+00 | 1.477e+02 | 2.322e+00 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 2.724e-02 | 1.479e+00 | 1.477e+02 | 2.331e+00 |

## 证据审查表

| 逻辑链 | 判定 | 关键数据 | 能证明什么 | 不能证明什么 |
|---|---|---|---|---|
| RF 点云是否更接近 reference | 支持 | K better 0.983, K gain 0.852, Pzz gain 0.453, Pxz gain 0.622 | 可支撑 RF 是否改善 SAR 非线性统计积分近似 | reference 是数值近似，不是解析真值 |
| RF 位置收益是否来自更好的更新方向 | 不支持 | pos reduction CKF/RF 0.0556/0.0428, pos cosine CKF/RF 0.4099/0.3863 | 可支撑 RF 的位置修正更贴近真实先验误差 | 不能单独证明所有位置误差来源都被 RF 修正 |
| RF 速度子空间未稳定受益 | 支持 | vel reduction CKF/RF 0.0298/0.0211, vel cosine CKF/RF 0.3280/0.3757, K gain 0.852 | 可解释 RF-only 速度 RMSE 不稳定 | 不能证明速度不可观，只说明该点云策略未稳定改善速度更新 |
| VelOC 是否改善速度后验一致性 | 支持 | vel NEES RF/VelOC 470.4405/30.4640, coverage RF/VelOC 0.108/0.292 | 可支撑 OC 后验覆盖率或 NEES 更合理 | 不能说明固定 VelOC 是全局最优权重 |
| OC 是否不是简单放大 | 支持 | VelOC active/Pkk vel NEES 30.4640/32.2056, coverage 0.292/0.283 | 若 active 比 Pkk 更接近 df=3/0.95，可支撑补偿有一致性收益 | 若只变大但 coverage/NEES 不改善，只能说 RMSE 有效 |
| GeomOC 是否可写成更优 | 不支持 | vel RMSE VelOC/GeomOC 8.505448/9.207354, vel NEES VelOC/GeomOC 30.4640/53.3690 | 若 RMSE 与一致性同时更好，才能写成更优 | 否则只能写成几何解释候选 |

## 结论

- RF-only 相对 CKF：全程位置 5.987%，全程速度 -51.193%。
- RF-only 的预测点云协方差误差为 2.209e-05，标准 CKF 点云协方差误差为 1.720e-15；因此 RF/CKF 差异不是由预测协方差不匹配直接造成。
- RF reference 证据判定：支持。RF-only 到 reference 的 K 误差 6.960e-03，标准 CKF 点到 reference 的 K 误差 2.813e-02；K better fraction 0.983，K gain 0.852。
- RF 更新方向证据判定：不支持。CKF/RF 的位置 error reduction 为 0.0556/0.0428，位置 correction cosine 为 0.4099/0.3863。
- RF-only 相对标准 CKF 点云的原始量测统计差异仍需保留：Pzz 1.457e-02、Pxz 5.085e-03、K 2.473e-02；切换帧为 Pzz 1.697e-02、Pxz 5.403e-03、K 3.017e-02。
- VelOC 相对 RF-only：全程位置 3.398%，全程速度 37.898%；其 DeltaE_vel 为 2.711e+00，A+速度收缩比从 0.813887 调整到 0.879257。
- OC 一致性证据判定：支持。RF-only/VelOC 的速度 NEES 为 470.4405/30.4640，速度 95% coverage 为 0.108/0.292；VelOC active/Pkk 的速度 NEES 为 30.4640/32.2056。
- GeomOC 相对 VelOC：全程位置 -0.140%，全程速度 -8.252%；只有当 RMSE 与 NEES/coverage 同时占优时，才可写成“更优”，否则只能写成“几何自适应解释候选”。
- Fisher 代理显示单帧 range+Doppler 对位置/速度均为局部低秩观测，不能据此声称三维速度完全可观；它只能支持“Doppler 对径向速度更直接敏感，OC 权重需要结合当前几何解释”。

## 图

- [sar_rf_oc_mechanism_validation_full_rmse.png](sar_rf_oc_mechanism_validation_full_rmse.png)：全程位置/速度时间 RMSE。
- [sar_rf_oc_mechanism_validation_rf_stats.png](sar_rf_oc_mechanism_validation_rf_stats.png)：同协方差下 RF 与标准 CKF 点云的量测统计差异。
- [sar_rf_oc_mechanism_validation_oc_chain.png](sar_rf_oc_mechanism_validation_oc_chain.png)：OC 后验补偿链条。
- [sar_rf_oc_mechanism_validation_fisher_crlb.png](sar_rf_oc_mechanism_validation_fisher_crlb.png)：Fisher 信息与 pseudo-CRLB 局部几何代理。
- [sar_rf_oc_mechanism_validation_rf_reference_accuracy.png](sar_rf_oc_mechanism_validation_rf_reference_accuracy.png)：当前点云/标准 CKF 点云到高采样 reference 的误差。
- [sar_rf_oc_mechanism_validation_update_truth.png](sar_rf_oc_mechanism_validation_update_truth.png)：修正量与真实先验误差的方向关系。
- [sar_rf_oc_mechanism_validation_oc_nees_coverage.png](sar_rf_oc_mechanism_validation_oc_nees_coverage.png)：NIS、NEES 和 95% coverage 一致性诊断。
