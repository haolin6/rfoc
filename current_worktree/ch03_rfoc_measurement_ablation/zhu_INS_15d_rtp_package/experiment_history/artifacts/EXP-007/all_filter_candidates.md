# 全部候选滤波器与15维移植关系

本表保留了原根目录六维滤波器的来源文件，并说明它们在 15 维 INS/SAR 误差状态中的等价机制。多个六维算法若落到同一 15 维机制，会共享一次蒙特卡洛运行结果。

| 候选名 | 来源 | 15维执行机制 | 源文件 | 移植说明 |
|---|---:|---|---|---|
| CKF-15D | native15d | ckf_base | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D cubature Kalman baseline. |
| RF-SUF-only-15D | native15d | rf_suf_only | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D resampling-free sigma-point update without VB or OC; isolates RF-SUF against CKF. |

## 全部候选结果

### clean

| 候选名 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 平均RF fallback帧 | fallback比例 | 失败次数 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | ok | 413.263 | 9.02051 | NA | NA | 0 | 0 | 0 |
| RF-SUF-only-15D | ok | 395.963 | 9.72924 | NA | NA | 0 | 0 | 0 |

