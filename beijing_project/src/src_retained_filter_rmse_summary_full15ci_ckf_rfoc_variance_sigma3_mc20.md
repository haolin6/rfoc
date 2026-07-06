# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-28 04:34:34
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_full15ci_ckf_rfoc_variance_sigma3_mc20.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_full15ci_ckf_rfoc_variance_sigma3_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| Huber-CKF-15D | ok | 20 | 187.777 | 8.24657 | 41.206 | 9.08363 |
| RCKF-RFOC-15D | ok | 20 | 187.649 | 7.94735 | 42.0418 | 7.94444 |
| Full15D-CI-CKF-RFOC-15D | ok | 20 | 187.786 | 8.1186 | 42.1312 | 8.16432 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-CKF-15D | 154.752 | 8.22327 | 37.2688 | 7.12024 | 46.498 | 7.98748 |
| RCKF-RFOC-15D | 153.908 | 8.12437 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| Full15D-CI-CKF-RFOC-15D | 154.697 | 8.0934 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
