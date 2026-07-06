# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-25 15:44:01
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[200; 4500]`。
- SAR更新帧分段数量：clean=39, outlier=6, recovery=15。
- 图像：`src_retained_filter_rmse_all_wrongmatch_gate_groupA_doppler_2u_mc20.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_wrongmatch_gate_groupA_doppler_2u_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 729.497 | 58.5182 | 121.895 | 26.6391 |
| CKF-3SigmaSkip-15D | ok | 20 | 220.59 | 11.2931 | 244.483 | 16.1226 |
| Huber-CKF-15D | ok | 20 | 317.621 | 24.7761 | 40.5972 | 10.4945 |
| Huber-RFOC-CKF-15D | ok | 20 | 324.362 | 30.6637 | 35.5379 | 14.775 |
| ROCRCKF-credGate-15D | ok | 20 | 187.353 | 9.10582 | 41.5708 | 10.2905 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 497.195 | 29.2156 | 1249.96 | 109.547 | 857.466 | 75.7344 |
| CKF-3SigmaSkip-15D | 184.917 | 11.2375 | 101.798 | 10.3222 | 118.218 | 11.2676 |
| Huber-CKF-15D | 213.583 | 18.846 | 392.334 | 27.8644 | 359.383 | 32.3969 |
| Huber-RFOC-CKF-15D | 191.504 | 21.8277 | 518.414 | 39.7917 | 351.396 | 40.5936 |
| ROCRCKF-credGate-15D | 136.559 | 8.96494 | 30.9925 | 7.95129 | 42.3191 | 8.54391 |
