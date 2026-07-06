# SAR RTP RF-OC 量测消融实验

- 生成时间：2026-07-02 10:46:42
- 蒙特卡洛次数：1
- 高采样参考：每个 SAR 更新帧 64 个反对称 Gaussian 样本，仅作为数值近似 reference。
- 场景：clean SAR/INS，原始轨迹与固定匹配区序列不变，仅将量测由 range + Doppler 改为 rho/theta/phi，无 VB。
- 匹配区切换比例：0.800；平均切换数：48.0 / 60.0 SAR 更新。
- RF 机制验证口径：先看是否同协方差，再比较当前点云/标准 CKF 点云到高采样 reference 的 `Pzz/Pxz/K` 误差，最后看真实先验误差修正方向。
- OC 机制验证口径：先看 `Delta E_k` 是否按子空间补偿，再用 NEES/coverage 检查最终后验协方差是否更一致。
- Fisher/CRLB 口径：`H^T R_used^{-1} H` 只作为单帧局部几何敏感性代理，不作为严格多帧可观性证明。
- 归档编号：[EXP-031](../../experiment_history/artifacts/EXP-031)

## 全程 RMSE

| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) |
|---|---:|---:|---:|
| CKF-15D | ok | 315.268758 | 8.706140 |
| RF-SUF-only-15D | ok | 314.500687 | 8.699971 |
| RF-SUF+VelOC-15D | ok | 313.739355 | 6.327454 |
| CKF+VelOC-like-15D | ok | 314.519003 | 6.442915 |
| RF-SUF+GeomOC-15D | ok | 313.842382 | 7.934469 |

## RF 机制诊断：全部 SAR 更新帧

| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | theta非线性残差RF/CKF |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.101e-15 | 2.101e-15 | 0.000e+00 | 0.000e+00 | 1.588e-11 | 5.769e+00 / 5.769e+00 | 3.577e-04 / 3.577e-04 |
| RF-SUF-only-15D | 1.988e-15 | 1.376e-05 | 7.903e-04 | 4.827e-04 | 1.602e-03 | 6.034e+00 / 5.682e+00 | 4.728e-04 / 3.677e-04 |
| RF-SUF+VelOC-15D | 1.964e-15 | 1.409e-05 | 8.446e-04 | 5.065e-04 | 1.467e-03 | 5.980e+00 / 5.690e+00 | 4.673e-04 / 3.912e-04 |
| CKF+VelOC-like-15D | 2.046e-15 | 2.046e-15 | 0.000e+00 | 0.000e+00 | 4.611e-10 | 5.777e+00 / 5.777e+00 | 3.816e-04 / 3.816e-04 |
| RF-SUF+GeomOC-15D | 2.067e-15 | 1.260e-05 | 8.249e-04 | 4.728e-04 | 1.539e-03 | 6.082e+00 / 5.692e+00 | 4.383e-04 / 3.925e-04 |

## RF 机制诊断：匹配区切换帧

| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | theta非线性残差RF/CKF |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.083e-15 | 2.083e-15 | 0.000e+00 | 0.000e+00 | 1.985e-11 | 7.086e-01 / 7.086e-01 | 2.958e-05 / 2.958e-05 |
| RF-SUF-only-15D | 1.968e-15 | 2.710e-06 | 7.941e-06 | 4.819e-05 | 3.577e-04 | 5.314e-01 / 5.992e-01 | 9.334e-05 / 4.210e-05 |
| RF-SUF+VelOC-15D | 2.000e-15 | 3.134e-06 | 7.245e-05 | 7.647e-05 | 1.811e-04 | 4.628e-01 / 6.071e-01 | 7.883e-05 / 6.049e-05 |
| CKF+VelOC-like-15D | 2.039e-15 | 2.039e-15 | 0.000e+00 | 0.000e+00 | 5.764e-10 | 7.164e-01 / 7.164e-01 | 4.852e-05 / 4.852e-05 |
| RF-SUF+GeomOC-15D | 2.027e-15 | 1.219e-06 | 4.912e-05 | 3.469e-05 | 2.695e-04 | 5.904e-01 / 6.096e-01 | 4.340e-05 / 6.289e-05 |

## RF 补证：高采样 reference 对照（全部 SAR 更新帧）

指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。

| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 2.421e-04 / 2.421e-04 | 3.713e-04 / 3.713e-04 | 2.165e-02 / 2.115e-03 | 0.000 | -9446.183 |
| RF-SUF-only-15D | 7.559e-04 / 1.308e-04 | 2.378e-04 / 3.807e-04 | 2.105e-02 / 2.151e-03 | 0.017 | -9568.679 |
| RF-SUF+VelOC-15D | 7.191e-04 / 1.407e-04 | 2.220e-04 / 3.843e-04 | 2.021e-02 / 2.173e-03 | 0.033 | -6050.138 |
| CKF+VelOC-like-15D | 2.477e-04 / 2.477e-04 | 3.753e-04 / 3.753e-04 | 2.097e-02 / 2.138e-03 | 0.000 | -5776.296 |
| RF-SUF+GeomOC-15D | 7.867e-04 / 1.371e-04 | 2.508e-04 / 3.849e-04 | 2.087e-02 / 2.177e-03 | 0.050 | -3801.595 |

## RF 补证：高采样 reference 对照（匹配区切换帧）

指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。

| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 2.088e-04 / 2.088e-04 | 8.630e-05 / 8.630e-05 | 1.990e-02 / 1.594e-04 | 0.000 | -10382.854 |
| RF-SUF-only-15D | 6.307e-05 / 6.947e-05 | 6.106e-05 / 9.821e-05 | 2.016e-02 / 2.047e-04 | 0.000 | -10483.424 |
| RF-SUF+VelOC-15D | 1.510e-05 / 8.057e-05 | 3.992e-05 / 1.012e-04 | 1.934e-02 / 2.207e-04 | 0.000 | -6740.746 |
| CKF+VelOC-like-15D | 2.143e-04 / 2.143e-04 | 8.993e-05 / 8.993e-05 | 1.927e-02 / 1.769e-04 | 0.000 | -6449.325 |
| RF-SUF+GeomOC-15D | 1.014e-04 / 7.570e-05 | 7.695e-05 / 1.019e-04 | 2.005e-02 / 2.243e-04 | 0.021 | -4166.995 |

## 更新方向补证：全部 SAR 更新帧

指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.7825 | 0.2295 | 0.1841 | 0.6856 | 0.0637 | 0.0461 |
| RF-SUF-only-15D | 0.7838 | 0.2261 | 0.1862 | 0.6926 | 0.0622 | 0.0427 |
| RF-SUF+VelOC-15D | 0.5452 | 0.3431 | 0.1833 | 0.4660 | 0.1522 | 0.0822 |
| CKF+VelOC-like-15D | 0.5473 | 0.3462 | 0.1831 | 0.4601 | 0.1517 | 0.0867 |
| RF-SUF+GeomOC-15D | 0.5959 | 0.3448 | 0.2264 | 0.5139 | 0.0737 | 0.0498 |

## 更新方向补证：匹配区切换帧

指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.7517 | 0.2159 | 0.1654 | 0.6673 | 0.0599 | 0.0388 |
| RF-SUF-only-15D | 0.7531 | 0.2122 | 0.1676 | 0.6755 | 0.0581 | 0.0347 |
| RF-SUF+VelOC-15D | 0.5139 | 0.3134 | 0.1575 | 0.4742 | 0.1400 | 0.0714 |
| CKF+VelOC-like-15D | 0.5161 | 0.3166 | 0.1572 | 0.4663 | 0.1391 | 0.0769 |
| RF-SUF+GeomOC-15D | 0.5747 | 0.3226 | 0.2013 | 0.5023 | 0.0667 | 0.0395 |

## OC 机制诊断

| 算法 | DeltaE_pos | DeltaE_vel | DeltaE_att | DeltaE_bg | DeltaE_ba | Pkk速度收缩比 | A+速度收缩比 | Pkk位置收缩比 | A+位置收缩比 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.809801 | 0.809801 | 0.713633 | 0.713633 |
| RF-SUF-only-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.809276 | 0.809276 | 0.714080 | 0.714080 |
| RF-SUF+VelOC-15D | 3.000e-10 | 7.571e+00 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.753167 | 0.889264 | 0.595981 | 0.595981 |
| CKF+VelOC-like-15D | 3.000e-10 | 7.644e+00 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.753161 | 0.889068 | 0.594999 | 0.594999 |
| RF-SUF+GeomOC-15D | 4.494e+01 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.858428 | 0.858428 | 0.562619 | 0.759089 |

## OC 补证：NIS / NEES / coverage（全部 SAR 更新帧）

指标含义：NIS 自由度为 3，位置/速度 NEES 自由度为 3；95% coverage 越接近 0.95 越说明协方差覆盖与误差更一致。`active` 是实际传入下一帧的后验协方差，`Pkk` 是未加 OC 目标的标准 Kalman 后验协方差。

| 算法 | NIS | NIS 95% | active NEES pos/vel | active 95% pos/vel | Pkk NEES pos/vel | Pkk 95% pos/vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 9.7980 | 0.450 | 61.4124 / 267.1296 | 0.267 / 0.117 | 61.4124 / 267.1296 | 0.267 / 0.117 |
| RF-SUF-only-15D | 9.8324 | 0.450 | 62.0426 / 271.7845 | 0.267 / 0.117 | 62.0365 / 271.6324 | 0.267 / 0.117 |
| RF-SUF+VelOC-15D | 3.2046 | 0.850 | 4.9519 / 7.0764 | 0.783 / 0.717 | 4.9514 / 7.9756 | 0.783 / 0.667 |
| CKF+VelOC-like-15D | 3.2093 | 0.850 | 4.8971 / 6.9928 | 0.783 / 0.717 | 4.8971 / 7.8870 | 0.783 / 0.667 |
| RF-SUF+GeomOC-15D | 3.8278 | 0.783 | 5.6768 / 50.0955 | 0.800 / 0.317 | 7.2639 / 50.0842 | 0.700 / 0.317 |

## Fisher / pseudo-CRLB 局部几何代理

| 算法 | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 3.000 | 0.000 | 4.135e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |
| RF-SUF-only-15D | 3.000 | 0.000 | 4.135e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |
| RF-SUF+VelOC-15D | 3.000 | 0.000 | 4.135e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |
| CKF+VelOC-like-15D | 3.000 | 0.000 | 4.135e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 4.135e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |

## 证据审查表

| 逻辑链 | 判定 | 关键数据 | 能证明什么 | 不能证明什么 |
|---|---|---|---|---|
| RF 点云是否更接近 reference | 部分支持 | K better 0.017, K gain -9568.679, Pzz gain -1.978, Pxz gain 0.644 | 可支撑 RF 是否改善 SAR 非线性统计积分近似 | reference 是数值近似，不是解析真值 |
| RF 位置收益是否来自更好的更新方向 | 支持 | pos reduction CKF/RF 0.1841/0.1862, pos cosine CKF/RF 0.7825/0.7838 | 可支撑 RF 的位置修正更贴近真实先验误差 | 不能单独证明所有位置误差来源都被 RF 修正 |
| RF 速度子空间未稳定受益 | 支持 | vel reduction CKF/RF 0.0461/0.0427, vel cosine CKF/RF 0.6856/0.6926, K gain -9568.679 | 可解释 RF-only 速度 RMSE 不稳定 | 不能证明速度不可观，只说明该点云策略未稳定改善速度更新 |
| VelOC 是否改善速度后验一致性 | 支持 | vel NEES RF/VelOC 271.7845/7.0764, coverage RF/VelOC 0.117/0.717 | 可支撑 OC 后验覆盖率或 NEES 更合理 | 不能说明固定 VelOC 是全局最优权重 |
| OC 是否不是简单放大 | 支持 | VelOC active/Pkk vel NEES 7.0764/7.9756, coverage 0.717/0.667 | 若 active 比 Pkk 更接近 df=3/0.95，可支撑补偿有一致性收益 | 若只变大但 coverage/NEES 不改善，只能说 RMSE 有效 |
| GeomOC 是否可写成更优 | 不支持 | vel RMSE VelOC/GeomOC 6.327454/7.934469, vel NEES VelOC/GeomOC 7.0764/50.0955 | 若 RMSE 与一致性同时更好，才能写成更优 | 否则只能写成几何解释候选 |

## 结论

- RF-only 相对 CKF：全程位置 0.244%，全程速度 0.071%。
- RF-only 的预测点云协方差误差为 1.376e-05，标准 CKF 点云协方差误差为 1.988e-15；因此 RF/CKF 差异不是由预测协方差不匹配直接造成。
- RF reference 证据判定：部分支持。RF-only 到 reference 的 K 误差 2.105e-02，标准 CKF 点到 reference 的 K 误差 2.151e-03；K better fraction 0.017，K gain -9568.679。
- RF 更新方向证据判定：支持。CKF/RF 的位置 error reduction 为 0.1841/0.1862，位置 correction cosine 为 0.7825/0.7838。
- RF-only 相对标准 CKF 点云的原始量测统计差异仍需保留：Pzz 7.903e-04、Pxz 4.827e-04、K 1.602e-03；切换帧为 Pzz 7.941e-06、Pxz 4.819e-05、K 3.577e-04。
- VelOC 相对 RF-only：全程位置 0.242%，全程速度 27.270%；其 DeltaE_vel 为 7.571e+00，A+速度收缩比从 0.753167 调整到 0.889264。
- OC 一致性证据判定：支持。RF-only/VelOC 的速度 NEES 为 271.7845/7.0764，速度 95% coverage 为 0.117/0.717；VelOC active/Pkk 的速度 NEES 为 7.0764/7.9756。
- GeomOC 相对 VelOC：全程位置 -0.033%，全程速度 -25.397%；只有当 RMSE 与 NEES/coverage 同时占优时，才可写成“更优”，否则只能写成“几何自适应解释候选”。
- Fisher 代理显示单帧 rho/theta/phi 对位置直接敏感、对速度无直接量测雅可比；因此速度收益只能来自多帧位置约束与 INS 状态传播的间接耦合，不能写成单帧速度可观。

## 图

- [sar_rtp_rf_oc_measurement_ablation_full_rmse.png](sar_rtp_rf_oc_measurement_ablation_full_rmse.png)：全程位置/速度时间 RMSE。
- [sar_rtp_rf_oc_measurement_ablation_rf_stats.png](sar_rtp_rf_oc_measurement_ablation_rf_stats.png)：同协方差下 RF 与标准 CKF 点云的量测统计差异。
- [sar_rtp_rf_oc_measurement_ablation_oc_chain.png](sar_rtp_rf_oc_measurement_ablation_oc_chain.png)：OC 后验补偿链条。
- [sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png](sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png)：Fisher 信息与 pseudo-CRLB 局部几何代理。
- [sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png](sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png)：当前点云/标准 CKF 点云到高采样 reference 的误差。
- [sar_rtp_rf_oc_measurement_ablation_update_truth.png](sar_rtp_rf_oc_measurement_ablation_update_truth.png)：修正量与真实先验误差的方向关系。
- [sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png](sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png)：NIS、NEES 和 95% coverage 一致性诊断。
