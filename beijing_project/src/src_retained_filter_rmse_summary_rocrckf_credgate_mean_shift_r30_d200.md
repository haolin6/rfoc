# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:20:14
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[30; 200]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_rocrckf_credgate_mean_shift_r30_d200.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_rocrckf_credgate_mean_shift_r30_d200.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 210.482 | 12.0951 | 43.2271 | 8.69344 |
| Huber-CKF-15D | ok | 20 | 203.477 | 12.2587 | 45.8589 | 9.67413 |
| RCKF-RFOC-15D | ok | 20 | 203.164 | 12.0091 | 40.0033 | 9.19184 |
| ROCRCKF-credGate-15D | ok | 20 | 191.299 | 13.8107 | 36.8927 | 10.4617 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 165.752 | 9.95606 | 118.142 | 9.30447 | 135.735 | 15.9184 |
| Huber-CKF-15D | 162.071 | 10.6314 | 99.6879 | 9.1627 | 115.827 | 15.6593 |
| RCKF-RFOC-15D | 159.206 | 10.0802 | 121.038 | 8.98846 | 102.248 | 15.661 |
| ROCRCKF-credGate-15D | 156.546 | 12.122 | 61.9882 | 13.8546 | 56.585 | 15.332 |
