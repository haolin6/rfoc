# SAR RF-OC 机制验证实验

- 生成时间：2026-06-25 05:31:29
- 蒙特卡洛次数：20
- 高采样参考：每个 SAR 更新帧 2048 个反对称 Gaussian 样本，仅作为数值近似 reference。
- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列，无 VB。
- 匹配区切换比例：0.800；平均切换数：48.0 / 60.0 SAR 更新。
- RF 机制验证口径：先看是否同协方差，再比较当前点云/标准 CKF 点云到高采样 reference 的 `Pzz/Pxz/K` 误差，最后看真实先验误差修正方向。
- OC 机制验证口径：先看 `Delta E_k` 是否按子空间补偿，再用 NEES/coverage 检查最终后验协方差是否更一致。
- Fisher/CRLB 口径：`H^T R_used^{-1} H` 只作为单帧局部几何敏感性代理，不作为严格多帧可观性证明。
- 归档编号：[EXP-027](../../experiment_history/artifacts/EXP-027)

## 全程 RMSE

| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) |
|---|---:|---:|---:|
| CKF-15D | ok | 413.263254 | 9.020507 |
| RF-SUF-only-15D | ok | 395.962864 | 9.729236 |
| RF-SUF+VelOC-15D | ok | 394.657318 | 8.031278 |
| RF-SUF+GeomOC-15D | ok | 393.645673 | 8.493771 |

## RF 机制诊断：全部 SAR 更新帧

| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | Doppler非线性残差RF/CKF |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1.910e-15 | 1.910e-15 | 0.000e+00 | 0.000e+00 | 2.244e-17 | 1.871e+01 / 1.871e+01 | 1.401e+02 / 1.401e+02 |
| RF-SUF-only-15D | 1.773e-15 | 3.255e-05 | 1.321e-02 | 4.672e-03 | 2.180e-02 | 1.165e+01 / 1.514e+01 | 8.905e+01 / 1.222e+02 |
| RF-SUF+VelOC-15D | 1.813e-15 | 3.196e-05 | 1.277e-02 | 4.453e-03 | 2.492e-02 | 1.192e+01 / 1.519e+01 | 9.084e+01 / 1.230e+02 |
| RF-SUF+GeomOC-15D | 1.823e-15 | 3.496e-05 | 1.298e-02 | 4.638e-03 | 2.296e-02 | 1.188e+01 / 1.524e+01 | 9.029e+01 / 1.228e+02 |

## RF 机制诊断：匹配区切换帧

| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | Doppler非线性残差RF/CKF |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1.869e-15 | 1.869e-15 | 0.000e+00 | 0.000e+00 | 2.313e-17 | 1.700e+01 / 1.700e+01 | 9.170e+01 / 9.170e+01 |
| RF-SUF-only-15D | 1.745e-15 | 2.903e-05 | 1.473e-02 | 4.721e-03 | 2.642e-02 | 8.187e+00 / 1.255e+01 | 4.645e+01 / 6.938e+01 |
| RF-SUF+VelOC-15D | 1.802e-15 | 2.830e-05 | 1.415e-02 | 4.450e-03 | 3.031e-02 | 8.517e+00 / 1.262e+01 | 4.862e+01 / 7.025e+01 |
| RF-SUF+GeomOC-15D | 1.826e-15 | 3.204e-05 | 1.444e-02 | 4.673e-03 | 2.785e-02 | 8.463e+00 / 1.267e+01 | 4.794e+01 / 7.001e+01 |

## RF 补证：高采样 reference 对照（全部 SAR 更新帧）

指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。

| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 3.441e-02 / 3.441e-02 | 6.905e-03 / 6.905e-03 | 3.074e-02 / 3.074e-02 | 0.058 | -0.001 |
| RF-SUF-only-15D | 6.156e-03 / 2.242e-02 | 2.064e-03 / 5.305e-03 | 1.088e-02 / 2.403e-02 | 0.980 | 0.854 |
| RF-SUF+VelOC-15D | 5.695e-03 / 2.175e-02 | 2.262e-03 / 5.303e-03 | 1.023e-02 / 2.518e-02 | 0.986 | 0.830 |
| RF-SUF+GeomOC-15D | 5.577e-03 / 2.180e-02 | 2.078e-03 / 5.311e-03 | 1.048e-02 / 2.225e-02 | 0.984 | 0.838 |

## RF 补证：高采样 reference 对照（匹配区切换帧）

指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。

| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 4.095e-02 / 4.095e-02 | 7.965e-03 / 7.965e-03 | 3.778e-02 / 3.778e-02 | 0.072 | -0.001 |
| RF-SUF-only-15D | 6.773e-03 / 2.596e-02 | 1.794e-03 / 5.964e-03 | 1.297e-02 / 2.940e-02 | 0.988 | 0.866 |
| RF-SUF+VelOC-15D | 6.193e-03 / 2.510e-02 | 2.039e-03 / 5.964e-03 | 1.215e-02 / 3.082e-02 | 0.994 | 0.835 |
| RF-SUF+GeomOC-15D | 6.050e-03 / 2.519e-02 | 1.809e-03 / 5.967e-03 | 1.247e-02 / 2.716e-02 | 0.992 | 0.845 |

## 更新方向补证：全部 SAR 更新帧

指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.4819 | 0.1462 | 0.0704 | 0.3377 | 0.1004 | 0.0034 |
| RF-SUF-only-15D | 0.5071 | 0.1507 | 0.0641 | 0.3749 | 0.1046 | 0.0062 |
| RF-SUF+VelOC-15D | 0.3922 | 0.1723 | 0.0537 | 0.3386 | 0.1237 | 0.0307 |
| RF-SUF+GeomOC-15D | 0.3824 | 0.2106 | 0.0524 | 0.3433 | 0.0985 | 0.0270 |

## 更新方向补证：匹配区切换帧

指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.4958 | 0.1538 | 0.0671 | 0.3771 | 0.1243 | 0.0040 |
| RF-SUF-only-15D | 0.5131 | 0.1624 | 0.0612 | 0.4114 | 0.1291 | 0.0073 |
| RF-SUF+VelOC-15D | 0.4077 | 0.1861 | 0.0478 | 0.3683 | 0.1471 | 0.0336 |
| RF-SUF+GeomOC-15D | 0.4005 | 0.2316 | 0.0502 | 0.3873 | 0.1184 | 0.0301 |

## OC 机制诊断

| 算法 | DeltaE_pos | DeltaE_vel | DeltaE_att | DeltaE_bg | DeltaE_ba | Pkk速度收缩比 | A+速度收缩比 | Pkk位置收缩比 | A+位置收缩比 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.851419 | 0.851419 | 0.821704 | 0.821704 |
| RF-SUF-only-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.849205 | 0.849205 | 0.827950 | 0.827950 |
| RF-SUF+VelOC-15D | 3.000e-10 | 2.287e+00 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.816547 | 0.882846 | 0.803129 | 0.803129 |
| RF-SUF+GeomOC-15D | 1.275e+02 | 5.714e-01 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.842071 | 0.861553 | 0.787827 | 0.840925 |

## OC 补证：NIS / NEES / coverage（全部 SAR 更新帧）

指标含义：NIS 自由度为 2，位置/速度 NEES 自由度为 3；95% coverage 越接近 0.95 越说明协方差覆盖与误差更一致。`active` 是实际传入下一帧的后验协方差，`Pkk` 是未加 OC 目标的标准 Kalman 后验协方差。

| 算法 | NIS | NIS 95% | active NEES pos/vel | active 95% pos/vel | Pkk NEES pos/vel | Pkk 95% pos/vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 4.8486 | 0.715 | 26.6605 / 208.1055 | 0.329 / 0.216 | 26.6605 / 208.1055 | 0.329 / 0.216 |
| RF-SUF-only-15D | 6.6341 | 0.630 | 52.2930 / 254.9016 | 0.295 / 0.201 | 52.2862 / 254.6655 | 0.295 / 0.202 |
| RF-SUF+VelOC-15D | 2.8983 | 0.870 | 8.8976 / 28.9953 | 0.532 / 0.284 | 8.8967 / 30.9844 | 0.532 / 0.273 |
| RF-SUF+GeomOC-15D | 2.4715 | 0.898 | 4.9964 / 49.6867 | 0.786 / 0.268 | 5.5811 / 52.2270 | 0.742 / 0.267 |

## Fisher / pseudo-CRLB 局部几何代理

| 算法 | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.000 | 1.000 | 2.725e-02 | 1.475e+00 | 1.476e+02 | 2.370e+00 |
| RF-SUF-only-15D | 2.000 | 1.000 | 2.725e-02 | 1.473e+00 | 1.476e+02 | 2.384e+00 |
| RF-SUF+VelOC-15D | 2.000 | 1.000 | 2.724e-02 | 1.480e+00 | 1.477e+02 | 2.306e+00 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 2.724e-02 | 1.478e+00 | 1.477e+02 | 2.317e+00 |

## 证据审查表

| 逻辑链 | 判定 | 关键数据 | 能证明什么 | 不能证明什么 |
|---|---|---|---|---|
| RF 点云是否更接近 reference | 支持 | K better 0.980, K gain 0.854, Pzz gain 0.616, Pxz gain 0.723 | 可支撑 RF 是否改善 SAR 非线性统计积分近似 | reference 是数值近似，不是解析真值 |
| RF 位置收益是否来自更好的更新方向 | 部分支持 | pos reduction CKF/RF 0.0704/0.0641, pos cosine CKF/RF 0.4819/0.5071 | 可支撑 RF 的位置修正更贴近真实先验误差 | 不能单独证明所有位置误差来源都被 RF 修正 |
| RF 速度子空间未稳定受益 | 不支持 | vel reduction CKF/RF 0.0034/0.0062, vel cosine CKF/RF 0.3377/0.3749, K gain 0.854 | 可解释 RF-only 速度 RMSE 不稳定 | 不能证明速度不可观，只说明该点云策略未稳定改善速度更新 |
| VelOC 是否改善速度后验一致性 | 支持 | vel NEES RF/VelOC 254.9016/28.9953, coverage RF/VelOC 0.201/0.284 | 可支撑 OC 后验覆盖率或 NEES 更合理 | 不能说明固定 VelOC 是全局最优权重 |
| OC 是否不是简单放大 | 支持 | VelOC active/Pkk vel NEES 28.9953/30.9844, coverage 0.284/0.273 | 若 active 比 Pkk 更接近 df=3/0.95，可支撑补偿有一致性收益 | 若只变大但 coverage/NEES 不改善，只能说 RMSE 有效 |
| GeomOC 是否可写成更优 | 不支持 | vel RMSE VelOC/GeomOC 8.031278/8.493771, vel NEES VelOC/GeomOC 28.9953/49.6867 | 若 RMSE 与一致性同时更好，才能写成更优 | 否则只能写成几何解释候选 |

## 结论

- RF-only 相对 CKF：全程位置 4.186%，全程速度 -7.857%。
- RF-only 的预测点云协方差误差为 3.255e-05，标准 CKF 点云协方差误差为 1.773e-15；因此 RF/CKF 差异不是由预测协方差不匹配直接造成。
- RF reference 证据判定：支持。RF-only 到 reference 的 K 误差 1.088e-02，标准 CKF 点到 reference 的 K 误差 2.403e-02；K better fraction 0.980，K gain 0.854。
- RF 更新方向证据判定：部分支持。CKF/RF 的位置 error reduction 为 0.0704/0.0641，位置 correction cosine 为 0.4819/0.5071。
- RF-only 相对标准 CKF 点云的原始量测统计差异仍需保留：Pzz 1.321e-02、Pxz 4.672e-03、K 2.180e-02；切换帧为 Pzz 1.473e-02、Pxz 4.721e-03、K 2.642e-02。
- VelOC 相对 RF-only：全程位置 0.330%，全程速度 17.452%；其 DeltaE_vel 为 2.287e+00，A+速度收缩比从 0.816547 调整到 0.882846。
- OC 一致性证据判定：支持。RF-only/VelOC 的速度 NEES 为 254.9016/28.9953，速度 95% coverage 为 0.201/0.284；VelOC active/Pkk 的速度 NEES 为 28.9953/30.9844。
- GeomOC 相对 VelOC：全程位置 0.256%，全程速度 -5.759%；只有当 RMSE 与 NEES/coverage 同时占优时，才可写成“更优”，否则只能写成“几何自适应解释候选”。
- Fisher 代理显示单帧 range+Doppler 对位置/速度均为局部低秩观测，不能据此声称三维速度完全可观；它只能支持“Doppler 对径向速度更直接敏感，OC 权重需要结合当前几何解释”。

## 图

- [sar_rf_oc_mechanism_validation_full_rmse.png](sar_rf_oc_mechanism_validation_full_rmse.png)：全程位置/速度时间 RMSE。
- [sar_rf_oc_mechanism_validation_rf_stats.png](sar_rf_oc_mechanism_validation_rf_stats.png)：同协方差下 RF 与标准 CKF 点云的量测统计差异。
- [sar_rf_oc_mechanism_validation_oc_chain.png](sar_rf_oc_mechanism_validation_oc_chain.png)：OC 后验补偿链条。
- [sar_rf_oc_mechanism_validation_fisher_crlb.png](sar_rf_oc_mechanism_validation_fisher_crlb.png)：Fisher 信息与 pseudo-CRLB 局部几何代理。
- [sar_rf_oc_mechanism_validation_rf_reference_accuracy.png](sar_rf_oc_mechanism_validation_rf_reference_accuracy.png)：当前点云/标准 CKF 点云到高采样 reference 的误差。
- [sar_rf_oc_mechanism_validation_update_truth.png](sar_rf_oc_mechanism_validation_update_truth.png)：修正量与真实先验误差的方向关系。
- [sar_rf_oc_mechanism_validation_oc_nees_coverage.png](sar_rf_oc_mechanism_validation_oc_nees_coverage.png)：NIS、NEES 和 95% coverage 一致性诊断。
