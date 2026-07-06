# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-22 15:38:06
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[1000; 4500]`。
- SAR更新帧分段数量：clean=39, outlier=6, recovery=15。
- 图像：`src_retained_filter_rmse_all_wrongmatch_groupC_both_2u_mc20.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_wrongmatch_groupC_both_2u_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 1581.85 | 65.9955 | 732.666 | 15.9972 |
| Huber-CKF-15D | ok | 20 | 396.982 | 29.2676 | 83.163 | 9.49241 |
| Huber-RFOC-CKF-15D | ok | 20 | 455.894 | 33.2225 | 105.567 | 13.0274 |
| BlockHuber-RFOC-15D | ok | 20 | 527.387 | 84.0169 | 224.991 | 28.533 |
| RCKF-RFOC-15D | ok | 20 | 1376.85 | 58.4703 | 589.233 | 17.5315 |
| ROCRCKF-credGate-15D | ok | 20 | 187.382 | 9.49998 | 42.7627 | 10.1912 |
| CI-Huber-RFOC-Fusion-15D | ok | 20 | 824.946 | 34.0099 | 83.163 | 9.49241 |
| PosCI-CKF-Huber-15D | ok | 20 | 1359.06 | 65.9955 | 732.666 | 15.9972 |
| PosCI-CKF-RFOC-15D | ok | 20 | 1581.84 | 65.9955 | 732.666 | 15.9972 |
| PosCI-Huber-RFOC-CKFVel-15D | ok | 20 | 918.435 | 65.9955 | 83.163 | 15.9972 |
| PosCI-Huber-RFOC-RFOCVel-15D | ok | 20 | 918.435 | 58.4703 | 83.163 | 17.5315 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1273.16 | 39.8605 | 1949.91 | 111.988 | 2023.26 | 86.3516 |
| Huber-CKF-15D | 254.365 | 23.5318 | 558.609 | 28.8151 | 498.07 | 37.717 |
| Huber-RFOC-CKF-15D | 202.47 | 22.9954 | 899.9 | 44.4274 | 564.539 | 44.405 |
| BlockHuber-RFOC-15D | 322.926 | 42.5219 | 882.596 | 174.057 | 632.847 | 101.294 |
| RCKF-RFOC-15D | 941.04 | 35.3213 | 2306.56 | 121.135 | 1730.67 | 64.0296 |
| ROCRCKF-credGate-15D | 136.652 | 9.26599 | 33.4268 | 8.54999 | 42.2539 | 9.06878 |
| CI-Huber-RFOC-Fusion-15D | 622.496 | 23.2513 | 868.495 | 43.6431 | 1130.65 | 48.3983 |
| PosCI-CKF-Huber-15D | 1084.4 | 39.8605 | 1772.56 | 111.988 | 1734.55 | 86.3516 |
| PosCI-CKF-RFOC-15D | 1273.16 | 39.8605 | 1949.91 | 111.988 | 2023.26 | 86.3516 |
| PosCI-Huber-RFOC-CKFVel-15D | 600.444 | 39.8605 | 1213.39 | 111.988 | 1306.94 | 86.3516 |
| PosCI-Huber-RFOC-RFOCVel-15D | 600.444 | 35.3213 | 1213.39 | 121.135 | 1306.94 | 64.0296 |
