# SAR RF-OC 机制验证实验

- 生成时间：2026-06-25 00:38:11
- 蒙特卡洛次数：20
- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列，无 VB。
- 匹配区切换比例：0.800；平均切换数：48.0 / 60.0 SAR 更新。
- RF 机制验证口径：同一 `P_{k|k-1}` 下比较 RF 点云与标准 CKF 点云经 SAR 非线性量测后的 `Pzz/Pxz/K` 差异。
- OC 机制验证口径：比较 `P_{k|k}` 到 `A_k^+ = P_{k|k}+Delta E_k` 的分块补偿与速度误差变化。
- Fisher/CRLB 口径：`H^T R_used^{-1} H` 只作为单帧局部几何敏感性代理，不作为严格多帧可观性证明。
- 归档编号：[EXP-023](../../experiment_history/artifacts/EXP-023)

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

## OC 机制诊断

| 算法 | DeltaE_pos | DeltaE_vel | DeltaE_att | DeltaE_bg | DeltaE_ba | Pkk速度收缩比 | A+速度收缩比 | Pkk位置收缩比 | A+位置收缩比 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.851419 | 0.851419 | 0.821704 | 0.821704 |
| RF-SUF-only-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.849205 | 0.849205 | 0.827950 | 0.827950 |
| RF-SUF+VelOC-15D | 3.000e-10 | 2.287e+00 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.816547 | 0.882846 | 0.803129 | 0.803129 |
| RF-SUF+GeomOC-15D | 1.275e+02 | 5.714e-01 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.842071 | 0.861553 | 0.787827 | 0.840925 |

## Fisher / pseudo-CRLB 局部几何代理

| 算法 | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.000 | 1.000 | 2.725e-02 | 1.475e+00 | 1.476e+02 | 2.370e+00 |
| RF-SUF-only-15D | 2.000 | 1.000 | 2.725e-02 | 1.473e+00 | 1.476e+02 | 2.384e+00 |
| RF-SUF+VelOC-15D | 2.000 | 1.000 | 2.724e-02 | 1.480e+00 | 1.477e+02 | 2.306e+00 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 2.724e-02 | 1.478e+00 | 1.477e+02 | 2.317e+00 |

## 结论

- RF-only 相对 CKF：全程位置 4.186%，全程速度 -7.857%。
- RF-only 的预测点云协方差误差为 3.255e-05，标准 CKF 点云协方差误差为 1.773e-15；因此 RF/CKF 差异不是由预测协方差不匹配直接造成。
- RF-only 相对标准 CKF 点云的量测统计差异：Pzz 1.321e-02、Pxz 4.672e-03、K 2.180e-02；切换帧为 Pzz 1.473e-02、Pxz 4.721e-03、K 2.642e-02。
- VelOC 相对 RF-only：全程位置 0.330%，全程速度 17.452%；其 DeltaE_vel 为 2.287e+00，A+速度收缩比从 0.816547 调整到 0.882846。
- GeomOC 相对 VelOC：全程位置 0.256%，全程速度 -5.759%；它可作为 SAR 几何解释和权重设计候选，但不能据此稳定宣称优于固定 VelOC。
- Fisher 代理显示单帧 range+Doppler 对位置/速度均为局部低秩观测，不能据此声称三维速度完全可观；它只能支持“Doppler 对径向速度更直接敏感，OC 权重需要结合当前几何解释”。

## 图

- [sar_rf_oc_mechanism_validation_full_rmse.png](sar_rf_oc_mechanism_validation_full_rmse.png)：全程位置/速度时间 RMSE。
- [sar_rf_oc_mechanism_validation_rf_stats.png](sar_rf_oc_mechanism_validation_rf_stats.png)：同协方差下 RF 与标准 CKF 点云的量测统计差异。
- [sar_rf_oc_mechanism_validation_oc_chain.png](sar_rf_oc_mechanism_validation_oc_chain.png)：OC 后验补偿链条。
- [sar_rf_oc_mechanism_validation_fisher_crlb.png](sar_rf_oc_mechanism_validation_fisher_crlb.png)：Fisher 信息与 pseudo-CRLB 局部几何代理。
