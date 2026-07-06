# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:21:17
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_rocrckf_credgate_mean_shift_range_r50.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_rocrckf_credgate_mean_shift_range_r50.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 189.303 | 9.78484 | 50.9583 | 7.84836 |
| Huber-CKF-15D | ok | 20 | 188.583 | 9.64324 | 47.6099 | 8.66361 |
| RCKF-RFOC-15D | ok | 20 | 193.821 | 8.85643 | 51.8292 | 7.54687 |
| ROCRCKF-credGate-15D | ok | 20 | 186.863 | 8.75933 | 42.0955 | 10.0493 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 155.786 | 8.99461 | 51.3539 | 8.97796 | 54.2989 | 10.4731 |
| Huber-CKF-15D | 155.432 | 8.95863 | 45.2278 | 8.83579 | 50.768 | 10.2131 |
| RCKF-RFOC-15D | 155.077 | 8.12766 | 90.4012 | 8.4349 | 70.9396 | 9.09639 |
| ROCRCKF-credGate-15D | 152.934 | 8.687 | 35.8849 | 7.85638 | 44.2366 | 8.49733 |
