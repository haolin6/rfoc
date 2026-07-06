# RF-SUF-only vs CKF Clean 场景对比

- 生成时间：2026-06-04 00:27:45
- 场景：`clean`，无粗差，仅 SAR/INS 组合导航。
- 蒙特卡洛次数：20。
- 对比算法：`CKF-15D` 与 `RF-SUF-only-15D`。
- RF-SUF-only 设置：`force_vb_outlier=false`，`force_observability_constraint=false`，保留 resampling-free posterior sigma-point transformation，用于隔离“去重采样”本身。

| 算法 | 位置 RMSE (m) | 速度 RMSE (m/s) | 平均 RF fallback 帧 | fallback 比例 | 平均普通重采样帧 |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 413.263254 | 9.020507 | 0 | 0 | 3600 |
| RF-SUF-only-15D | 395.962864 | 9.729236 | 0 | 0 | 0 |

## 结论

RF-SUF-only 在 clean 场景下把位置 RMSE 从 413.263 m 降到 395.963 m，位置误差降低约 4.19%。速度 RMSE 从 9.021 m/s 升到 9.729 m/s，速度误差增加约 7.86%。

诊断显示 RF-SUF-only 的平均 fallback 帧数为 0，说明这次结果确实来自无重采样点云继承，而不是退回普通 CKF 重采样。CKF 的平均普通重采样帧为 3600，符合普通 CKF 每个预测步重新生成 cubature 点的机制。

这个结果支持一个较谨慎的判断：在当前 clean SAR/INS 场景里，RF-SUF 的点云继承对位置估计有收益，但并没有带来全状态一致优势，速度通道反而变差。下一步如果继续看 RFOC，应单独引入 SAR 几何相关的 OC 权重，而不是继续沿用 GNSS 式 position/velocity 全权重。
