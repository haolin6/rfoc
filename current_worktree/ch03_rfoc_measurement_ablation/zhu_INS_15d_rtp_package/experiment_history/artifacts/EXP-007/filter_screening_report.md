# 15维 INS/SAR 滤波器筛选报告

- 生成时间：2026-06-04 00:27:45
- 蒙特卡洛次数：20
- 场景：clean
- 粗差模型：variance_burst，sigma scale = 3

## 最终保留滤波器

| 滤波器 | 来源 | 筛选分数 | 说明 |
|---|---:|---:|---|
| CKF-15D | native15d | 1.0218 | Native 15D cubature Kalman baseline. |
| RF-SUF-only-15D | native15d | 1.0393 | Native 15D resampling-free sigma-point update without VB or OC; isolates RF-SUF against CKF. |

## RMSE 汇总

### clean

| 滤波器 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 平均RF fallback帧 | fallback比例 | 失败次数 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | ok | 413.263 | 9.02051 | NA | NA | 0 | 0 | 0 |
| RF-SUF-only-15D | ok | 395.963 | 9.72924 | NA | NA | 0 | 0 | 0 |

## RMSE 图

- [selected_rmse_clean.png](../results/latest/selected_rmse_clean.png)

## 发散检查

本次候选机制在 1 个场景、20 次蒙特卡洛下均未触发发散阈值或运行异常。

## 筛选口径

筛选场景为 `clean`；指标包括全程位置/速度 RMSE；若场景含粗差窗口，则同时统计粗差窗口内位置/速度 RMSE。有运行异常、非有限状态、位置/速度误差超过阈值或协方差迹超过阈值的机制不进入最终保留列表。
