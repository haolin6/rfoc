# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:19:11
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[0; 200]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_rocrckf_credgate_mean_shift_doppler_d200.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_rocrckf_credgate_mean_shift_doppler_d200.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 204.068 | 11.1796 | 45.3373 | 8.94881 |
| Huber-CKF-15D | ok | 20 | 198.857 | 11.3394 | 49.9443 | 10.0025 |
| RCKF-RFOC-15D | ok | 20 | 196.487 | 11.4377 | 43.415 | 9.53275 |
| ROCRCKF-credGate-15D | ok | 20 | 190.919 | 12.9341 | 38.7214 | 10.7477 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 162.054 | 9.39115 | 97.2877 | 8.51832 | 119.935 | 14.5202 |
| Huber-CKF-15D | 159.535 | 10.0493 | 82.032 | 8.24625 | 102.575 | 14.3096 |
| RCKF-RFOC-15D | 157.38 | 10.0425 | 86.2062 | 7.93054 | 87.081 | 14.6883 |
| ROCRCKF-credGate-15D | 156.638 | 11.963 | 54.9659 | 11.966 | 57.4109 | 14.172 |
