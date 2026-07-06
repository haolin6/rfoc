# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 00:49:43
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_huber_rfoc_c_sweep_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_huber_rfoc_c_sweep_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| Huber-RFOC-c0p8-15D | ok | 5 | 179.334 | 8.44874 | 46.303 | 9.01014 |
| Huber-RFOC-c1p0-15D | ok | 5 | 179.332 | 8.41573 | 45.87 | 8.86496 |
| Huber-RFOC-c1p2-15D | ok | 5 | 179.335 | 8.39079 | 45.5406 | 8.74856 |
| Huber-RFOC-c1p5-15D | ok | 5 | 179.337 | 8.36095 | 45.1578 | 8.61355 |
| Huber-RFOC-c2p0-15D | ok | 5 | 179.342 | 8.3257 | 44.7703 | 8.46676 |
| Huber-RFOC-c2p5-15D | ok | 5 | 179.345 | 8.3001 | 44.4776 | 8.37024 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| Huber-RFOC-c0p8-15D | 167.271 | 8.77507 | 37.5567 | 6.3875 | 46.3269 | 7.72845 |
| Huber-RFOC-c1p0-15D | 167.233 | 8.73921 | 37.7389 | 6.34541 | 46.4805 | 7.69472 |
| Huber-RFOC-c1p2-15D | 167.207 | 8.71219 | 37.9291 | 6.31766 | 46.6056 | 7.66557 |
| Huber-RFOC-c1p5-15D | 167.178 | 8.68206 | 38.1295 | 6.28421 | 46.7306 | 7.62634 |
| Huber-RFOC-c2p0-15D | 167.153 | 8.65177 | 38.3379 | 6.24472 | 46.8549 | 7.57024 |
| Huber-RFOC-c2p5-15D | 167.142 | 8.63113 | 38.472 | 6.22619 | 46.9071 | 7.51907 |
