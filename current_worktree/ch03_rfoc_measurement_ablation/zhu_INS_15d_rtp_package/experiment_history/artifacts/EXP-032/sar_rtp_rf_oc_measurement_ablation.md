# SAR RTP RF-OC 量测消融实验

- 生成时间：2026-07-02 10:51:29
- 蒙特卡洛次数：50
- 高采样参考：每个 SAR 更新帧 256 个反对称 Gaussian 样本，仅作为数值近似 reference。
- 场景：clean SAR/INS，原始轨迹与固定匹配区序列不变，仅将量测由 range + Doppler 改为 rho/theta/phi，无 VB。
- 匹配区切换比例：0.800；平均切换数：48.0 / 60.0 SAR 更新。
- RF 机制验证口径：先看是否同协方差，再比较当前点云/标准 CKF 点云到高采样 reference 的 `Pzz/Pxz/K` 误差，最后看真实先验误差修正方向。
- OC 机制验证口径：先看 `Delta E_k` 是否按子空间补偿，再用 NEES/coverage 检查最终后验协方差是否更一致。
- Fisher/CRLB 口径：`H^T R_used^{-1} H` 只作为单帧局部几何敏感性代理，不作为严格多帧可观性证明。
- 归档编号：[EXP-032](../../experiment_history/artifacts/EXP-032)

## 全程 RMSE

| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) |
|---|---:|---:|---:|
| CKF-15D | ok | 351.835071 | 8.803438 |
| RF-SUF-only-15D | ok | 350.107252 | 8.814939 |
| RF-SUF+VelOC-15D | ok | 349.433595 | 6.395637 |
| CKF+VelOC-like-15D | ok | 351.168722 | 6.399020 |
| RF-SUF+GeomOC-15D | ok | 349.527798 | 8.380585 |

## RF 机制诊断：全部 SAR 更新帧

| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | theta非线性残差RF/CKF |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.069e-15 | 2.069e-15 | 0.000e+00 | 0.000e+00 | 4.405e-11 | 5.721e+00 / 5.721e+00 | 7.289e-04 / 7.289e-04 |
| RF-SUF-only-15D | 2.040e-15 | 1.272e-05 | 4.687e-04 | 3.183e-04 | 2.952e-03 | 5.712e+00 / 5.699e+00 | 8.706e-04 / 7.748e-04 |
| RF-SUF+VelOC-15D | 2.033e-15 | 1.212e-05 | 4.549e-04 | 3.258e-04 | 2.987e-03 | 5.723e+00 / 5.707e+00 | 8.848e-04 / 7.994e-04 |
| CKF+VelOC-like-15D | 2.107e-15 | 2.107e-15 | 0.000e+00 | 0.000e+00 | 7.911e-11 | 5.729e+00 / 5.729e+00 | 7.537e-04 / 7.537e-04 |
| RF-SUF+GeomOC-15D | 2.032e-15 | 1.245e-05 | 4.633e-04 | 3.208e-04 | 2.982e-03 | 5.726e+00 / 5.709e+00 | 8.685e-04 / 8.010e-04 |

## RF 机制诊断：匹配区切换帧

| 算法 | std点云协方差误差 | 当前点云协方差误差 | Pzz差异 | Pxz差异 | K差异 | range非线性残差RF/CKF | theta非线性残差RF/CKF |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 2.055e-15 | 2.055e-15 | 0.000e+00 | 0.000e+00 | 5.132e-11 | 7.968e-01 / 7.968e-01 | 5.972e-05 / 5.972e-05 |
| RF-SUF-only-15D | 2.041e-15 | 3.123e-06 | 1.275e-04 | 5.268e-05 | 4.379e-04 | 6.707e-01 / 7.693e-01 | 1.178e-04 / 1.171e-04 |
| RF-SUF+VelOC-15D | 2.022e-15 | 2.359e-06 | 1.091e-04 | 6.069e-05 | 4.729e-04 | 6.825e-01 / 7.769e-01 | 1.266e-04 / 1.364e-04 |
| CKF+VelOC-like-15D | 2.089e-15 | 2.089e-15 | 0.000e+00 | 0.000e+00 | 8.802e-11 | 8.047e-01 / 8.047e-01 | 7.922e-05 / 7.922e-05 |
| RF-SUF+GeomOC-15D | 2.032e-15 | 2.741e-06 | 1.188e-04 | 5.428e-05 | 4.633e-04 | 6.875e-01 / 7.795e-01 | 1.093e-04 / 1.391e-04 |

## RF 补证：高采样 reference 对照（全部 SAR 更新帧）

指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。

| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 3.864e-04 / 3.864e-04 | 3.958e-04 / 3.958e-04 | 2.188e-02 / 2.552e-03 | 0.003 | -9898.445 |
| RF-SUF-only-15D | 4.168e-04 / 3.309e-04 | 3.401e-04 / 3.960e-04 | 2.116e-02 / 2.680e-03 | 0.018 | -9956.559 |
| RF-SUF+VelOC-15D | 4.348e-04 / 3.361e-04 | 3.356e-04 / 4.002e-04 | 2.047e-02 / 2.702e-03 | 0.045 | -6184.072 |
| CKF+VelOC-like-15D | 3.919e-04 / 3.919e-04 | 3.999e-04 / 3.999e-04 | 2.120e-02 / 2.574e-03 | 0.003 | -6068.026 |
| RF-SUF+GeomOC-15D | 4.305e-04 / 3.379e-04 | 3.417e-04 / 4.004e-04 | 2.098e-02 / 2.706e-03 | 0.049 | -3903.717 |

## RF 补证：高采样 reference 对照（匹配区切换帧）

指标含义：`used` 为滤波实际使用的预测点云统计，`std` 为同一 `P_{k|k-1}` 下重新生成标准 CKF 点后的统计；gain = `1 - used_err / std_err`，大于 0 表示 used 更接近 reference。

| 算法 | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 2.985e-04 / 2.985e-04 | 8.355e-05 / 8.355e-05 | 1.997e-02 / 2.608e-04 | 0.001 | -10823.391 |
| RF-SUF-only-15D | 1.153e-04 / 2.292e-04 | 6.216e-05 / 8.376e-05 | 2.006e-02 / 4.210e-04 | 0.005 | -10897.873 |
| RF-SUF+VelOC-15D | 1.369e-04 / 2.345e-04 | 5.574e-05 / 8.750e-05 | 1.943e-02 / 4.370e-04 | 0.018 | -6866.881 |
| CKF+VelOC-like-15D | 3.042e-04 / 3.042e-04 | 8.711e-05 / 8.711e-05 | 1.934e-02 / 2.772e-04 | 0.001 | -6759.744 |
| RF-SUF+GeomOC-15D | 1.321e-04 / 2.360e-04 | 6.382e-05 / 8.774e-05 | 1.996e-02 / 4.411e-04 | 0.024 | -4299.878 |

## 更新方向补证：全部 SAR 更新帧

指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.7997 | 0.2606 | 0.1788 | 0.6711 | 0.1066 | 0.0600 |
| RF-SUF-only-15D | 0.8012 | 0.2595 | 0.1812 | 0.6731 | 0.1060 | 0.0580 |
| RF-SUF+VelOC-15D | 0.5848 | 0.3838 | 0.1760 | 0.4519 | 0.2107 | 0.0683 |
| CKF+VelOC-like-15D | 0.5857 | 0.3860 | 0.1749 | 0.4491 | 0.2151 | 0.0741 |
| RF-SUF+GeomOC-15D | 0.6763 | 0.4050 | 0.2249 | 0.5236 | 0.1149 | 0.0491 |

## 更新方向补证：匹配区切换帧

指标含义：cosine 衡量修正量是否指向真实先验误差，projection ratio 衡量沿正确方向修正了多少，error reduction 衡量该次更新是否实际缩小误差。

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.7914 | 0.2641 | 0.1703 | 0.6759 | 0.1168 | 0.0609 |
| RF-SUF-only-15D | 0.7932 | 0.2625 | 0.1728 | 0.6766 | 0.1161 | 0.0584 |
| RF-SUF+VelOC-15D | 0.5785 | 0.3815 | 0.1609 | 0.4554 | 0.2172 | 0.0603 |
| CKF+VelOC-like-15D | 0.5793 | 0.3845 | 0.1597 | 0.4530 | 0.2224 | 0.0676 |
| RF-SUF+GeomOC-15D | 0.6730 | 0.4064 | 0.2121 | 0.5339 | 0.1250 | 0.0469 |

## OC 机制诊断

| 算法 | DeltaE_pos | DeltaE_vel | DeltaE_att | DeltaE_bg | DeltaE_ba | Pkk速度收缩比 | A+速度收缩比 | Pkk位置收缩比 | A+位置收缩比 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.809632 | 0.809632 | 0.713781 | 0.713781 |
| RF-SUF-only-15D | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.000e+00 | 0.809113 | 0.809113 | 0.714308 | 0.714308 |
| RF-SUF+VelOC-15D | 3.000e-10 | 7.785e+00 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.752165 | 0.888075 | 0.594986 | 0.594986 |
| CKF+VelOC-like-15D | 3.000e-10 | 7.650e+00 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.753213 | 0.889063 | 0.594953 | 0.594953 |
| RF-SUF+GeomOC-15D | 4.466e+01 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 3.000e-10 | 0.858143 | 0.858143 | 0.562879 | 0.759182 |

## OC 补证：NIS / NEES / coverage（全部 SAR 更新帧）

指标含义：NIS 自由度为 3，位置/速度 NEES 自由度为 3；95% coverage 越接近 0.95 越说明协方差覆盖与误差更一致。`active` 是实际传入下一帧的后验协方差，`Pkk` 是未加 OC 目标的标准 Kalman 后验协方差。

| 算法 | NIS | NIS 95% | active NEES pos/vel | active 95% pos/vel | Pkk NEES pos/vel | Pkk 95% pos/vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 10.4723 | 0.448 | 57.9029 / 297.2669 | 0.328 / 0.193 | 57.9029 / 297.2669 | 0.328 / 0.193 |
| RF-SUF-only-15D | 10.5269 | 0.447 | 58.5922 / 302.8268 | 0.327 / 0.191 | 58.5873 / 302.6583 | 0.327 / 0.192 |
| RF-SUF+VelOC-15D | 3.0947 | 0.874 | 3.6522 / 4.9329 | 0.902 / 0.798 | 3.6518 / 5.6178 | 0.902 / 0.748 |
| CKF+VelOC-like-15D | 3.0924 | 0.875 | 3.6215 / 4.8514 | 0.905 / 0.803 | 3.6215 / 5.5309 | 0.905 / 0.755 |
| RF-SUF+GeomOC-15D | 3.8423 | 0.798 | 4.5707 / 48.7117 | 0.814 / 0.281 | 5.9011 / 48.6980 | 0.729 / 0.281 |

## Fisher / pseudo-CRLB 局部几何代理

| 算法 | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 3.000 | 0.000 | 4.134e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |
| RF-SUF-only-15D | 3.000 | 0.000 | 4.134e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |
| RF-SUF+VelOC-15D | 3.000 | 0.000 | 4.134e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |
| CKF+VelOC-like-15D | 3.000 | 0.000 | 4.134e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 4.134e-02 | 0.000e+00 | 2.214e+02 | 0.000e+00 |

## 证据审查表

| 逻辑链 | 判定 | 关键数据 | 能证明什么 | 不能证明什么 |
|---|---|---|---|---|
| RF 点云是否更接近 reference | 部分支持 | K better 0.018, K gain -9956.559, Pzz gain -2.132, Pxz gain 0.560 | 可支撑 RF 是否改善 SAR 非线性统计积分近似 | reference 是数值近似，不是解析真值 |
| RF 位置收益是否来自更好的更新方向 | 支持 | pos reduction CKF/RF 0.1788/0.1812, pos cosine CKF/RF 0.7997/0.8012 | 可支撑 RF 的位置修正更贴近真实先验误差 | 不能单独证明所有位置误差来源都被 RF 修正 |
| RF 速度子空间未稳定受益 | 支持 | vel reduction CKF/RF 0.0600/0.0580, vel cosine CKF/RF 0.6711/0.6731, K gain -9956.559 | 可解释 RF-only 速度 RMSE 不稳定 | 不能证明速度不可观，只说明该点云策略未稳定改善速度更新 |
| VelOC 是否改善速度后验一致性 | 支持 | vel NEES RF/VelOC 302.8268/4.9329, coverage RF/VelOC 0.191/0.798 | 可支撑 OC 后验覆盖率或 NEES 更合理 | 不能说明固定 VelOC 是全局最优权重 |
| OC 是否不是简单放大 | 支持 | VelOC active/Pkk vel NEES 4.9329/5.6178, coverage 0.798/0.748 | 若 active 比 Pkk 更接近 df=3/0.95，可支撑补偿有一致性收益 | 若只变大但 coverage/NEES 不改善，只能说 RMSE 有效 |
| GeomOC 是否可写成更优 | 不支持 | vel RMSE VelOC/GeomOC 6.395637/8.380585, vel NEES VelOC/GeomOC 4.9329/48.7117 | 若 RMSE 与一致性同时更好，才能写成更优 | 否则只能写成几何解释候选 |

## 结论

- RF-only 相对 CKF：全程位置 0.491%，全程速度 -0.131%。
- RF-only 的预测点云协方差误差为 1.272e-05，标准 CKF 点云协方差误差为 2.040e-15；因此 RF/CKF 差异不是由预测协方差不匹配直接造成。
- RF reference 证据判定：部分支持。RF-only 到 reference 的 K 误差 2.116e-02，标准 CKF 点到 reference 的 K 误差 2.680e-03；K better fraction 0.018，K gain -9956.559。
- RF 更新方向证据判定：支持。CKF/RF 的位置 error reduction 为 0.1788/0.1812，位置 correction cosine 为 0.7997/0.8012。
- RF-only 相对标准 CKF 点云的原始量测统计差异仍需保留：Pzz 4.687e-04、Pxz 3.183e-04、K 2.952e-03；切换帧为 Pzz 1.275e-04、Pxz 5.268e-05、K 4.379e-04。
- VelOC 相对 RF-only：全程位置 0.192%，全程速度 27.445%；其 DeltaE_vel 为 7.785e+00，A+速度收缩比从 0.752165 调整到 0.888075。
- OC 一致性证据判定：支持。RF-only/VelOC 的速度 NEES 为 302.8268/4.9329，速度 95% coverage 为 0.191/0.798；VelOC active/Pkk 的速度 NEES 为 4.9329/5.6178。
- GeomOC 相对 VelOC：全程位置 -0.027%，全程速度 -31.036%；只有当 RMSE 与 NEES/coverage 同时占优时，才可写成“更优”，否则只能写成“几何自适应解释候选”。
- Fisher 代理显示单帧 rho/theta/phi 对位置直接敏感、对速度无直接量测雅可比；因此速度收益只能来自多帧位置约束与 INS 状态传播的间接耦合，不能写成单帧速度可观。

## 图

- [sar_rtp_rf_oc_measurement_ablation_full_rmse.png](sar_rtp_rf_oc_measurement_ablation_full_rmse.png)：全程位置/速度时间 RMSE。
- [sar_rtp_rf_oc_measurement_ablation_rf_stats.png](sar_rtp_rf_oc_measurement_ablation_rf_stats.png)：同协方差下 RF 与标准 CKF 点云的量测统计差异。
- [sar_rtp_rf_oc_measurement_ablation_oc_chain.png](sar_rtp_rf_oc_measurement_ablation_oc_chain.png)：OC 后验补偿链条。
- [sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png](sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png)：Fisher 信息与 pseudo-CRLB 局部几何代理。
- [sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png](sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png)：当前点云/标准 CKF 点云到高采样 reference 的误差。
- [sar_rtp_rf_oc_measurement_ablation_update_truth.png](sar_rtp_rf_oc_measurement_ablation_update_truth.png)：修正量与真实先验误差的方向关系。
- [sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png](sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png)：NIS、NEES 和 95% coverage 一致性诊断。

## 人工审查结论

- `RF-SUF-only` 不通过正式机制验收：`K_better_fraction = 0.018`，`K_gain = -9956.559`，位置 RMSE 只改善 `0.491%`，速度 RMSE 恶化 `0.131%`。
- `RF-SUF+VelOC` 的速度收益明显：速度 RMSE 相对 CKF 改善约 `27.347%`，速度 NEES 为 `4.9329`，coverage 为 `0.798`。
- 新增的 `CKF+VelOC-like` 几乎复现了这一收益：速度 RMSE 为 `6.399020`，与 `RF-SUF+VelOC` 的 `6.395637` 只差约 `0.053%`；速度 NEES/coverage 为 `4.8514 / 0.803`，还略优于 `RF-SUF+VelOC`。
- 因此，在当前 `rho/theta/phi` 量测场景下，速度改善主要来自 VelOC-like 后验协方差补偿，而不是 RF 点云继承本身。`CKF+VelOC-like` 是机制隔离对照，不是原版 RF-OC 的独立 OC 算法。
- 单帧 `rho/theta/phi` 对速度块直接 Fisher 信息为 0，速度改善只能通过多帧位置约束、INS 传播和后验协方差传播间接体现。
