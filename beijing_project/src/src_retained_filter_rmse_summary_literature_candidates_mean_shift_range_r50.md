# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-17 02:23:47
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_literature_candidates_mean_shift_range_r50.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_literature_candidates_mean_shift_range_r50.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 189.303 | 9.78484 | 50.9583 | 7.84836 |
| Huber-CKF-15D | ok | 20 | 188.583 | 9.64324 | 47.6099 | 8.66361 |
| StudentT-CKF-15D | ok | 20 | 187.804 | 9.51595 | 45.9971 | 9.10487 |
| MDScale-CKF-15D | ok | 20 | 188.088 | 9.69286 | 48.6968 | 9.14111 |
| BetaBernoulli-CKF-15D | ok | 20 | 188.196 | 9.2235 | 50.4017 | 10.0429 |
| MCC-CKF-15D | ok | 20 | 187.859 | 9.2719 | 45.6615 | 9.31835 |
| MCC-RFOC-CKF-15D | ok | 20 | 191.912 | 8.81466 | 48.2653 | 8.64807 |
| VRF-Switch-CKF-15D | ok | 20 | 186.862 | 9.09663 | 46.6767 | 9.91539 |
| ROCRCKF-credGate-15D | ok | 20 | 186.863 | 8.75933 | 42.0955 | 10.0493 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 155.786 | 8.99461 | 51.3539 | 8.97796 | 54.2989 | 10.4731 |
| Huber-CKF-15D | 155.432 | 8.95863 | 45.2278 | 8.83579 | 50.768 | 10.2131 |
| StudentT-CKF-15D | 155.14 | 8.94138 | 37.5844 | 8.80712 | 45.7005 | 9.86243 |
| MDScale-CKF-15D | 155.303 | 8.96731 | 40.474 | 9.09145 | 47.5636 | 10.2009 |
| BetaBernoulli-CKF-15D | 153.925 | 8.53212 | 48.7592 | 9.01296 | 46.4015 | 9.53653 |
| MCC-CKF-15D | 155.04 | 8.78481 | 38.6252 | 8.3672 | 46.6206 | 9.64777 |
| MCC-RFOC-CKF-15D | 154.624 | 8.24663 | 77.1857 | 8.10218 | 66.8886 | 9.09437 |
| VRF-Switch-CKF-15D | 153.063 | 8.86159 | 36.4892 | 8.40213 | 43.321 | 8.94437 |
| ROCRCKF-credGate-15D | 152.934 | 8.687 | 35.8849 | 7.85638 | 44.2366 | 8.49733 |
