# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-22 15:31:39
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[1000; 300]`。
- SAR更新帧分段数量：clean=39, outlier=6, recovery=15。
- 图像：`src_retained_filter_rmse_all_wrongmatch_groupB_range_2u_mc20.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_wrongmatch_groupB_range_2u_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 425.325 | 26.1575 | 204.295 | 9.63423 |
| Huber-CKF-15D | ok | 20 | 255.013 | 16.492 | 97.971 | 8.42901 |
| Huber-RFOC-CKF-15D | ok | 20 | 328.924 | 16.3263 | 134.32 | 9.63328 |
| BlockHuber-RFOC-15D | ok | 20 | 396.246 | 20.7718 | 240.323 | 11.4141 |
| RCKF-RFOC-15D | ok | 20 | 528.801 | 19.3129 | 338.069 | 17.4956 |
| ROCRCKF-credGate-15D | ok | 20 | 186.925 | 9.05096 | 39.7114 | 10.038 |
| CI-Huber-RFOC-Fusion-15D | ok | 20 | 255.838 | 15.2982 | 97.971 | 8.42901 |
| PosCI-CKF-Huber-15D | ok | 20 | 425.325 | 26.1575 | 204.295 | 9.63423 |
| PosCI-CKF-RFOC-15D | ok | 20 | 425.308 | 26.1575 | 204.295 | 9.63423 |
| PosCI-Huber-RFOC-CKFVel-15D | ok | 20 | 254.983 | 26.1575 | 97.971 | 9.63423 |
| PosCI-Huber-RFOC-RFOCVel-15D | ok | 20 | 254.983 | 19.3129 | 97.971 | 17.4956 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 274.956 | 20.3231 | 686.762 | 28.8893 | 515.118 | 33.9009 |
| Huber-CKF-15D | 182.658 | 13.7758 | 270.624 | 15.6359 | 240.934 | 20.5142 |
| Huber-RFOC-CKF-15D | 165.357 | 10.6692 | 590.814 | 22.0919 | 374.673 | 22.5136 |
| BlockHuber-RFOC-15D | 275.23 | 9.27309 | 560.179 | 35.2491 | 474 | 29.5883 |
| RCKF-RFOC-15D | 235.88 | 11.3224 | 1277.87 | 36.8052 | 499.783 | 23.878 |
| ROCRCKF-credGate-15D | 135.925 | 8.82431 | 40.8154 | 9.04107 | 36.9949 | 8.35355 |
| CI-Huber-RFOC-Fusion-15D | 183.401 | 12.4683 | 270.624 | 15.6359 | 241.947 | 19.8197 |
| PosCI-CKF-Huber-15D | 274.956 | 20.3231 | 686.762 | 28.8893 | 515.118 | 33.9009 |
| PosCI-CKF-RFOC-15D | 274.913 | 20.3231 | 686.762 | 28.8893 | 515.118 | 33.9009 |
| PosCI-Huber-RFOC-CKFVel-15D | 182.592 | 20.3231 | 270.624 | 28.8893 | 240.934 | 33.9009 |
| PosCI-Huber-RFOC-RFOCVel-15D | 182.592 | 11.3224 | 270.624 | 36.8052 | 240.934 | 23.878 |
