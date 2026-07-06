# SAR RF-SUF OC 权重验证

- 生成时间：2026-06-04 10:51:07
- 蒙特卡洛次数：20
- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列。
- 匹配区切换比例：0.800；平均切换数：48.0 / 60.0 SAR 更新。
- 固定 OC：`obs_weights = [0 0 0 1 1 1 0 ... 0]^T`，即位置不加 OC，速度三维加 OC。
- 几何自适应 OC：每帧用 `diag(H^T R_used^{-1} H)` 分别在位置块和速度块归一化到 0-1，姿态/零偏不加 OC。
- 归档编号：[EXP-018](../../experiment_history/artifacts/EXP-018)

## 全程 RMSE

| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) |
|---|---:|---:|---:|
| CKF-15D | ok | 413.263254 | 9.020507 |
| RF-SUF-only-15D | ok | 395.962864 | 9.729236 |
| RF-SUF+VelOC-15D | ok | 394.657318 | 8.031278 |
| RF-SUF+GeomOC-15D | ok | 393.645673 | 8.493771 |

## SAR 更新帧速度分解

| 算法 | 位置RMSE(m) | 全速度RMSE(m/s) | 径向速度RMSE(m/s) | 横向速度RMSE(m/s) |
|---|---:|---:|---:|---:|
| CKF-15D | 278.723401 | 8.694349 | 2.738051 | 8.251956 |
| RF-SUF-only-15D | 252.219847 | 9.381805 | 3.262782 | 8.796165 |
| RF-SUF+VelOC-15D | 250.293724 | 7.620105 | 2.411532 | 7.228451 |
| RF-SUF+GeomOC-15D | 248.715285 | 8.097893 | 2.621931 | 7.661681 |

## 匹配区切换帧

| 算法 | 位置RMSE(m) | 全速度RMSE(m/s) | 径向速度RMSE(m/s) | 横向速度RMSE(m/s) |
|---|---:|---:|---:|---:|
| CKF-15D | 237.682950 | 8.651773 | 2.717329 | 8.213970 |
| RF-SUF-only-15D | 197.071137 | 9.350980 | 3.224311 | 8.777509 |
| RF-SUF+VelOC-15D | 194.690051 | 7.708845 | 2.462447 | 7.304974 |
| RF-SUF+GeomOC-15D | 192.118112 | 8.205946 | 2.667164 | 7.760398 |

## Kalman Gain 分块均值

| 算法 | K_pos_range | K_vel_range | K_pos_doppler | K_vel_doppler | K_vel_doppler std |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 1.21652 | 0.040121 | 0.102681 | 0.0176163 | 0.0192359 |
| RF-SUF-only-15D | 0.978736 | 0.0353918 | 0.06772 | 0.0177444 | 0.0200359 |
| RF-SUF+VelOC-15D | 1.06542 | 0.0431343 | 0.0750641 | 0.0213921 | 0.0186992 |
| RF-SUF+GeomOC-15D | 1.14058 | 0.044122 | 0.0813869 | 0.0177742 | 0.0183927 |

## RF/OC 诊断

| 算法 | 平均 fallback 帧 | fallback 比例 | 平均重采样帧 | 后验协方差相对误差 max |
|---|---:|---:|---:|---:|
| CKF-15D | 0 | 0 | 3.6e+03 | 2.92316e-15 |
| RF-SUF-only-15D | 0 | 0 | 0 | 0.00722688 |
| RF-SUF+VelOC-15D | 0 | 0 | 0 | 0.00471775 |
| RF-SUF+GeomOC-15D | 0 | 0 | 0 | 0.0124616 |

## 结论

- RF+VelOC 相对 RF-only：全程位置 0.330%，全程速度 17.452%。
- RF+GeomOC 相对 RF-only：全程位置 0.585%，全程速度 12.698%。
- RF+GeomOC 相对 RF+VelOC-fixed：全程位置 0.256%，全程速度 -5.759%。
- RF+VelOC 相对 CKF：全程位置 4.502%，全程速度 10.966%。
- RF+GeomOC 相对 CKF：全程位置 4.747%，全程速度 5.839%。
- 切换帧上 RF+VelOC 相对 RF-only：位置 1.208%，速度 17.561%。
- 切换帧上 RF+GeomOC 相对 RF+VelOC-fixed：位置 1.321%，速度 -6.448%。
- 几何自适应 OC 的全程速度未优于固定 VelOC。

## 图

- [sar_rf_oc_weight_validation.png](sar_rf_oc_weight_validation.png)
- [sar_rf_oc_weight_validation_full_rmse.png](sar_rf_oc_weight_validation_full_rmse.png)：按时间步统计的全程位置/速度 RMSE 曲线。
