# SAR RF-OC 机制验证实验

- 生成时间：2026-06-25 00:30:56
- 蒙特卡洛次数：2
- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列，无 VB。
- 匹配区切换比例：0.800；平均切换数：48.0 / 60.0 SAR 更新。
- RF 机制验证口径：同一 `P_{k|k-1}` 下比较 RF 点云与标准 CKF 点云经 SAR 非线性量测后的 `Pzz/Pxz/K` 差异。
- OC 机制验证口径：比较 `P_{k|k}` 到 `A_k^+ = P_{k|k}+Delta E_k` 的分块补偿与速度误差变化。
- Fisher/CRLB 口径：`H^T R_used^{-1} H` 只作为单帧局部几何敏感性代理，不作为严格多帧可观性证明。
- 归档编号：[EXP-021](../../experiment_history/artifacts/EXP-021)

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

## OC 机制诊断

| 算法 | DeltaE_pos | DeltaE_vel | DeltaE_att | DeltaE_bg | DeltaE_ba | Pkk速度收缩比 | A+速度收缩比 | Pkk位置收缩比 | A+位置收缩比 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.851764 | 0.851764 | 0.821734 | 0.821734 |
| RF-SUF-only-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.849154 | 0.849154 | 0.830738 | 0.830738 |
| RF-SUF+VelOC-15D | 3.000e-10 | 2.711e+00 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.813887 | 0.879257 | 0.801382 | 0.801382 |
| RF-SUF+GeomOC-15D | 1.600e+02 | 5.237e-01 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.837918 | 0.856805 | 0.785601 | 0.838921 |

## Fisher / pseudo-CRLB 局部几何代理

| 算法 | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.000 | 1.000 | 2.725e-02 | 1.476e+00 | 1.477e+02 | 2.376e+00 |
| RF-SUF-only-15D | 2.000 | 1.000 | 2.726e-02 | 1.467e+00 | 1.476e+02 | 2.412e+00 |
| RF-SUF+VelOC-15D | 2.000 | 1.000 | 2.724e-02 | 1.480e+00 | 1.477e+02 | 2.322e+00 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 2.724e-02 | 1.479e+00 | 1.477e+02 | 2.331e+00 |

## 结论

- RF-only 相对 CKF：全程位置 5.987%，全程速度 -51.193%。
- RF-only 的预测点云协方差误差为 2.209e-05，标准 CKF 点云协方差误差为 1.720e-15；因此 RF/CKF 差异不是由预测协方差不匹配直接造成。
- RF-only 相对标准 CKF 点云的量测统计差异：Pzz 1.457e-02、Pxz 5.085e-03、K 2.473e-02；切换帧为 Pzz 1.697e-02、Pxz 5.403e-03、K 3.017e-02。
- VelOC 相对 RF-only：全程位置 3.398%，全程速度 37.898%；其 DeltaE_vel 为 2.711e+00，A+速度收缩比从 0.813887 调整到 0.879257。
- GeomOC 相对 VelOC：全程位置 -0.140%，全程速度 -8.252%；说明几何自适应权重在本场景的位置方向有参考价值，但速度收益不一定优于固定 VelOC。
- Fisher 代理显示单帧 range+Doppler 对位置/速度均为局部低秩观测，不能据此声称三维速度完全可观；它只能支持“Doppler 对径向速度更直接敏感，OC 权重需要结合当前几何解释”。

## 图

- [sar_rf_oc_mechanism_validation_full_rmse.png](sar_rf_oc_mechanism_validation_full_rmse.png)：全程位置/速度时间 RMSE。
- [sar_rf_oc_mechanism_validation_rf_stats.png](sar_rf_oc_mechanism_validation_rf_stats.png)：同协方差下 RF 与标准 CKF 点云的量测统计差异。
- [sar_rf_oc_mechanism_validation_oc_chain.png](sar_rf_oc_mechanism_validation_oc_chain.png)：OC 后验补偿链条。
- [sar_rf_oc_mechanism_validation_fisher_crlb.png](sar_rf_oc_mechanism_validation_fisher_crlb.png)：Fisher 信息与 pseudo-CRLB 局部几何代理。
