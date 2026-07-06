# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-28 04:38:53
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 333]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_full15ci_ckf_rfoc_mean_shift_r50_d333_mc20.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_full15ci_ckf_rfoc_mean_shift_r50_d333_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 248.441 | 15.4492 | 41.5896 | 9.05558 |
| Huber-CKF-15D | ok | 20 | 223.124 | 15.4958 | 49.893 | 10.2254 |
| RCKF-RFOC-15D | ok | 20 | 227.454 | 15.3657 | 38.3389 | 10.2552 |
| Full15D-CI-CKF-RFOC-15D | ok | 20 | 248.412 | 15.4483 | 41.5896 | 9.05558 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 185.819 | 11.4834 | 197.933 | 12.216 | 219.649 | 21.6559 |
| Huber-CKF-15D | 170.842 | 13.1582 | 151.16 | 10.952 | 167.852 | 20.6511 |
| RCKF-RFOC-15D | 167.368 | 11.6709 | 200.264 | 11.8842 | 148.057 | 21.4003 |
| Full15D-CI-CKF-RFOC-15D | 185.741 | 11.4818 | 197.933 | 12.216 | 219.649 | 21.6559 |
