# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 00:34:54
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[50; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_oracle_known3sigmaR_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_oracle_known3sigmaR_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| CKF-known3sigmaR-15D | ok | 5 | 180.291 | 8.6661 | 44.5694 | 8.7992 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| CKF-known3sigmaR-15D | 169.045 | 8.64602 | 38.5062 | 7.15984 | 47.0791 | 8.29266 |
