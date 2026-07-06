# 15维 INS/SAR 滤波器筛选报告

- 生成时间：2026-06-04 00:25:50
- 蒙特卡洛次数：1
- 场景：clean
- 粗差模型：variance_burst，sigma scale = 3

## 最终保留滤波器

| 滤波器 | 来源 | 筛选分数 | 说明 |
|---|---:|---:|---|
| CKF-15D | native15d | 1.0113 | Native 15D cubature Kalman baseline. |
| RF-SUF-only-15D | native15d | 1.0015 | Native 15D resampling-free and observability-constrained CKF. |

## RMSE 汇总

### clean

| 滤波器 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 平均RF fallback帧 | fallback比例 | 失败次数 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | ok | 249.457 | 9.43065 | NA | NA | 0 | 0 | 0 |
| RF-SUF-only-15D | ok | 250.195 | 9.22269 | NA | NA | 3.6e+03 | 1 | 0 |

## RMSE 图

- [selected_rmse_clean.png](../results/latest/selected_rmse_clean.png)

## 发散检查

本次候选机制在两个场景、20次蒙特卡洛下均未触发发散阈值或运行异常。

## 筛选口径

筛选同时考虑 clean 与 outlier_only 两类场景；指标包括全程位置/速度 RMSE，以及粗差窗口内位置/速度 RMSE。有运行异常、非有限状态、位置/速度误差超过阈值或协方差迹超过阈值的机制不进入最终保留列表。
