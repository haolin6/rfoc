# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 10:44:11
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_block_huber_rfoc_cscan_oracle9r_sigma3_mc20.png`

![src retained filter RMSE](src_retained_filter_rmse_all_block_huber_rfoc_cscan_oracle9r_sigma3_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| Huber-CKF-15D | ok | 20 | 187.777 | 8.24657 | 41.206 | 9.08363 |
| RCKF-RFOC-15D | ok | 20 | 187.649 | 7.94735 | 42.0418 | 7.94444 |
| BlockHuber-RFOC c0.8 | ok | 20 | 187.353 | 8.02443 | 41.6651 | 8.45068 |
| BlockHuber-RFOC c1.0 | ok | 20 | 187.412 | 7.99281 | 41.5937 | 8.35765 |
| BlockHuber-RFOC c1.2 | ok | 20 | 187.464 | 7.97381 | 41.6216 | 8.26942 |
| BlockHuber-RFOC c1.5 | ok | 20 | 187.522 | 7.95853 | 41.7102 | 8.16354 |
| Oracle CKF known 3sigma window 9R | ok | 20 | 187.832 | 8.37506 | 42.1842 | 8.39334 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-CKF-15D | 154.752 | 8.22327 | 37.2688 | 7.12024 | 46.498 | 7.98748 |
| RCKF-RFOC-15D | 153.908 | 8.12437 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| BlockHuber-RFOC c0.8 | 153.763 | 8.26796 | 38.0594 | 6.41058 | 44.9711 | 7.52141 |
| BlockHuber-RFOC c1.0 | 153.752 | 8.23783 | 38.3619 | 6.43054 | 45.9088 | 7.43826 |
| BlockHuber-RFOC c1.2 | 153.761 | 8.21278 | 38.6867 | 6.45229 | 46.5332 | 7.39525 |
| BlockHuber-RFOC c1.5 | 153.787 | 8.18426 | 39.0749 | 6.47963 | 47.0967 | 7.37069 |
| Oracle CKF known 3sigma window 9R | 154.897 | 8.16826 | 38.2574 | 7.52852 | 45.2103 | 8.20772 |
