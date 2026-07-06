# 15维 INS/SAR 滤波器筛选报告

- 生成时间：2026-05-06 19:47:36
- 蒙特卡洛次数：20
- 场景：clean, outlier_only
- 粗差模型：variance_burst，sigma scale = 3

## 最终保留滤波器

| 滤波器 | 来源 | 筛选分数 | 说明 |
|---|---:|---:|---|
| CKF-15D | native15d | 1.0878 | Native 15D cubature Kalman baseline. |
| ROCRCKF-scalarR-15D | native15d | 1.2401 | Native 15D ROCRCKF scalar R-ratio version. |
| RCKF-RFOC-15D | native15d | 1.0326 | Native 15D resampling-free and observability-constrained CKF. |
| FixedLag-robust-15D | native15d | 1.0890 | Native 15D fixed-lag robust SAR smoother feedback. |
| root alg_fkf -> temporalDCS-15D | ported6d | 1.0897 | Fractional-measurement idea rewritten as temporal residual down-weighting in 15D. |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ported6d | 1.0934 | Joint P/R light prototype rewritten as residual and geometry proxy scaling. |

## RMSE 汇总

### clean

| 滤波器 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 失败次数 |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | ok | 413.263 | 9.02051 | NA | NA | 0 |
| ROCRCKF-scalarR-15D | ok | 417.802 | 12.3373 | NA | NA | 0 |
| RCKF-RFOC-15D | ok | 411.775 | 8.24621 | NA | NA | 0 |
| FixedLag-robust-15D | ok | 413.238 | 9.04277 | NA | NA | 0 |
| root alg_fkf -> temporalDCS-15D | ok | 413.275 | 9.03759 | NA | NA | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 412.856 | 9.1229 | NA | NA | 0 |

### outlier_only

| 滤波器 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 失败次数 |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | ok | 413.435 | 9.21309 | 54.6178 | 9.64483 | 0 |
| ROCRCKF-scalarR-15D | ok | 417.945 | 12.3494 | 52.4087 | 10.9931 | 0 |
| RCKF-RFOC-15D | ok | 411.962 | 8.4472 | 54.5911 | 8.47483 | 0 |
| FixedLag-robust-15D | ok | 413.408 | 9.2337 | 54.6017 | 9.66413 | 0 |
| root alg_fkf -> temporalDCS-15D | ok | 413.456 | 9.23803 | 54.7719 | 9.67143 | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 413.038 | 9.30236 | 54.6155 | 9.75367 | 0 |

## RMSE 图

- [selected_rmse_clean.png](../results/latest/selected_rmse_clean.png)
- [selected_rmse_outlier_only.png](../results/latest/selected_rmse_outlier_only.png)

## 发散检查

本次候选机制在两个场景、20次蒙特卡洛下均未触发发散阈值或运行异常。

## 筛选口径

筛选同时考虑 clean 与 outlier_only 两类场景；指标包括全程位置/速度 RMSE，以及粗差窗口内位置/速度 RMSE。有运行异常、非有限状态、位置/速度误差超过阈值或协方差迹超过阈值的机制不进入最终保留列表。
