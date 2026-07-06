# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 11:24:00
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_posci_huber_rfoc_ablation_sigma3_mc20.png`

![src retained filter RMSE](src_retained_filter_rmse_all_posci_huber_rfoc_ablation_sigma3_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| Huber-CKF-15D | ok | 20 | 187.777 | 8.24657 | 41.206 | 9.08363 |
| RCKF-RFOC-15D | ok | 20 | 187.649 | 7.94735 | 42.0418 | 7.94444 |
| Huber-RFOC-CKF-15D | ok | 20 | 187.613 | 8.02164 | 42.436 | 8.31631 |
| PosCI-CKF-Huber-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| PosCI-CKF-RFOC-15D | ok | 20 | 187.784 | 8.12027 | 42.1312 | 8.16432 |
| PosCI-Huber-RFOC-CKFVel-15D | ok | 20 | 187.737 | 8.12027 | 41.206 | 8.16432 |
| PosCI-Huber-RFOC-RFOCVel-15D | ok | 20 | 187.737 | 7.94735 | 41.206 | 7.94444 |
| CI-Huber-RFOC-Fusion-15D | ok | 20 | 187.735 | 8.24488 | 41.206 | 9.08363 |
| BlockHuber-RFOC c1.0 | ok | 20 | 187.412 | 7.99281 | 41.5937 | 8.35765 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-CKF-15D | 154.752 | 8.22327 | 37.2688 | 7.12024 | 46.498 | 7.98748 |
| RCKF-RFOC-15D | 153.908 | 8.12437 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| Huber-RFOC-CKF-15D | 153.937 | 8.19829 | 39.3215 | 6.62938 | 47.49 | 7.49905 |
| PosCI-CKF-Huber-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| PosCI-CKF-RFOC-15D | 154.689 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| PosCI-Huber-RFOC-CKFVel-15D | 154.651 | 8.09575 | 37.2688 | 6.96134 | 46.498 | 7.82751 |
| PosCI-Huber-RFOC-RFOCVel-15D | 154.651 | 8.12437 | 37.2688 | 6.55978 | 46.498 | 7.39053 |
| CI-Huber-RFOC-Fusion-15D | 154.648 | 8.22079 | 37.2688 | 7.12024 | 46.498 | 7.98748 |
| BlockHuber-RFOC c1.0 | 153.752 | 8.23783 | 38.3619 | 6.43054 | 45.9088 | 7.43826 |
