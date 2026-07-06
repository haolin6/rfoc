# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-17 02:20:37
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[0; 200]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_literature_candidates_mean_shift_doppler_d200.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_literature_candidates_mean_shift_doppler_d200.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 204.068 | 11.1796 | 45.3373 | 8.94881 |
| Huber-CKF-15D | ok | 20 | 198.857 | 11.3394 | 49.9443 | 10.0025 |
| StudentT-CKF-15D | ok | 20 | 195.382 | 11.8123 | 50.8364 | 10.3436 |
| MDScale-CKF-15D | ok | 20 | 197.093 | 11.3311 | 54.4089 | 10.5727 |
| BetaBernoulli-CKF-15D | ok | 20 | 192.282 | 12.0708 | 57.3377 | 11.199 |
| MCC-CKF-15D | ok | 20 | 194.293 | 11.5157 | 50.5636 | 10.704 |
| MCC-RFOC-CKF-15D | ok | 20 | 193.991 | 11.6684 | 49.278 | 10.4711 |
| VRF-Switch-CKF-15D | ok | 20 | 191.297 | 11.8587 | 49.8986 | 10.8656 |
| ROCRCKF-credGate-15D | ok | 20 | 190.919 | 12.9341 | 38.7214 | 10.7477 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 162.054 | 9.39115 | 97.2877 | 8.51832 | 119.935 | 14.5202 |
| Huber-CKF-15D | 159.535 | 10.0493 | 82.032 | 8.24625 | 102.575 | 14.3096 |
| StudentT-CKF-15D | 158.649 | 11.2808 | 67.0864 | 8.24082 | 88.4793 | 13.9995 |
| MDScale-CKF-15D | 158.948 | 10.0755 | 75.4368 | 8.37984 | 96.0959 | 14.195 |
| BetaBernoulli-CKF-15D | 156.991 | 11.0981 | 56.1938 | 10.4874 | 74.0101 | 13.7622 |
| MCC-CKF-15D | 157.775 | 10.4222 | 64.2679 | 8.72224 | 84.8428 | 14.0803 |
| MCC-RFOC-CKF-15D | 156.587 | 10.3728 | 72.9149 | 8.47125 | 79.6123 | 14.6904 |
| VRF-Switch-CKF-15D | 155.474 | 10.9713 | 48.1678 | 9.27511 | 75.0595 | 14.0241 |
| ROCRCKF-credGate-15D | 156.638 | 11.963 | 54.9659 | 11.966 | 57.4109 | 14.172 |
