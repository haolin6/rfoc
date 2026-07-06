# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 10:41:21
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_block_huber_rfoc_cscan_sigma3_mc5.png`

![src retained filter RMSE](src_retained_filter_rmse_all_block_huber_rfoc_cscan_sigma3_mc5.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| BlockHuber-RFOC c0.5 | ok | 5 | 178.843 | 8.41954 | 45.8673 | 8.74178 |
| BlockHuber-RFOC c0.8 | ok | 5 | 178.967 | 8.32556 | 44.7383 | 8.63257 |
| BlockHuber-RFOC c1.0 | ok | 5 | 179.039 | 8.29923 | 44.4393 | 8.54033 |
| BlockHuber-RFOC c1.2 | ok | 5 | 179.104 | 8.28454 | 44.2682 | 8.46248 |
| BlockHuber-RFOC c1.5 | ok | 5 | 179.184 | 8.27439 | 44.1441 | 8.37004 |
| BlockHuber-RFOC c2.0 | ok | 5 | 179.254 | 8.26229 | 44.1178 | 8.27901 |
| BlockHuber-RFOC c2.5 | ok | 5 | 179.288 | 8.25775 | 44.2043 | 8.23119 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| BlockHuber-RFOC c0.5 | 166.946 | 8.76958 | 36.3449 | 6.04903 | 41.3629 | 7.83079 |
| BlockHuber-RFOC c0.8 | 166.898 | 8.72442 | 36.62 | 6.05388 | 43.8523 | 7.53423 |
| BlockHuber-RFOC c1.0 | 166.905 | 8.69643 | 37.0337 | 6.08325 | 44.7502 | 7.46395 |
| BlockHuber-RFOC c1.2 | 166.928 | 8.6755 | 37.4368 | 6.11084 | 45.3838 | 7.42857 |
| BlockHuber-RFOC c1.5 | 166.969 | 8.65187 | 37.9236 | 6.14922 | 46.0329 | 7.41059 |
| BlockHuber-RFOC c2.0 | 167.03 | 8.62082 | 38.2685 | 6.18279 | 46.4675 | 7.40687 |
| BlockHuber-RFOC c2.5 | 167.064 | 8.6064 | 38.4428 | 6.19713 | 46.6504 | 7.4107 |
