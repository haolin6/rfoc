# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 01:40:47
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`clean`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[50; 0]`。
- SAR更新帧分段数量：clean=60, outlier=0, recovery=0。
- 图像：`src_retained_filter_rmse_all_outputsmooth_scan_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_outputsmooth_scan_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.106 | 8.53849 | 44.4796 | 8.63022 |
| CKF-OutSmooth 0.4s p+v | ok | 5 | 180.095 | 8.53811 | 45.845 | 9.03781 |
| CKF-OutSmooth 0.8s p+v | ok | 5 | 180.084 | 8.55001 | 46.2418 | 9.13879 |
| CKF-OutSmooth 1.2s p+v | ok | 5 | 180.078 | 8.58846 | 46.4029 | 9.1783 |
| CKF-OutSmooth 2.0s p+v | ok | 5 | 180.067 | 8.78285 | 46.3174 | 9.15663 |
| CKF-OutSmooth 3.0s p+v | ok | 5 | 180.055 | 9.34722 | 45.9015 | 9.04257 |
| CKF-OutSmooth 0.8s pos | ok | 5 | 180.084 | 8.53849 | 46.2418 | 8.63022 |
| CKF-OutSmooth 1.2s pos | ok | 5 | 180.078 | 8.53849 | 46.4029 | 8.63022 |
| CKF-OutSmooth 2.0s pos | ok | 5 | 180.067 | 8.53849 | 46.3174 | 8.63022 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 123.121 | 8.06989 | NaN | NaN | NaN | NaN |
| CKF-OutSmooth 0.4s p+v | 123.427 | 8.27465 | NaN | NaN | NaN | NaN |
| CKF-OutSmooth 0.8s p+v | 123.439 | 8.29573 | NaN | NaN | NaN | NaN |
| CKF-OutSmooth 1.2s p+v | 123.458 | 8.3308 | NaN | NaN | NaN | NaN |
| CKF-OutSmooth 2.0s p+v | 123.485 | 8.37363 | NaN | NaN | NaN | NaN |
| CKF-OutSmooth 3.0s p+v | 123.489 | 8.78607 | NaN | NaN | NaN | NaN |
| CKF-OutSmooth 0.8s pos | 123.439 | 8.06989 | NaN | NaN | NaN | NaN |
| CKF-OutSmooth 1.2s pos | 123.458 | 8.06989 | NaN | NaN | NaN | NaN |
| CKF-OutSmooth 2.0s pos | 123.485 | 8.06989 | NaN | NaN | NaN | NaN |
