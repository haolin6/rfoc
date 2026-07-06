# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 01:30:44
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_fixedlag_pos_gain_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_fixedlag_pos_gain_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| FixedLag-p0p03_v0-15D | ok | 5 | 180.069 | 8.57267 | 50.4016 | 8.60102 |
| FixedLag-p0p05_v0-15D | ok | 5 | 179.911 | 8.61882 | 54.0532 | 8.58589 |
| FixedLag-p0p08_v0-15D | ok | 5 | 179.738 | 8.6939 | 59.299 | 8.56081 |
| FixedLag-p0p10_v0-15D | ok | 5 | 179.662 | 8.74739 | 62.622 | 8.54354 |
| FixedLag-p0p15_v0-15D | ok | 5 | 179.587 | 8.89098 | 70.3207 | 8.50213 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| FixedLag-p0p03_v0-15D | 168.658 | 8.67561 | 37.948 | 6.84853 | 47.9801 | 8.05805 |
| FixedLag-p0p05_v0-15D | 168.541 | 8.71066 | 37.1957 | 6.90883 | 47.3527 | 8.11551 |
| FixedLag-p0p08_v0-15D | 168.436 | 8.76682 | 36.3955 | 7.00971 | 46.634 | 8.21001 |
| FixedLag-p0p10_v0-15D | 168.408 | 8.80642 | 36.0639 | 7.08304 | 46.2902 | 8.27775 |
| FixedLag-p0p15_v0-15D | 168.459 | 8.91191 | 35.8542 | 7.28375 | 45.8528 | 8.46017 |
