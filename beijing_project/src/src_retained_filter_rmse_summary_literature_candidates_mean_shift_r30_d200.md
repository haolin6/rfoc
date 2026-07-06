# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-17 02:22:12
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[30; 200]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_literature_candidates_mean_shift_r30_d200.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_literature_candidates_mean_shift_r30_d200.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 210.482 | 12.0951 | 43.2271 | 8.69344 |
| Huber-CKF-15D | ok | 20 | 203.477 | 12.2587 | 45.8589 | 9.67413 |
| StudentT-CKF-15D | ok | 20 | 197.881 | 12.617 | 46.8359 | 10.061 |
| MDScale-CKF-15D | ok | 20 | 197.875 | 11.9948 | 47.3544 | 10.1268 |
| BetaBernoulli-CKF-15D | ok | 20 | 187.868 | 10.3034 | 50.1528 | 10.3728 |
| MCC-CKF-15D | ok | 20 | 197.322 | 12.4886 | 45.261 | 10.2977 |
| MCC-RFOC-CKF-15D | ok | 20 | 198.983 | 12.2689 | 43.8004 | 10.2942 |
| VRF-Switch-CKF-15D | ok | 20 | 190.536 | 12.6332 | 46.3346 | 10.6213 |
| ROCRCKF-credGate-15D | ok | 20 | 191.299 | 13.8107 | 36.8927 | 10.4617 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 165.752 | 9.95606 | 118.142 | 9.30447 | 135.735 | 15.9184 |
| Huber-CKF-15D | 162.071 | 10.6314 | 99.6879 | 9.1627 | 115.827 | 15.6593 |
| StudentT-CKF-15D | 159.88 | 11.8341 | 79.6636 | 9.10149 | 96.8215 | 15.1403 |
| MDScale-CKF-15D | 159.493 | 10.4522 | 82.2811 | 9.16335 | 96.8374 | 15.1699 |
| BetaBernoulli-CKF-15D | 154.112 | 9.46549 | 41.4483 | 9.25608 | 47.3365 | 11.4782 |
| MCC-CKF-15D | 159.708 | 11.0118 | 78.1692 | 9.92037 | 95.0511 | 15.43 |
| MCC-RFOC-CKF-15D | 157.727 | 10.4545 | 103.783 | 9.57389 | 92.5185 | 15.6736 |
| VRF-Switch-CKF-15D | 155.423 | 11.4585 | 46.6428 | 10.8448 | 69.7764 | 14.7045 |
| ROCRCKF-credGate-15D | 156.546 | 12.122 | 61.9882 | 13.8546 | 56.585 | 15.332 |
