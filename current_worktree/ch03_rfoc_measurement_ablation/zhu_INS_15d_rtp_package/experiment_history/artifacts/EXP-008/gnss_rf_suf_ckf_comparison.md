# GNSS/INS clean 场景 RF-SUF vs CKF 对比

- 生成时间：2026-06-04 00:58:17
- 蒙特卡洛次数：1
- IMU 频率：200.0 Hz
- GNSS 频率：5.0 Hz，更新次数：180
- GNSS 构造：真值位置/速度 + 零均值白噪声，无量测偏差、无粗差、无 outage。
- GNSS 位置噪声标准差：[5, 5, 5] m
- GNSS 速度噪声标准差：[0.1, 0.1, 0.1] m/s
- RF-SUF-only 设置：关闭 VB，关闭 OC，测量协方差与 CKF 保持同一标称 GNSS R。
- 归档编号：[EXP-008](../../experiment_history/artifacts/EXP-008)

## RMSE 汇总

| 滤波器 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) | 平均RF fallback帧 | fallback比例 | 平均重采样帧 | 后验协方差相对误差max |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | ok | 194.511824 | 0.642382 | 0 | 0 | 7.2e+03 | 2.55167e-15 |
| RF-SUF-only-15D | ok | 194.719178 | 0.868195 | 0 | 0 | 0 | 0.0491075 |

## 结论

- RF-SUF-only 相对 CKF 的位置 RMSE 变化：-0.107%。
- RF-SUF-only 相对 CKF 的速度 RMSE 变化：-35.152%。
- 在这个无偏 GNSS clean 场景中，RF-SUF-only 没有显示位置正收益。
- RF-SUF-only 的 fallback 统计用于确认是否真正走了无重采样链条。

## 图

- [gnss_rf_suf_ckf_comparison.png](gnss_rf_suf_ckf_comparison.png)
