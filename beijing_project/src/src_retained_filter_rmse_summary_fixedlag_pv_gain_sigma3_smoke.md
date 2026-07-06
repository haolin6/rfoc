# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 01:29:23
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_fixedlag_pv_gain_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_fixedlag_pv_gain_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| FixedLag-p0p05_v0p05-15D | ok | 5 | 179.857 | 8.62264 | 53.2941 | 8.51861 |
| FixedLag-p0p10_v0p10-15D | ok | 5 | 179.567 | 8.76155 | 61.1274 | 8.43976 |
| FixedLag-p0p20_v0p20-15D | ok | 5 | 179.512 | 9.09144 | 74.6095 | 8.35833 |
| FixedLag-p0p35_v0p35-15D | ok | 5 | 180.297 | 9.63619 | 90.422 | 8.39996 |
| FixedLag-p0p50_v0p50-15D | ok | 5 | 181.635 | 10.1532 | 101.522 | 8.5611 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| FixedLag-p0p05_v0p05-15D | 168.498 | 8.71671 | 36.9482 | 6.91593 | 46.9786 | 8.10942 |
| FixedLag-p0p10_v0p10-15D | 168.333 | 8.82559 | 35.5987 | 7.10367 | 45.5622 | 8.27395 |
| FixedLag-p0p20_v0p20-15D | 168.563 | 9.08218 | 35.5913 | 7.56207 | 44.6303 | 8.6718 |
| FixedLag-p0p35_v0p35-15D | 169.814 | 9.50527 | 39.4901 | 8.33544 | 46.6187 | 9.32626 |
| FixedLag-p0p50_v0p50-15D | 171.529 | 9.9065 | 45.0099 | 9.0869 | 50.8924 | 9.93325 |
