# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 00:51:39
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_huber_rfoc_c_sweep_sigma3_mc20.png`

![src retained filter RMSE](src_retained_filter_rmse_all_huber_rfoc_c_sweep_sigma3_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| Huber-RFOC-c0p8-15D | ok | 20 | 187.625 | 8.13625 | 43.3176 | 8.71055 |
| Huber-RFOC-c1p5-15D | ok | 20 | 187.613 | 8.02164 | 42.436 | 8.31631 |
| Huber-RFOC-c2p5-15D | ok | 20 | 187.632 | 7.96889 | 42.1429 | 8.08959 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-RFOC-c0p8-15D | 154.017 | 8.30237 | 38.99 | 6.7735 | 47.2811 | 7.63728 |
| Huber-RFOC-c1p5-15D | 153.937 | 8.19829 | 39.3215 | 6.62938 | 47.49 | 7.49905 |
| Huber-RFOC-c2p5-15D | 153.92 | 8.15113 | 39.6742 | 6.57235 | 47.6626 | 7.42144 |
