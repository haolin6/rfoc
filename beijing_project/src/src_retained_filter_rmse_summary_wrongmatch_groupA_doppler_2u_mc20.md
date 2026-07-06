# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-22 15:25:34
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[200; 4500]`。
- SAR更新帧分段数量：clean=39, outlier=6, recovery=15。
- 图像：`src_retained_filter_rmse_all_wrongmatch_groupA_doppler_2u_mc20.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_wrongmatch_groupA_doppler_2u_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 729.497 | 58.5182 | 121.895 | 26.6391 |
| Huber-CKF-15D | ok | 20 | 317.621 | 24.7761 | 40.5972 | 10.4945 |
| Huber-RFOC-CKF-15D | ok | 20 | 324.362 | 30.6637 | 35.5379 | 14.775 |
| BlockHuber-RFOC-15D | ok | 20 | 497.555 | 77.9487 | 285.521 | 31.6737 |
| RCKF-RFOC-15D | ok | 20 | 532.198 | 57.6422 | 106.543 | 35.8047 |
| ROCRCKF-credGate-15D | ok | 20 | 187.353 | 9.10582 | 41.5708 | 10.2905 |
| CI-Huber-RFOC-Fusion-15D | ok | 20 | 299.129 | 27.8165 | 40.5972 | 10.4945 |
| PosCI-CKF-Huber-15D | ok | 20 | 659.458 | 58.5182 | 121.895 | 26.6391 |
| PosCI-CKF-RFOC-15D | ok | 20 | 729.487 | 58.5182 | 121.895 | 26.6391 |
| PosCI-Huber-RFOC-CKFVel-15D | ok | 20 | 337.611 | 58.5182 | 40.5972 | 26.6391 |
| PosCI-Huber-RFOC-RFOCVel-15D | ok | 20 | 337.611 | 57.6422 | 40.5972 | 35.8047 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 497.195 | 29.2156 | 1249.96 | 109.547 | 857.466 | 75.7344 |
| Huber-CKF-15D | 213.583 | 18.846 | 392.334 | 27.8644 | 359.383 | 32.3969 |
| Huber-RFOC-CKF-15D | 191.504 | 21.8277 | 518.414 | 39.7917 | 351.396 | 40.5936 |
| BlockHuber-RFOC-15D | 467.567 | 42.338 | 463.065 | 155.636 | 465.79 | 92.9931 |
| RCKF-RFOC-15D | 275.188 | 27.8643 | 1315.43 | 119.098 | 358.992 | 67.8713 |
| ROCRCKF-credGate-15D | 136.559 | 8.96494 | 30.9925 | 7.95129 | 42.3191 | 8.54391 |
| CI-Huber-RFOC-Fusion-15D | 162.444 | 19.5266 | 523.557 | 43.3258 | 288.408 | 34.2056 |
| PosCI-CKF-Huber-15D | 432.984 | 29.2156 | 1035.17 | 109.547 | 857.466 | 75.7344 |
| PosCI-CKF-RFOC-15D | 497.171 | 29.2156 | 1249.96 | 109.547 | 857.466 | 75.7344 |
| PosCI-Huber-RFOC-CKFVel-15D | 174.536 | 29.2156 | 665.72 | 109.547 | 320.184 | 75.7344 |
| PosCI-Huber-RFOC-RFOCVel-15D | 174.536 | 27.8643 | 665.72 | 119.098 | 320.184 | 67.8713 |
