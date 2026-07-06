# 实验记录

## EXP-002：15维 INS/SAR 滤波器筛选（正式20次）

- 实验目的：把根目录六维滤波器按机制重写到 `zhu_INS` 的15维 INS/SAR 场景，并和已有15维滤波器一起筛选。
- 改动内容：新增独立代码包、候选注册表、固定匹配区公平比较、20次蒙特卡洛统计、发散检查和筛选报告。
- 结果归档：[EXP-002](artifacts/EXP-002)，主报告为 [filter_screening_report.md](artifacts/EXP-002/filter_screening_report.md)。
  - 图：[selected_rmse_clean.png](artifacts/EXP-002/selected_rmse_clean.png)
  - 图：[selected_rmse_outlier_only.png](artifacts/EXP-002/selected_rmse_outlier_only.png)
- 结论：最终保留的机制为 CKF-15D，ROCRCKF-scalarR-15D，RCKF-RFOC-15D，FixedLag-robust-15D，root alg_fkf -> temporalDCS-15D，root alg_vbpr_srckf_lite -> DCS+Geom-15D。筛选依据同时包含全程位置/速度 RMSE 与粗差窗口位置/速度 RMSE。
- 发散检查：未发现候选机制触发非有限状态、阈值发散或运行异常。
- 对推理链的影响：后续应以筛选出的15维机制作为可替换滤波层，避免再用六维 GPS bias 结果代表 INS/SAR 场景。
- 建议下一步：如果要继续优化，只在保留机制内做小范围参数诊断。

## EXP-003：15维滤波器武器库全程RMSE重绘

- 实验目的：检查是否有未进入严格最终六个、但在未来未知场景中仍值得保留的滤波机制。
- 改动内容：不重跑蒙特卡洛，读取已有20次结果，按可读 y 轴重绘全程位置/速度 RMSE，并写出武器库说明。
- 结果归档：[filter_arsenal_full_rmse.md](artifacts/EXP-003/filter_arsenal_full_rmse.md)。
  - 图：[arsenal_rmse_clean.png](artifacts/EXP-003/arsenal_rmse_clean.png)
  - 图：[arsenal_rmse_outlier_only.png](artifacts/EXP-003/arsenal_rmse_outlier_only.png)
- 结论：除严格最终六个外，`ROCRCKF-credGate-15D`、`ROCRCKF-gated-15D`、`DualR-IMM-CKF-15D`、`Huber-CKF-15D`、`gainGate-15D` 和 `IESKF-15D` 都有保留价值，但适用重点不同。
- 对推理链的影响：当前代码包应区分“严格筛选最优集”和“未来场景武器库”，不要把一次综合排名当成最终唯一算法集合。
- 建议下一步：等最终粗差强度、持续时间和是否更重视位置/速度确定后，再从武器库里收窄。
## EXP-004：15维滤波器武器库全程RMSE重绘

- 实验目的：检查是否有未进入严格最终六个、但在未来未知场景中仍值得保留的滤波机制。
- 改动内容：不重跑蒙特卡洛，读取已有20次结果，按可读 y 轴重绘全程位置/速度 RMSE，并写出武器库说明。
- 结果归档：[filter_arsenal_full_rmse.md](artifacts/EXP-004/filter_arsenal_full_rmse.md)。
  - 图：[arsenal_rmse_clean_all.png](artifacts/EXP-004/arsenal_rmse_clean_all.png)
  - 图：[arsenal_rmse_clean_grouped.png](artifacts/EXP-004/arsenal_rmse_clean_grouped.png)
  - 图：[arsenal_rmse_outlier_only_all.png](artifacts/EXP-004/arsenal_rmse_outlier_only_all.png)
  - 图：[arsenal_rmse_outlier_only_grouped.png](artifacts/EXP-004/arsenal_rmse_outlier_only_grouped.png)
- 结论：除严格最终六个外，`ROCRCKF-credGate-15D`、`ROCRCKF-gated-15D`、`DualR-IMM-CKF-15D`、`Huber-CKF-15D`、`gainGate-15D` 和 `IESKF-15D` 都有保留价值，但适用重点不同。
- 对推理链的影响：当前代码包应区分“严格筛选最优集”和“未来场景武器库”，不要把一次综合排名当成最终唯一算法集合。
- 建议下一步：等最终粗差强度、持续时间和是否更重视位置/速度确定后，再从武器库里收窄。

## EXP-005：15维 INS/SAR 滤波器筛选

- 实验目的：把根目录六维滤波器按机制重写到 `zhu_INS` 的15维 INS/SAR 场景，并和已有15维滤波器一起筛选。
- 改动内容：新增独立代码包、候选注册表、固定匹配区公平比较、1次蒙特卡洛统计、发散检查和筛选报告。
- 结果归档：[EXP-005](artifacts/EXP-005)，主报告为 [filter_screening_report.md](artifacts/EXP-005/filter_screening_report.md)。
  - 图：[selected_rmse_clean.png](artifacts/EXP-005/selected_rmse_clean.png)
- 结论：最终保留的机制为 CKF-15D，RF-SUF-only-15D。筛选依据同时包含全程位置/速度 RMSE 与粗差窗口位置/速度 RMSE。
- 发散检查：未发现候选机制触发非有限状态、阈值发散或运行异常。
- 对推理链的影响：后续应以筛选出的15维机制作为可替换滤波层，避免再用六维 GPS bias 结果代表 INS/SAR 场景。
- 建议下一步：如果要继续优化，只在保留机制内做小范围参数诊断。

## EXP-006：15维 INS/SAR 滤波器筛选

- 实验目的：把根目录六维滤波器按机制重写到 `zhu_INS` 的15维 INS/SAR 场景，并和已有15维滤波器一起筛选。
- 改动内容：新增独立代码包、候选注册表、固定匹配区公平比较、1次蒙特卡洛统计、发散检查和筛选报告。
- 结果归档：[EXP-006](artifacts/EXP-006)，主报告为 [filter_screening_report.md](artifacts/EXP-006/filter_screening_report.md)。
  - 图：[selected_rmse_clean.png](artifacts/EXP-006/selected_rmse_clean.png)
- 结论：最终保留的机制为 CKF-15D，RF-SUF-only-15D。筛选依据同时包含全程位置/速度 RMSE 与粗差窗口位置/速度 RMSE。
- 发散检查：未发现候选机制触发非有限状态、阈值发散或运行异常。
- 对推理链的影响：后续应以筛选出的15维机制作为可替换滤波层，避免再用六维 GPS bias 结果代表 INS/SAR 场景。
- 建议下一步：如果要继续优化，只在保留机制内做小范围参数诊断。

## EXP-007：15维 INS/SAR 滤波器筛选

- 实验目的：在无粗差 clean SAR/INS 场景下，隔离验证 RF-SUF 去重采样点云继承相对普通 CKF 是否有增益。
- 改动内容：修正 RF-SUF 后验重构链条，使量测预测使用加 Q 着色后的 `SigmaPred`，后验重构使用未加 Q 着色的动态传播残差 `SigmaDynResidual`；同时新增 RF fallback 诊断。对比时强制 `force_vb_outlier=false`、`force_observability_constraint=false`，避免 VB 和 OC 权重影响结论。
- 结果归档：[EXP-007](artifacts/EXP-007)，主报告为 [filter_screening_report.md](artifacts/EXP-007/filter_screening_report.md)。
  - 图：[selected_rmse_clean.png](artifacts/EXP-007/selected_rmse_clean.png)
- 结果摘要：[rf_suf_clean_ckf_comparison.md](artifacts/EXP-007/rf_suf_clean_ckf_comparison.md)。
- 结论：20次蒙特卡洛下，RF-SUF-only 的位置 RMSE 为 395.963 m，低于 CKF 的 413.263 m，位置误差降低约 4.19%；但速度 RMSE 为 9.729 m/s，高于 CKF 的 9.021 m/s，速度误差增加约 7.86%。RF-SUF-only 平均 fallback 帧数为 0，说明结果来自真正的无重采样链条，而不是退回普通 CKF。
- 发散检查：未发现候选机制触发非有限状态、阈值发散或运行异常。
- 对推理链的影响：RF-SUF 在当前 clean 场景中显示位置收益，但不是全状态无条件增益；速度变差提示不能只用全程位置 RMSE 证明 RFOC 整体更优。OC 权重需要另做 SAR 几何相关设计，不能继续按 GNSS 式 position/velocity 全权重直接下结论。
- 建议下一步：单独设计 SAR range/Doppler 的动态 OC 权重，再比较 RF-only、RF+OC 与 CKF。
## EXP-008：GNSS/INS clean 场景 RF-SUF-only 对比 CKF

- 实验目的：仿照论文式 GNSS/INS 位置速度修正场景，隔离验证无重采样 RF-SUF 相对普通 CKF 是否有收益。
- 改动内容：构造 GNSS 量测为真值位置/速度加零均值白噪声，位置标准差 5 m，速度标准差 0.1 m/s；无 GNSS 偏差、无粗差、无 outage；RF-SUF-only 强制关闭 VB 与 OC。
- 结果归档：[EXP-008](artifacts/EXP-008)，摘要为 [gnss_rf_suf_ckf_comparison.md](artifacts/EXP-008/gnss_rf_suf_ckf_comparison.md)。
  - 图：[gnss_rf_suf_ckf_comparison.png](artifacts/EXP-008/gnss_rf_suf_ckf_comparison.png)
- 结论：CKF-15D 位置 RMSE 194.512 m、速度 RMSE 0.642 m/s；RF-SUF-only-15D 位置 RMSE 194.719 m、速度 RMSE 0.868 m/s；RF-SUF-only 相对 CKF 的位置 RMSE 变化 -0.107%，速度 RMSE 变化 -35.152%。
- 发散检查：两种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：该实验把匹配区切换和 SAR 几何因素拿掉，用直接位置/速度量测检验 RF-SUF；它更接近论文 GNSS/INS 场景，因此可作为 RF-SUF 是否适合本轨迹动力学的基准。
- 建议下一步：在同一 GNSS 场景加入 outage，但仍保持无粗差，观察 RF-SUF 对失锁后恢复段是否更稳定。

## EXP-009：GNSS/INS clean 场景 RF-SUF-only 对比 CKF

- 实验目的：仿照论文式 GNSS/INS 位置速度修正场景，隔离验证无重采样 RF-SUF 相对普通 CKF 是否有收益。
- 改动内容：构造 GNSS 量测为真值位置/速度加零均值白噪声，位置标准差 5 m，速度标准差 0.1 m/s；无 GNSS 偏差、无粗差、无 outage；RF-SUF-only 强制关闭 VB 与 OC。
- 结果归档：[EXP-009](artifacts/EXP-009)，摘要为 [gnss_rf_suf_ckf_comparison.md](artifacts/EXP-009/gnss_rf_suf_ckf_comparison.md)。
  - 图：[gnss_rf_suf_ckf_comparison.png](artifacts/EXP-009/gnss_rf_suf_ckf_comparison.png)
- 结论：CKF-15D 位置 RMSE 201.236 m、速度 RMSE 0.611 m/s；RF-SUF-only-15D 位置 RMSE 201.397 m、速度 RMSE 0.663 m/s；RF-SUF-only 相对 CKF 的位置 RMSE 变化 -0.080%，速度 RMSE 变化 -8.628%。
- 发散检查：两种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：该实验把匹配区切换和 SAR 几何因素拿掉，用直接位置/速度量测检验 RF-SUF；它更接近论文 GNSS/INS 场景，因此可作为 RF-SUF 是否适合本轨迹动力学的基准。
- 建议下一步：在同一 GNSS 场景加入 outage，但仍保持无粗差，观察 RF-SUF 对失锁后恢复段是否更稳定。

## EXP-010：GNSS outage 场景 RF-SUF-only 姿态/零偏对比 CKF

- 实验目的：在直接 GNSS 位置/速度修正中加入失锁窗口，检查 RF-SUF-only 是否主要在姿态、heading 和 IMU 零偏这类弱可观状态上体现优势。
- 改动内容：GNSS 量测仍为真值位置/速度加零均值白噪声；加入两个 outage 窗口 [45,75], [110,140]，恢复段长度 15 个 GNSS 更新；统计全程、outage 段和恢复段的 p/v、姿态角、heading、加计零偏、陀螺零偏 RMSE。
- 结果归档：[EXP-010](artifacts/EXP-010)，摘要为 [gnss_outage_attitude_bias_comparison.md](artifacts/EXP-010/gnss_outage_attitude_bias_comparison.md)。
  - 图：[gnss_outage_attitude_bias_comparison.png](artifacts/EXP-010/gnss_outage_attitude_bias_comparison.png)
- 结论：全程：位置 -1.357%、速度 -116.228%、姿态 -224.961%、heading -118.369%、加计零偏 -16.890%、陀螺零偏 -11.448%；outage 段：位置 -105.470%、速度 -116.765%、姿态 -105.375%、heading -123.756%、加计零偏 -15.482%、陀螺零偏 -27.795%；恢复段：位置 -208.509%、速度 -185.392%、姿态 -7.940%、heading -68.714%、加计零偏 -23.466%、陀螺零偏 -23.346%；
- 发散检查：两种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：这个实验将“RF 可能在失锁恢复和弱可观状态上获益”的假设转化为可量化指标；若恢复段姿态/零偏仍无优势，则需要考虑非线性伪距/伪距率而不是直接 p/v GNSS。
- 建议下一步：如果 RF-only 仍不占优，下一轮改用伪距/伪距率或启用 OC 做三组对比。

## EXP-011：GNSS outage 场景 RF-SUF-only 姿态/零偏对比 CKF

- 实验目的：在直接 GNSS 位置/速度修正中加入失锁窗口，检查 RF-SUF-only 是否主要在姿态、heading 和 IMU 零偏这类弱可观状态上体现优势。
- 改动内容：GNSS 量测仍为真值位置/速度加零均值白噪声；加入两个 outage 窗口 [45,75], [110,140]，恢复段长度 15 个 GNSS 更新；统计全程、outage 段和恢复段的 p/v、姿态角、heading、加计零偏、陀螺零偏 RMSE。
- 结果归档：[EXP-011](artifacts/EXP-011)，摘要为 [gnss_outage_attitude_bias_comparison.md](artifacts/EXP-011/gnss_outage_attitude_bias_comparison.md)。
  - 图：[gnss_outage_attitude_bias_comparison.png](artifacts/EXP-011/gnss_outage_attitude_bias_comparison.png)
- 结论：全程：位置 -0.241%、速度 -24.146%、姿态 -83.132%、heading -28.891%、加计零偏 -3.092%、陀螺零偏 -1.135%；outage 段：位置 -31.866%、速度 -24.308%、姿态 -19.929%、heading -29.744%、加计零偏 -2.637%、陀螺零偏 -4.910%；恢复段：位置 -201.866%、速度 -29.539%、姿态 -1.240%、heading -24.303%、加计零偏 -4.466%、陀螺零偏 -4.608%；
- 发散检查：两种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：这个实验将“RF 可能在失锁恢复和弱可观状态上获益”的假设转化为可量化指标；若恢复段姿态/零偏仍无优势，则需要考虑非线性伪距/伪距率而不是直接 p/v GNSS。
- 建议下一步：如果 RF-only 仍不占优，下一轮改用伪距/伪距率或启用 OC 做三组对比。

## EXP-012：SAR range+Doppler RF-SUF 位置/速度分歧诊断

- 实验目的：验证 RF-SUF-only 在 SAR clean 场景中“位置有收益、速度无收益”的机制解释。
- 改动内容：为 ROCRCKF 诊断历史新增 `K_history`，并在同一批 1 次蒙特卡洛中统计径向/横向速度误差、匹配区切换分组和 Kalman gain 分块。
- 结果归档：[EXP-012](artifacts/EXP-012)，摘要为 [sar_rf_suf_diagnostics.md](artifacts/EXP-012/sar_rf_suf_diagnostics.md)。
  - 图：[sar_rf_suf_diagnostics.png](artifacts/EXP-012/sar_rf_suf_diagnostics.png)
- 结论：位置改善 19.859%，但径向速度改善 1.834%、横向速度改善 -2.850%；切换帧位置改善 27.111%，切换帧速度改善 -6.468%，切换后3帧速度改善 -2.487%；RF 的 K_pos_range 为 CKF 的 0.791 倍，K_vel_doppler 为 CKF 的 1.117 倍。
- 发散检查：两种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：若诊断成立，后续不应期待 RF-only 自动改善速度，而应针对 Doppler/速度子空间设计 OC 或分块增益约束。
- 建议下一步：做 `RF-only / RF+OC / CKF` 三组对比，并让 OC 只保护 Doppler 弱可观速度方向。

## EXP-013：SAR range+Doppler RF-SUF 位置/速度分歧诊断

- 实验目的：验证 RF-SUF-only 在 SAR clean 场景中“位置有收益、速度无收益”的机制解释。
- 改动内容：为 ROCRCKF 诊断历史新增 `K_history`，并在同一批 20 次蒙特卡洛中统计径向/横向速度误差、匹配区切换分组和 Kalman gain 分块。
- 结果归档：[EXP-013](artifacts/EXP-013)，摘要为 [sar_rf_suf_diagnostics.md](artifacts/EXP-013/sar_rf_suf_diagnostics.md)。
  - 图：[sar_rf_suf_diagnostics.png](artifacts/EXP-013/sar_rf_suf_diagnostics.png)
- 结论：位置改善 9.509%，但径向速度改善 -19.164%、横向速度改善 -6.595%；切换帧位置改善 17.087%，切换帧速度改善 -8.082%，切换后3帧速度改善 -7.945%；RF 的 K_pos_range 为 CKF 的 0.805 倍，K_vel_doppler 为 CKF 的 1.007 倍。
- 发散检查：两种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：若诊断成立，后续不应期待 RF-only 自动改善速度，而应针对 Doppler/速度子空间设计 OC 或分块增益约束。
- 建议下一步：做 `RF-only / RF+OC / CKF` 三组对比，并让 OC 只保护 Doppler 弱可观速度方向。

## EXP-014：SAR RF-SUF 速度子空间 OC 权重验证

- 实验目的：根据前一轮诊断结果，为 RF-SUF 设置速度子空间 OC 权重，并验证是否改善速度 RMSE 且保留位置收益。
- 改动内容：支持 15 维自定义 `obs_weights`；本轮设置 `obs_weights=[0,0,0,1,1,1,0,...,0]^T`，比较 CKF、RF-only、RF+VelOC 三组。
- 结果归档：[EXP-014](artifacts/EXP-014)，摘要为 [sar_rf_oc_weight_validation.md](artifacts/EXP-014/sar_rf_oc_weight_validation.md)。
  - 图：[sar_rf_oc_weight_validation.png](artifacts/EXP-014/sar_rf_oc_weight_validation.png)
- 结论：RF+VelOC 相对 RF-only 全程位置 -2.739%、全程速度 12.979%；相对 CKF 全程位置 12.447%、全程速度 10.154%。
- 发散检查：三种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：若 VelOC 无法改善速度，说明当前 OC 公式的简单速度加权不是合适修法，需要改为分块/方向性约束而不是继续调标量权重。
- 建议下一步：根据本轮结果决定是否做更细的速度权重扫描或设计 Doppler 视线方向 OC。

## EXP-015：SAR RF-SUF 速度子空间 OC 权重验证

- 实验目的：根据前一轮诊断结果，为 RF-SUF 设置速度子空间 OC 权重，并验证是否改善速度 RMSE 且保留位置收益。
- 改动内容：支持 15 维自定义 `obs_weights`；本轮设置 `obs_weights=[0,0,0,1,1,1,0,...,0]^T`，比较 CKF、RF-only、RF+VelOC 三组。
- 结果归档：[EXP-015](artifacts/EXP-015)，摘要为 [sar_rf_oc_weight_validation.md](artifacts/EXP-015/sar_rf_oc_weight_validation.md)。
  - 图：[sar_rf_oc_weight_validation.png](artifacts/EXP-015/sar_rf_oc_weight_validation.png)
- 结论：RF+VelOC 相对 RF-only 全程位置 0.330%、全程速度 17.452%；相对 CKF 全程位置 4.502%、全程速度 10.966%。
- 发散检查：三种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：若 VelOC 无法改善速度，说明当前 OC 公式的简单速度加权不是合适修法，需要改为分块/方向性约束而不是继续调标量权重。
- 建议下一步：根据本轮结果决定是否做更细的速度权重扫描或设计 Doppler 视线方向 OC。

## EXP-016：SAR RF-SUF 几何自适应 OC 权重验证

- 实验目的：验证基于 SAR 雅可比几何信息的动态 OC 权重是否优于固定速度三维 VelOC。
- 改动内容：新增 `obs_weight_mode=sar_geometry_jacobian`，每帧使用 `diag(H^T R_used^{-1} H)` 在位置块和速度块归一化生成动态 OC 权重；比较 CKF、RF-only、RF+VelOC-fixed、RF+GeomOC 四组。
- 结果归档：[EXP-016](artifacts/EXP-016)，摘要为 [sar_rf_oc_weight_validation.md](artifacts/EXP-016/sar_rf_oc_weight_validation.md)。
  - 图：[sar_rf_oc_weight_validation.png](artifacts/EXP-016/sar_rf_oc_weight_validation.png)
- 结论：RF+VelOC 相对 RF-only 全程位置 -2.739%、全程速度 12.979%；RF+GeomOC 相对 RF+VelOC-fixed 全程位置 5.325%、全程速度 -14.690%。
- 发散检查：三种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：若 GeomOC 优于固定 VelOC，说明 SAR 几何自适应权重比固定速度子空间更合适；若未优于固定 VelOC，则说明当前块归一化雅可比权重仍需加入滑窗几何或权重上限扫描。
- 建议下一步：根据本轮结果决定是否做 `obs_geometry_max_weight` 扫描或滑窗可观测性 OC。

## EXP-017：SAR RF-SUF 几何自适应 OC 权重验证

- 实验目的：验证基于 SAR 雅可比几何信息的动态 OC 权重是否优于固定速度三维 VelOC。
- 改动内容：新增 `obs_weight_mode=sar_geometry_jacobian`，每帧使用 `diag(H^T R_used^{-1} H)` 在位置块和速度块归一化生成动态 OC 权重；比较 CKF、RF-only、RF+VelOC-fixed、RF+GeomOC 四组。
- 结果归档：[EXP-017](artifacts/EXP-017)，摘要为 [sar_rf_oc_weight_validation.md](artifacts/EXP-017/sar_rf_oc_weight_validation.md)。
  - 图：[sar_rf_oc_weight_validation.png](artifacts/EXP-017/sar_rf_oc_weight_validation.png)
  - 全程 RMSE 图：[sar_rf_oc_weight_validation_full_rmse.png](artifacts/EXP-017/sar_rf_oc_weight_validation_full_rmse.png)
- 结论：RF+VelOC 相对 RF-only 全程位置 0.330%、全程速度 17.452%；RF+GeomOC 相对 RF+VelOC-fixed 全程位置 0.256%、全程速度 -5.759%。
- 发散检查：三种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：若 GeomOC 优于固定 VelOC，说明 SAR 几何自适应权重比固定速度子空间更合适；若未优于固定 VelOC，则说明当前块归一化雅可比权重仍需加入滑窗几何或权重上限扫描。
- 建议下一步：根据本轮结果决定是否做 `obs_geometry_max_weight` 扫描或滑窗可观测性 OC。
## EXP-018：SAR RF-SUF 几何自适应 OC 权重验证

- 实验目的：验证基于 SAR 雅可比几何信息的动态 OC 权重是否优于固定速度三维 VelOC。
- 改动内容：新增 `obs_weight_mode=sar_geometry_jacobian`，每帧使用 `diag(H^T R_used^{-1} H)` 在位置块和速度块归一化生成动态 OC 权重；比较 CKF、RF-only、RF+VelOC-fixed、RF+GeomOC 四组。
- 结果归档：[EXP-018](artifacts/EXP-018)，摘要为 [sar_rf_oc_weight_validation.md](artifacts/EXP-018/sar_rf_oc_weight_validation.md)。
  - 图：[sar_rf_oc_weight_validation.png](artifacts/EXP-018/sar_rf_oc_weight_validation.png)
  - 全程时序 RMSE 图：[sar_rf_oc_weight_validation_full_rmse.png](artifacts/EXP-018/sar_rf_oc_weight_validation_full_rmse.png)
- 结论：RF+VelOC 相对 RF-only 全程位置 0.330%、全程速度 17.452%；RF+GeomOC 相对 RF+VelOC-fixed 全程位置 0.256%、全程速度 -5.759%。
- 发散检查：三种滤波器均未出现运行失败或非有限状态。
- 对推理链的影响：若 GeomOC 优于固定 VelOC，说明 SAR 几何自适应权重比固定速度子空间更合适；若未优于固定 VelOC，则说明当前块归一化雅可比权重仍需加入滑窗几何或权重上限扫描。
- 建议下一步：根据本轮结果决定是否做 `obs_geometry_max_weight` 扫描或滑窗可观测性 OC。

## EXP-019：SAR RF-OC 后验重构分母消融

- 实验目的：验证后验重构白化参考使用论文式 `P_{k|k-1}-Q_d`，还是使用动态点云样本协方差 `cov(Xi_dyn)` 更合适。
- 改动内容：新增 `post_reconstruct_denominator_mode`，比较 CKF、RF+VelOC-theoryDen、RF+VelOC-sampleDen 三组，均关闭 VB。
- 结果归档：[EXP-019](artifacts/EXP-019)，摘要为 [sar_rf_oc_denominator_ablation.md](artifacts/EXP-019/sar_rf_oc_denominator_ablation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_denominator_ablation_full_rmse.png](artifacts/EXP-019/sar_rf_oc_denominator_ablation_full_rmse.png)
- 结论：样本分母相对理论分母，全程位置 0.000%、全程速度 0.000%。
- 对推理链的影响：两种分母在 20 次 MC 下输出完全一致，说明 `cov(Xi_dyn)` 与 `P_{k|k-1}-Q_d` 在当前实现中没有形成实际差异；默认保留论文式分母即可。
- 建议下一步：若差异明显，再在 RF-only、GeomOC 或不同 `obs_weights` 下复核该分母选择。

## EXP-020：SAR RF-OC 后验重构分母消融

- 实验目的：验证后验重构白化参考使用论文式 `P_{k|k-1}-Q_d`，还是使用动态点云样本协方差 `cov(Xi_dyn)` 更合适。
- 改动内容：新增 `post_reconstruct_denominator_mode`，比较 CKF、RF+VelOC-theoryDen、RF+VelOC-sampleDen 三组，均关闭 VB。
- 结果归档：[EXP-020](artifacts/EXP-020)，摘要为 [sar_rf_oc_denominator_ablation.md](artifacts/EXP-020/sar_rf_oc_denominator_ablation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_denominator_ablation_full_rmse.png](artifacts/EXP-020/sar_rf_oc_denominator_ablation_full_rmse.png)
- 结论：样本分母相对理论分母，全程位置 0.000%、全程速度 0.000%。
- 对推理链的影响：本轮更支持论文式理论协方差锚定，点云样本协方差不宜直接替换默认分母。
- 建议下一步：若差异明显，再在 RF-only、GeomOC 或不同 `obs_weights` 下复核该分母选择。
## EXP-001：SAR RF-OC 惯导Q消融

- 实验目的：评估Q尺度变化对清洁SAR场景（无outlier）下 CKF、RF-only、RF+VelOC、RF+GeomOC 的鲁棒性与收敛性能的影响。
- Q 因子列表：0.5, 1, 2
- 结果归档：[EXP-001](artifacts/EXP-001)，摘要为 [sar_rf_oc_q_ablation.md](artifacts/EXP-001/sar_rf_oc_q_ablation.md)。
  - 图：[sar_rf_oc_q_ablation.png](artifacts/EXP-001/sar_rf_oc_q_ablation.png)
  - 全程时序 RMSE 图：[sar_rf_oc_q_ablation_full_rmse.png](artifacts/EXP-001/sar_rf_oc_q_ablation_full_rmse.png)
- 结果归档后端文件为：
  - Qx0p5：RF-only 相对 CKF 全程位置 4.099%，速度 -1.818%；RF+VelOC 相对 RF-only 全程位置 0.786%，速度 17.868%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 -1.393%，速度 -9.277%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 -1.393%，速度 -9.277%。
  - Qx1：RF-only 相对 CKF 全程位置 3.251%，速度 -11.546%；RF+VelOC 相对 RF-only 全程位置 0.434%，速度 22.796%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 0.593%，速度 -6.054%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 0.593%，速度 -6.054%。
  - Qx2：RF-only 相对 CKF 全程位置 4.865%，速度 0.471%；RF+VelOC 相对 RF-only 全程位置 -1.763%，速度 15.710%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 1.013%，速度 -5.941%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 1.013%，速度 -5.941%。
## EXP-001：SAR RF-OC 惯导Q消融

- 实验目的：评估Q尺度变化对清洁SAR场景（无outlier）下 CKF、RF-only、RF+VelOC、RF+GeomOC 的鲁棒性与收敛性能的影响。
- Q 因子列表：0.5, 1, 2
- 结果归档：[EXP-001](artifacts/EXP-001)，摘要为 [sar_rf_oc_q_ablation.md](artifacts/EXP-001/sar_rf_oc_q_ablation.md)。
  - 图：[sar_rf_oc_q_ablation.png](artifacts/EXP-001/sar_rf_oc_q_ablation.png)
  - 全程时序 RMSE 图：[sar_rf_oc_q_ablation_full_rmse.png](artifacts/EXP-001/sar_rf_oc_q_ablation_full_rmse.png)
- 结果归档后端文件为：
  - Qx0p5：RF-only 相对 CKF 全程位置 3.446%，速度 -1.376%；RF+VelOC 相对 RF-only 全程位置 1.054%，速度 13.724%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 -0.343%，速度 -4.254%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 -0.343%，速度 -4.254%。
  - Qx1：RF-only 相对 CKF 全程位置 4.186%，速度 -7.857%；RF+VelOC 相对 RF-only 全程位置 0.330%，速度 17.452%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 0.256%，速度 -5.759%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 0.256%，速度 -5.759%。
  - Qx2：RF-only 相对 CKF 全程位置 5.628%，速度 -4.506%；RF+VelOC 相对 RF-only 全程位置 -1.178%，速度 11.483%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 0.554%，速度 0.606%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 0.554%，速度 0.606%。
## EXP-001：SAR RF-OC 惯导Q消融

- 实验目的：评估Q尺度变化对清洁SAR场景（无outlier）下 CKF、RF-only、RF+VelOC、RF+GeomOC 的鲁棒性与收敛性能的影响。
- Q 因子列表：1
- 结果归档：[EXP-001](artifacts/EXP-001)，摘要为 [sar_rf_oc_q_ablation.md](artifacts/EXP-001/sar_rf_oc_q_ablation.md)。
  - 图：[sar_rf_oc_q_ablation.png](artifacts/EXP-001/sar_rf_oc_q_ablation.png)
  - 全程时序 RMSE 图：[sar_rf_oc_q_ablation_full_rmse.png](artifacts/EXP-001/sar_rf_oc_q_ablation_full_rmse.png)
- 结果归档后端文件为：
  - Qx1：RF-only 相对 CKF 全程位置 14.781%，速度 -3.246%；RF+VelOC 相对 RF-only 全程位置 -2.739%，速度 12.979%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 5.325%，速度 -14.690%。
## EXP-001：SAR RF-OC 惯导Q消融

- 实验目的：评估Q尺度变化对清洁SAR场景（无outlier）下 CKF、RF-only、RF+VelOC、RF+GeomOC 的鲁棒性与收敛性能的影响。
- Q 因子列表：0.5, 1, 2
- 结果归档：[EXP-001](artifacts/EXP-001)，摘要为 [sar_rf_oc_q_ablation.md](artifacts/EXP-001/sar_rf_oc_q_ablation.md)。
  - 图：[sar_rf_oc_q_ablation.png](artifacts/EXP-001/sar_rf_oc_q_ablation.png)
  - 全程时序 RMSE 图：[sar_rf_oc_q_ablation_full_rmse.png](artifacts/EXP-001/sar_rf_oc_q_ablation_full_rmse.png)
- 结果归档后端文件为：
  - Qx0p5：RF-only 相对 CKF 全程位置 3.446%，速度 -1.376%；RF+VelOC 相对 RF-only 全程位置 1.054%，速度 13.724%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 -0.343%，速度 -4.254%。
  - Qx1：RF-only 相对 CKF 全程位置 4.186%，速度 -7.857%；RF+VelOC 相对 RF-only 全程位置 0.330%，速度 17.452%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 0.256%，速度 -5.759%。
  - Qx2：RF-only 相对 CKF 全程位置 5.628%，速度 -4.506%；RF+VelOC 相对 RF-only 全程位置 -1.178%，速度 11.483%。
  - RF+GeomOC 相对 RF+VelOC 全程位置 0.554%，速度 0.606%。

## EXP-021：SAR RF-OC 机制验证实验

- 实验目的：验证 RF-SUF 的高维点云作用和 OC 后验补偿作用是否能被机制诊断量支撑，而不是只看 RMSE 数值变化。
- 改动内容：新增同预测协方差下 RF/标准 CKF 点云的 `Pzz/Pxz/K` 对照、OC 分块补偿、Fisher 信息与 pseudo-CRLB 局部几何代理；比较 CKF、RF-only、VelOC、GeomOC 四组。
- 结果归档：[EXP-021](artifacts/EXP-021)，摘要为 [sar_rf_oc_mechanism_validation.md](artifacts/EXP-021/sar_rf_oc_mechanism_validation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_mechanism_validation_full_rmse.png](artifacts/EXP-021/sar_rf_oc_mechanism_validation_full_rmse.png)
  - RF 量测统计图：[sar_rf_oc_mechanism_validation_rf_stats.png](artifacts/EXP-021/sar_rf_oc_mechanism_validation_rf_stats.png)
  - OC 补偿链条图：[sar_rf_oc_mechanism_validation_oc_chain.png](artifacts/EXP-021/sar_rf_oc_mechanism_validation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rf_oc_mechanism_validation_fisher_crlb.png](artifacts/EXP-021/sar_rf_oc_mechanism_validation_fisher_crlb.png)
- 结论：RF-only 相对 CKF 全程位置 5.987%、速度 -51.193%；RF-only 的预测协方差匹配误差 2.209e-05，但量测统计差异为 Pzz 1.457e-02、Pxz 5.085e-03、K 2.473e-02，说明机制证据应落在非线性量测统计而不是协方差大小本身。
- 对推理链的影响：VelOC 相对 RF-only 速度 37.898%，DeltaE_vel 2.711e+00 且 A+速度收缩比由 0.813887 到 0.879257，支持“OC 是对 RF 后验速度子空间过度压缩的补偿”这一解释；GeomOC 相对 VelOC 位置 -0.140%、速度 -8.252%，说明当前单帧几何自适应更适合作为解释性权重而非速度最优调参结论。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-022：SAR RF-OC 机制验证实验

- 实验目的：验证 RF-SUF 的高维点云作用和 OC 后验补偿作用是否能被机制诊断量支撑，而不是只看 RMSE 数值变化。
- 改动内容：新增同预测协方差下 RF/标准 CKF 点云的 `Pzz/Pxz/K` 对照、OC 分块补偿、Fisher 信息与 pseudo-CRLB 局部几何代理；比较 CKF、RF-only、VelOC、GeomOC 四组。
- 结果归档：[EXP-022](artifacts/EXP-022)，摘要为 [sar_rf_oc_mechanism_validation.md](artifacts/EXP-022/sar_rf_oc_mechanism_validation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_mechanism_validation_full_rmse.png](artifacts/EXP-022/sar_rf_oc_mechanism_validation_full_rmse.png)
  - RF 量测统计图：[sar_rf_oc_mechanism_validation_rf_stats.png](artifacts/EXP-022/sar_rf_oc_mechanism_validation_rf_stats.png)
  - OC 补偿链条图：[sar_rf_oc_mechanism_validation_oc_chain.png](artifacts/EXP-022/sar_rf_oc_mechanism_validation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rf_oc_mechanism_validation_fisher_crlb.png](artifacts/EXP-022/sar_rf_oc_mechanism_validation_fisher_crlb.png)
- 结论：RF-only 相对 CKF 全程位置 4.186%、速度 -7.857%；RF-only 的预测协方差匹配误差 3.255e-05，但量测统计差异为 Pzz 1.321e-02、Pxz 4.672e-03、K 2.180e-02，说明机制证据应落在非线性量测统计而不是协方差大小本身。
- 对推理链的影响：VelOC 相对 RF-only 速度 17.452%，DeltaE_vel 2.287e+00 且 A+速度收缩比由 0.816547 到 0.882846，支持“OC 是对 RF 后验速度子空间过度压缩的补偿”这一解释；GeomOC 相对 VelOC 位置 0.256%、速度 -5.759%，说明当前单帧几何自适应更适合作为解释性权重候选，而非速度最优调参结论。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-023：SAR RF-OC 机制验证实验

- 实验目的：验证 RF-SUF 的高维点云作用和 OC 后验补偿作用是否能被机制诊断量支撑，而不是只看 RMSE 数值变化。
- 改动内容：新增同预测协方差下 RF/标准 CKF 点云的 `Pzz/Pxz/K` 对照、OC 分块补偿、Fisher 信息与 pseudo-CRLB 局部几何代理；比较 CKF、RF-only、VelOC、GeomOC 四组。
- 结果归档：[EXP-023](artifacts/EXP-023)，摘要为 [sar_rf_oc_mechanism_validation.md](artifacts/EXP-023/sar_rf_oc_mechanism_validation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_mechanism_validation_full_rmse.png](artifacts/EXP-023/sar_rf_oc_mechanism_validation_full_rmse.png)
  - RF 量测统计图：[sar_rf_oc_mechanism_validation_rf_stats.png](artifacts/EXP-023/sar_rf_oc_mechanism_validation_rf_stats.png)
  - OC 补偿链条图：[sar_rf_oc_mechanism_validation_oc_chain.png](artifacts/EXP-023/sar_rf_oc_mechanism_validation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rf_oc_mechanism_validation_fisher_crlb.png](artifacts/EXP-023/sar_rf_oc_mechanism_validation_fisher_crlb.png)
- 结论：RF-only 相对 CKF 全程位置 4.186%、速度 -7.857%；RF-only 的预测协方差匹配误差 3.255e-05，但量测统计差异为 Pzz 1.321e-02、Pxz 4.672e-03、K 2.180e-02，说明机制证据应落在非线性量测统计而不是协方差大小本身。
- 对推理链的影响：VelOC 相对 RF-only 速度 17.452%，DeltaE_vel 2.287e+00 且 A+速度收缩比由 0.816547 到 0.882846，支持“OC 是对 RF 后验速度子空间过度压缩的补偿”这一解释；GeomOC 相对 VelOC 位置 0.256%、速度 -5.759%，说明当前单帧几何自适应更适合作为解释性权重候选，而非速度最优调参结论。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-024：SAR RF-OC 机制验证实验

- 实验目的：验证 RF-SUF 的高维点云作用和 OC 后验补偿作用是否能被机制诊断量支撑，而不是只看 RMSE 数值变化。
- 改动内容：新增高采样 reference 对照、真实更新方向、NIS/NEES/coverage 一致性诊断；保留同预测协方差下 RF/标准 CKF 点云的 `Pzz/Pxz/K` 对照、OC 分块补偿、Fisher 信息与 pseudo-CRLB 局部几何代理；比较 CKF、RF-only、VelOC、GeomOC 四组。
- 结果归档：[EXP-024](artifacts/EXP-024)，摘要为 [sar_rf_oc_mechanism_validation.md](artifacts/EXP-024/sar_rf_oc_mechanism_validation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_mechanism_validation_full_rmse.png](artifacts/EXP-024/sar_rf_oc_mechanism_validation_full_rmse.png)
  - RF 量测统计图：[sar_rf_oc_mechanism_validation_rf_stats.png](artifacts/EXP-024/sar_rf_oc_mechanism_validation_rf_stats.png)
  - OC 补偿链条图：[sar_rf_oc_mechanism_validation_oc_chain.png](artifacts/EXP-024/sar_rf_oc_mechanism_validation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rf_oc_mechanism_validation_fisher_crlb.png](artifacts/EXP-024/sar_rf_oc_mechanism_validation_fisher_crlb.png)
  - RF reference 图：[sar_rf_oc_mechanism_validation_rf_reference_accuracy.png](artifacts/EXP-024/sar_rf_oc_mechanism_validation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rf_oc_mechanism_validation_update_truth.png](artifacts/EXP-024/sar_rf_oc_mechanism_validation_update_truth.png)
  - 一致性图：[sar_rf_oc_mechanism_validation_oc_nees_coverage.png](artifacts/EXP-024/sar_rf_oc_mechanism_validation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 5.987%、速度 -51.193%；RF reference 证据判定为“支持”，K 到 reference 的 used/std 误差为 8.798e-03/1.408e-02，K better fraction 0.958。
- 对推理链的影响：RF 更新方向证据判定为“不支持”，CKF/RF 的位置 error reduction 为 0.0556/0.0428；VelOC 相对 RF-only 速度 37.898%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 470.4405/30.4640，coverage 为 0.108/0.292。
- GeomOC 解释：GeomOC 相对 VelOC 位置 -0.140%、速度 -8.252%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-025：SAR RF-OC 机制验证实验

- 实验目的：验证 RF-SUF 的高维点云作用和 OC 后验补偿作用是否能被机制诊断量支撑，而不是只看 RMSE 数值变化。
- 改动内容：新增高采样 reference 对照、真实更新方向、NIS/NEES/coverage 一致性诊断；保留同预测协方差下 RF/标准 CKF 点云的 `Pzz/Pxz/K` 对照、OC 分块补偿、Fisher 信息与 pseudo-CRLB 局部几何代理；比较 CKF、RF-only、VelOC、GeomOC 四组。
- 结果归档：[EXP-025](artifacts/EXP-025)，摘要为 [sar_rf_oc_mechanism_validation.md](artifacts/EXP-025/sar_rf_oc_mechanism_validation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_mechanism_validation_full_rmse.png](artifacts/EXP-025/sar_rf_oc_mechanism_validation_full_rmse.png)
  - RF 量测统计图：[sar_rf_oc_mechanism_validation_rf_stats.png](artifacts/EXP-025/sar_rf_oc_mechanism_validation_rf_stats.png)
  - OC 补偿链条图：[sar_rf_oc_mechanism_validation_oc_chain.png](artifacts/EXP-025/sar_rf_oc_mechanism_validation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rf_oc_mechanism_validation_fisher_crlb.png](artifacts/EXP-025/sar_rf_oc_mechanism_validation_fisher_crlb.png)
  - RF reference 图：[sar_rf_oc_mechanism_validation_rf_reference_accuracy.png](artifacts/EXP-025/sar_rf_oc_mechanism_validation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rf_oc_mechanism_validation_update_truth.png](artifacts/EXP-025/sar_rf_oc_mechanism_validation_update_truth.png)
  - 一致性图：[sar_rf_oc_mechanism_validation_oc_nees_coverage.png](artifacts/EXP-025/sar_rf_oc_mechanism_validation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 5.987%、速度 -51.193%；RF reference 证据判定为“支持”，K 到 reference 的 used/std 误差为 8.798e-03/1.408e-02，K better fraction 0.958。
- 对推理链的影响：RF 更新方向证据判定为“不支持”，CKF/RF 的位置 error reduction 为 0.0556/0.0428；VelOC 相对 RF-only 速度 37.898%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 470.4405/30.4640，coverage 为 0.108/0.292。
- GeomOC 解释：GeomOC 相对 VelOC 位置 -0.140%、速度 -8.252%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-026：SAR RF-OC 机制验证实验

- 实验目的：验证 RF-SUF 的高维点云作用和 OC 后验补偿作用是否能被机制诊断量支撑，而不是只看 RMSE 数值变化。
- 改动内容：新增高采样 reference 对照、真实更新方向、NIS/NEES/coverage 一致性诊断；保留同预测协方差下 RF/标准 CKF 点云的 `Pzz/Pxz/K` 对照、OC 分块补偿、Fisher 信息与 pseudo-CRLB 局部几何代理；比较 CKF、RF-only、VelOC、GeomOC 四组。
- 结果归档：[EXP-026](artifacts/EXP-026)，摘要为 [sar_rf_oc_mechanism_validation.md](artifacts/EXP-026/sar_rf_oc_mechanism_validation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_mechanism_validation_full_rmse.png](artifacts/EXP-026/sar_rf_oc_mechanism_validation_full_rmse.png)
  - RF 量测统计图：[sar_rf_oc_mechanism_validation_rf_stats.png](artifacts/EXP-026/sar_rf_oc_mechanism_validation_rf_stats.png)
  - OC 补偿链条图：[sar_rf_oc_mechanism_validation_oc_chain.png](artifacts/EXP-026/sar_rf_oc_mechanism_validation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rf_oc_mechanism_validation_fisher_crlb.png](artifacts/EXP-026/sar_rf_oc_mechanism_validation_fisher_crlb.png)
  - RF reference 图：[sar_rf_oc_mechanism_validation_rf_reference_accuracy.png](artifacts/EXP-026/sar_rf_oc_mechanism_validation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rf_oc_mechanism_validation_update_truth.png](artifacts/EXP-026/sar_rf_oc_mechanism_validation_update_truth.png)
  - 一致性图：[sar_rf_oc_mechanism_validation_oc_nees_coverage.png](artifacts/EXP-026/sar_rf_oc_mechanism_validation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 5.987%、速度 -51.193%；RF reference 证据判定为“支持”，K 到 reference 的 used/std 误差为 6.960e-03/2.813e-02，K better fraction 0.983。
- 对推理链的影响：RF 更新方向证据判定为“不支持”，CKF/RF 的位置 error reduction 为 0.0556/0.0428；VelOC 相对 RF-only 速度 37.898%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 470.4405/30.4640，coverage 为 0.108/0.292。
- GeomOC 解释：GeomOC 相对 VelOC 位置 -0.140%、速度 -8.252%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-027：SAR RF-OC 机制验证实验

- 实验目的：验证 RF-SUF 的高维点云作用和 OC 后验补偿作用是否能被机制诊断量支撑，而不是只看 RMSE 数值变化。
- 改动内容：新增高采样 reference 对照、真实更新方向、NIS/NEES/coverage 一致性诊断；保留同预测协方差下 RF/标准 CKF 点云的 `Pzz/Pxz/K` 对照、OC 分块补偿、Fisher 信息与 pseudo-CRLB 局部几何代理；比较 CKF、RF-only、VelOC、GeomOC 四组。
- 结果归档：[EXP-027](artifacts/EXP-027)，摘要为 [sar_rf_oc_mechanism_validation.md](artifacts/EXP-027/sar_rf_oc_mechanism_validation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_mechanism_validation_full_rmse.png](artifacts/EXP-027/sar_rf_oc_mechanism_validation_full_rmse.png)
  - RF 量测统计图：[sar_rf_oc_mechanism_validation_rf_stats.png](artifacts/EXP-027/sar_rf_oc_mechanism_validation_rf_stats.png)
  - OC 补偿链条图：[sar_rf_oc_mechanism_validation_oc_chain.png](artifacts/EXP-027/sar_rf_oc_mechanism_validation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rf_oc_mechanism_validation_fisher_crlb.png](artifacts/EXP-027/sar_rf_oc_mechanism_validation_fisher_crlb.png)
  - RF reference 图：[sar_rf_oc_mechanism_validation_rf_reference_accuracy.png](artifacts/EXP-027/sar_rf_oc_mechanism_validation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rf_oc_mechanism_validation_update_truth.png](artifacts/EXP-027/sar_rf_oc_mechanism_validation_update_truth.png)
  - 一致性图：[sar_rf_oc_mechanism_validation_oc_nees_coverage.png](artifacts/EXP-027/sar_rf_oc_mechanism_validation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 4.186%、速度 -7.857%；RF reference 证据判定为“支持”，K 到 reference 的 used/std 误差为 1.088e-02/2.403e-02，K better fraction 0.980。
- 对推理链的影响：RF 更新方向证据判定为“部分支持”，CKF/RF 的位置 error reduction 为 0.0704/0.0641；VelOC 相对 RF-only 速度 17.452%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 254.9016/28.9953，coverage 为 0.201/0.284。
- GeomOC 解释：GeomOC 相对 VelOC 位置 0.256%、速度 -5.759%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-028：SAR RF-OC 机制验证实验

- 实验目的：验证 RF-SUF 的高维点云作用和 OC 后验补偿作用是否能被机制诊断量支撑，而不是只看 RMSE 数值变化。
- 改动内容：新增高采样 reference 对照、真实更新方向、NIS/NEES/coverage 一致性诊断；保留同预测协方差下 RF/标准 CKF 点云的 `Pzz/Pxz/K` 对照、OC 分块补偿、Fisher 信息与 pseudo-CRLB 局部几何代理；比较 CKF、RF-only、VelOC、GeomOC 四组。
- 结果归档：[EXP-028](artifacts/EXP-028)，摘要为 [sar_rf_oc_mechanism_validation.md](artifacts/EXP-028/sar_rf_oc_mechanism_validation.md)。
  - 全程时序 RMSE 图：[sar_rf_oc_mechanism_validation_full_rmse.png](artifacts/EXP-028/sar_rf_oc_mechanism_validation_full_rmse.png)
  - RF 量测统计图：[sar_rf_oc_mechanism_validation_rf_stats.png](artifacts/EXP-028/sar_rf_oc_mechanism_validation_rf_stats.png)
  - OC 补偿链条图：[sar_rf_oc_mechanism_validation_oc_chain.png](artifacts/EXP-028/sar_rf_oc_mechanism_validation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rf_oc_mechanism_validation_fisher_crlb.png](artifacts/EXP-028/sar_rf_oc_mechanism_validation_fisher_crlb.png)
  - RF reference 图：[sar_rf_oc_mechanism_validation_rf_reference_accuracy.png](artifacts/EXP-028/sar_rf_oc_mechanism_validation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rf_oc_mechanism_validation_update_truth.png](artifacts/EXP-028/sar_rf_oc_mechanism_validation_update_truth.png)
  - 一致性图：[sar_rf_oc_mechanism_validation_oc_nees_coverage.png](artifacts/EXP-028/sar_rf_oc_mechanism_validation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 0.244%、速度 0.105%；RF reference 证据判定为“部分支持”，K 到 reference 的 used/std 误差为 2.105e-02/2.151e-03，K better fraction 0.017。
- 对推理链的影响：RF 更新方向证据判定为“支持”，CKF/RF 的位置 error reduction 为 0.1840/0.1862；VelOC 相对 RF-only 速度 27.270%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 271.7845/7.0764，coverage 为 0.117/0.717。
- GeomOC 解释：GeomOC 相对 VelOC 位置 -0.033%、速度 -25.397%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-029：SAR RTP RF-OC 量测消融实验

- 实验目的：在原始 SAR/INS 轨迹和匹配区切换不变的前提下，仅把量测由 range+Doppler 改成 rho/theta/phi，检验 RF/OC 能否继续体现机制与性能收益。
- 改动内容：新增 rho/theta/phi 量测模型、角度 residual wrap 和 3 维 reference 统计；保留原始轨迹、INS 编排、匹配区切换、CKF/RF-only/VelOC/GeomOC 四组对比。
- 结果归档：[EXP-029](artifacts/EXP-029)，摘要为 [sar_rtp_rf_oc_measurement_ablation.md](artifacts/EXP-029/sar_rtp_rf_oc_measurement_ablation.md)。
  - 全程时序 RMSE 图：[sar_rtp_rf_oc_measurement_ablation_full_rmse.png](artifacts/EXP-029/sar_rtp_rf_oc_measurement_ablation_full_rmse.png)
  - RF 量测统计图：[sar_rtp_rf_oc_measurement_ablation_rf_stats.png](artifacts/EXP-029/sar_rtp_rf_oc_measurement_ablation_rf_stats.png)
  - OC 补偿链条图：[sar_rtp_rf_oc_measurement_ablation_oc_chain.png](artifacts/EXP-029/sar_rtp_rf_oc_measurement_ablation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png](artifacts/EXP-029/sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png)
  - RF reference 图：[sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png](artifacts/EXP-029/sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rtp_rf_oc_measurement_ablation_update_truth.png](artifacts/EXP-029/sar_rtp_rf_oc_measurement_ablation_update_truth.png)
  - 一致性图：[sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png](artifacts/EXP-029/sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 0.244%、速度 0.105%；RF reference 证据判定为“部分支持”，K 到 reference 的 used/std 误差为 2.105e-02/2.151e-03，K better fraction 0.017。
- 对推理链的影响：RF 更新方向证据判定为“支持”，CKF/RF 的位置 error reduction 为 0.1840/0.1862；VelOC 相对 RF-only 速度 27.270%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 271.7845/7.0764，coverage 为 0.117/0.717。
- GeomOC 解释：GeomOC 相对 VelOC 位置 -0.033%、速度 -25.397%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-030：SAR RTP RF-OC 量测消融实验

- 实验目的：在原始 SAR/INS 轨迹和匹配区切换不变的前提下，仅把量测由 range+Doppler 改成 rho/theta/phi，检验 RF/OC 能否继续体现机制与性能收益。
- 改动内容：新增 rho/theta/phi 量测模型、角度 residual wrap 和 3 维 reference 统计；保留原始轨迹、INS 编排、匹配区切换、CKF/RF-only/VelOC/GeomOC 四组对比。
- 结果归档：[EXP-030](artifacts/EXP-030)，摘要为 [sar_rtp_rf_oc_measurement_ablation.md](artifacts/EXP-030/sar_rtp_rf_oc_measurement_ablation.md)。
  - 全程时序 RMSE 图：[sar_rtp_rf_oc_measurement_ablation_full_rmse.png](artifacts/EXP-030/sar_rtp_rf_oc_measurement_ablation_full_rmse.png)
  - RF 量测统计图：[sar_rtp_rf_oc_measurement_ablation_rf_stats.png](artifacts/EXP-030/sar_rtp_rf_oc_measurement_ablation_rf_stats.png)
  - OC 补偿链条图：[sar_rtp_rf_oc_measurement_ablation_oc_chain.png](artifacts/EXP-030/sar_rtp_rf_oc_measurement_ablation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png](artifacts/EXP-030/sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png)
  - RF reference 图：[sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png](artifacts/EXP-030/sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rtp_rf_oc_measurement_ablation_update_truth.png](artifacts/EXP-030/sar_rtp_rf_oc_measurement_ablation_update_truth.png)
  - 一致性图：[sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png](artifacts/EXP-030/sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 0.491%、速度 -0.163%；RF reference 证据判定为“部分支持”，K 到 reference 的 used/std 误差为 2.116e-02/2.680e-03，K better fraction 0.018。
- 对推理链的影响：RF 更新方向证据判定为“支持”，CKF/RF 的位置 error reduction 为 0.1788/0.1812；VelOC 相对 RF-only 速度 27.445%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 302.8268/4.9329，coverage 为 0.191/0.798。
- GeomOC 解释：GeomOC 相对 VelOC 位置 -0.027%、速度 -31.036%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 人工审查：按正式验收标准，RF-SUF-only 不通过，因为 `K_better_fraction=0.018`、`K_gain=-9956.559`、位置收益低于 5%、速度略恶化；VelOC 组合在速度 RMSE 与一致性上有效，但仍需增加 `CKF+VelOC-like` 或“RF 禁用但 OC 启用”对照来隔离收益来源。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-031：SAR RTP RF-OC 量测消融实验

- 实验目的：在原始 SAR/INS 轨迹和匹配区切换不变的前提下，仅把量测由 range+Doppler 改成 rho/theta/phi，检验 RF/OC 能否继续体现机制与性能收益。
- 改动内容：新增 rho/theta/phi 量测模型、角度 residual wrap 和 3 维 reference 统计；保留原始轨迹、INS 编排、匹配区切换、CKF/RF-only/VelOC/GeomOC 四组对比。
- 结果归档：[EXP-031](artifacts/EXP-031)，摘要为 [sar_rtp_rf_oc_measurement_ablation.md](artifacts/EXP-031/sar_rtp_rf_oc_measurement_ablation.md)。
  - 全程时序 RMSE 图：[sar_rtp_rf_oc_measurement_ablation_full_rmse.png](artifacts/EXP-031/sar_rtp_rf_oc_measurement_ablation_full_rmse.png)
  - RF 量测统计图：[sar_rtp_rf_oc_measurement_ablation_rf_stats.png](artifacts/EXP-031/sar_rtp_rf_oc_measurement_ablation_rf_stats.png)
  - OC 补偿链条图：[sar_rtp_rf_oc_measurement_ablation_oc_chain.png](artifacts/EXP-031/sar_rtp_rf_oc_measurement_ablation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png](artifacts/EXP-031/sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png)
  - RF reference 图：[sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png](artifacts/EXP-031/sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rtp_rf_oc_measurement_ablation_update_truth.png](artifacts/EXP-031/sar_rtp_rf_oc_measurement_ablation_update_truth.png)
  - 一致性图：[sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png](artifacts/EXP-031/sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 0.244%、速度 0.071%；RF reference 证据判定为“部分支持”，K 到 reference 的 used/std 误差为 2.105e-02/2.151e-03，K better fraction 0.017。
- 对推理链的影响：RF 更新方向证据判定为“支持”，CKF/RF 的位置 error reduction 为 0.1841/0.1862；VelOC 相对 RF-only 速度 27.270%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 271.7845/7.0764，coverage 为 0.117/0.717。
- GeomOC 解释：GeomOC 相对 VelOC 位置 -0.033%、速度 -25.397%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。

## EXP-032：SAR RTP RF-OC 量测消融实验

- 实验目的：在原始 SAR/INS 轨迹和匹配区切换不变的前提下，仅把量测由 range+Doppler 改成 rho/theta/phi，检验 RF/OC 能否继续体现机制与性能收益。
- 改动内容：新增 rho/theta/phi 量测模型、角度 residual wrap、3 维 reference 统计，以及 `CKF+VelOC-like` 协方差补偿隔离对照；保留原始轨迹、INS 编排、匹配区切换、CKF/RF-only/VelOC/GeomOC 对比。
- 结果归档：[EXP-032](artifacts/EXP-032)，摘要为 [sar_rtp_rf_oc_measurement_ablation.md](artifacts/EXP-032/sar_rtp_rf_oc_measurement_ablation.md)。
  - 全程时序 RMSE 图：[sar_rtp_rf_oc_measurement_ablation_full_rmse.png](artifacts/EXP-032/sar_rtp_rf_oc_measurement_ablation_full_rmse.png)
  - RF 量测统计图：[sar_rtp_rf_oc_measurement_ablation_rf_stats.png](artifacts/EXP-032/sar_rtp_rf_oc_measurement_ablation_rf_stats.png)
  - OC 补偿链条图：[sar_rtp_rf_oc_measurement_ablation_oc_chain.png](artifacts/EXP-032/sar_rtp_rf_oc_measurement_ablation_oc_chain.png)
  - Fisher/CRLB 图：[sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png](artifacts/EXP-032/sar_rtp_rf_oc_measurement_ablation_fisher_crlb.png)
  - RF reference 图：[sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png](artifacts/EXP-032/sar_rtp_rf_oc_measurement_ablation_rf_reference_accuracy.png)
  - 更新方向图：[sar_rtp_rf_oc_measurement_ablation_update_truth.png](artifacts/EXP-032/sar_rtp_rf_oc_measurement_ablation_update_truth.png)
  - 一致性图：[sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png](artifacts/EXP-032/sar_rtp_rf_oc_measurement_ablation_oc_nees_coverage.png)
- 结论：RF-only 相对 CKF 全程位置 0.491%、速度 -0.131%；RF reference 证据判定为“部分支持”，K 到 reference 的 used/std 误差为 2.116e-02/2.680e-03，K better fraction 0.018。
- 对推理链的影响：RF 更新方向证据判定为“支持”，CKF/RF 的位置 error reduction 为 0.1788/0.1812；VelOC 相对 RF-only 速度 27.445%，OC 一致性证据判定为“支持”，RF/VelOC 的速度 NEES 为 302.8268/4.9329，coverage 为 0.191/0.798。
- 人工审查：新增 `CKF+VelOC-like` 后，速度 RMSE 为 6.399020，几乎等于 `RF-SUF+VelOC` 的 6.395637；速度 NEES/coverage 为 4.8514/0.803，略优于 `RF-SUF+VelOC` 的 4.9329/0.798。因此速度收益主要来自 VelOC-like 后验协方差补偿，不应归因为 RF 点云继承。
- GeomOC 解释：GeomOC 相对 VelOC 位置 -0.027%、速度 -31.036%；若一致性/RMSE 未同时占优，仍按“几何自适应候选”写，不写成稳定更优。
- 建议下一步：若要进一步强化可观性论证，应考虑滑窗 Fisher/可观性矩阵，而不是把单帧 `H^T R^{-1}H` 直接写成严格可观性证明。
