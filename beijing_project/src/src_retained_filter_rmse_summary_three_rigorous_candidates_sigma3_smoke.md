# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 10:33:39
- MC 次数：2
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_three_rigorous_candidates_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_three_rigorous_candidates_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 2 | 145.541 | 8.27713 | 42.8348 | 9.0285 |
| BlockHuber-RFOC-15D | ok | 2 | 146.261 | 8.31376 | 44.7349 | 8.84227 |
| CI-Huber-RFOC-Fusion-15D | ok | 2 | 145.386 | 8.3698 | 41.6194 | 9.80516 |
| Federated-Huber-RFOC-Fusion-15D | ok | 2 | 145.652 | 8.35748 | 43.4377 | 9.32397 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 130.544 | 8.18732 | 37.1212 | 6.71007 | 42.3126 | 8.2466 |
| BlockHuber-RFOC-15D | 131.598 | 8.34421 | 36.7169 | 6.55344 | 45.5827 | 8.10953 |
| CI-Huber-RFOC-Fusion-15D | 130.496 | 8.29543 | 35.8206 | 6.82687 | 41.3571 | 8.34631 |
| Federated-Huber-RFOC-Fusion-15D | 130.919 | 8.29477 | 35.5666 | 6.79579 | 42.4104 | 8.2865 |
