# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 00:41:52
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_studentt_rfoc_sigma3_mc20.png`

![src retained filter RMSE](src_retained_filter_rmse_all_studentt_rfoc_sigma3_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| Huber-CKF-15D | ok | 20 | 187.777 | 8.24657 | 41.206 | 9.08363 |
| StudentT-CKF-15D | ok | 20 | 187.805 | 8.48848 | 40.1957 | 9.41688 |
| StudentT-RFOC-CKF-15D | ok | 20 | 187.604 | 8.18148 | 42.9028 | 8.87255 |
| RCKF-RFOC-15D | ok | 20 | 187.649 | 7.94735 | 42.0418 | 7.94444 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-CKF-15D | 154.752 | 8.22327 | 37.2688 | 7.12024 | 46.498 | 7.98748 |
| StudentT-CKF-15D | 154.784 | 8.40549 | 37.6833 | 7.44319 | 45.8593 | 8.29782 |
| StudentT-RFOC-CKF-15D | 153.986 | 8.3323 | 38.9712 | 6.844 | 47.084 | 7.70651 |
| RCKF-RFOC-15D | 153.908 | 8.12437 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
