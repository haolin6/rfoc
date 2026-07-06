# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 11:18:11
- MC 次数：2
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_posci_ablation_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_posci_ablation_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 2 | 145.541 | 8.27713 | 42.8348 | 9.0285 |
| PosCI-CKF-Huber-15D | ok | 2 | 145.541 | 8.27713 | 42.8348 | 9.0285 |
| PosCI-CKF-RFOC-15D | ok | 2 | 145.55 | 8.27713 | 42.8348 | 9.0285 |
| PosCI-Huber-RFOC-CKFVel-15D | ok | 2 | 145.376 | 8.27713 | 41.6194 | 9.0285 |
| PosCI-Huber-RFOC-RFOCVel-15D | ok | 2 | 145.376 | 8.33007 | 41.6194 | 8.71866 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 130.544 | 8.18732 | 37.1212 | 6.71007 | 42.3126 | 8.2466 |
| PosCI-CKF-Huber-15D | 130.544 | 8.18732 | 37.1212 | 6.71007 | 42.3126 | 8.2466 |
| PosCI-CKF-RFOC-15D | 130.555 | 8.18732 | 37.1212 | 6.71007 | 42.3126 | 8.2466 |
| PosCI-Huber-RFOC-CKFVel-15D | 130.473 | 8.18732 | 35.8206 | 6.71007 | 41.3571 | 8.2466 |
| PosCI-Huber-RFOC-RFOCVel-15D | 130.473 | 8.31795 | 35.8206 | 6.65903 | 41.3571 | 8.14904 |
