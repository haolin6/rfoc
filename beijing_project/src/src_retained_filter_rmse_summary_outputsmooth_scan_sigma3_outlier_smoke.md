# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 01:42:21
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_outputsmooth_scan_sigma3_outlier_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_outputsmooth_scan_sigma3_outlier_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| CKF-OutSmooth 0.4s p+v | ok | 5 | 180.369 | 8.50868 | 46.1393 | 9.02742 |
| CKF-OutSmooth 0.8s p+v | ok | 5 | 180.354 | 8.5196 | 46.5274 | 9.12853 |
| CKF-OutSmooth 1.2s p+v | ok | 5 | 180.345 | 8.557 | 46.6852 | 9.16811 |
| CKF-OutSmooth 2.0s p+v | ok | 5 | 180.327 | 8.74933 | 46.6027 | 9.14645 |
| CKF-OutSmooth 3.0s p+v | ok | 5 | 180.306 | 9.31267 | 46.1981 | 9.03295 |
| CKF-OutSmooth 0.8s pos | ok | 5 | 180.354 | 8.51023 | 46.5274 | 8.61949 |
| CKF-OutSmooth 1.2s pos | ok | 5 | 180.345 | 8.51023 | 46.6852 | 8.61949 |
| CKF-OutSmooth 2.0s pos | ok | 5 | 180.327 | 8.51023 | 46.6027 | 8.61949 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| CKF-OutSmooth 0.4s p+v | 169.248 | 8.84874 | 39.304 | 6.93903 | 49.7146 | 8.16476 |
| CKF-OutSmooth 0.8s p+v | 169.261 | 8.88438 | 39.3213 | 6.94502 | 49.7268 | 8.1692 |
| CKF-OutSmooth 1.2s p+v | 169.278 | 8.93165 | 39.3815 | 6.98334 | 49.76 | 8.1773 |
| CKF-OutSmooth 2.0s p+v | 169.29 | 9.02578 | 39.5942 | 6.93951 | 49.8547 | 8.18759 |
| CKF-OutSmooth 3.0s p+v | 169.289 | 9.23462 | 39.523 | 8.29062 | 49.8258 | 8.18228 |
| CKF-OutSmooth 0.8s pos | 169.261 | 8.62704 | 39.3213 | 6.77011 | 49.7268 | 7.98168 |
| CKF-OutSmooth 1.2s pos | 169.278 | 8.62704 | 39.3815 | 6.77011 | 49.76 | 7.98168 |
| CKF-OutSmooth 2.0s pos | 169.29 | 8.62704 | 39.5942 | 6.77011 | 49.8547 | 7.98168 |
