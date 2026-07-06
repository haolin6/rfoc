# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 00:55:02
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_huber_channel_sigma3_mc20.png`

![src retained filter RMSE](src_retained_filter_rmse_all_huber_channel_sigma3_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| HuberRange-CKF-15D | ok | 20 | 187.838 | 8.11615 | 42.5984 | 8.17704 |
| HuberRange-RFOC-CKF-15D | ok | 20 | 187.644 | 7.9475 | 42.1782 | 7.94864 |
| HuberDoppler-RFOC-CKF-15D | ok | 20 | 187.619 | 8.02159 | 42.2782 | 8.31122 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| HuberRange-CKF-15D | 154.809 | 8.09452 | 37.6892 | 6.95473 | 47.0441 | 7.82116 |
| HuberRange-RFOC-CKF-15D | 153.91 | 8.12572 | 39.8635 | 6.5572 | 47.7792 | 7.39075 |
| HuberDoppler-RFOC-CKF-15D | 153.935 | 8.19692 | 39.3975 | 6.63205 | 47.5277 | 7.49907 |
