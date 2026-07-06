# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 10:35:15
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_three_rigorous_candidates_sigma3_mc5.png`

![src retained filter RMSE](src_retained_filter_rmse_all_three_rigorous_candidates_sigma3_mc5.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| Huber-CKF-15D | ok | 5 | 180.33 | 8.66018 | 44.5167 | 9.48103 |
| BlockHuber-RFOC-15D | ok | 5 | 179.184 | 8.27439 | 44.1441 | 8.37004 |
| RCKF-RFOC-15D | ok | 5 | 179.329 | 8.25216 | 44.0656 | 8.18192 |
| ROCRCKF-credGate-15D | ok | 5 | 180.198 | 9.03679 | 39.6815 | 10.4189 |
| HuberPos-RFOCVel-Fusion-15D | ok | 5 | 180.33 | 8.25216 | 44.5167 | 8.18192 |
| CI-Huber-RFOC-Fusion-15D | ok | 5 | 180.045 | 8.65607 | 44.5167 | 9.48103 |
| Federated-Huber-RFOC-Fusion-15D | ok | 5 | 179.739 | 8.52387 | 45.09 | 8.93338 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| Huber-CKF-15D | 168.899 | 8.76253 | 38.8567 | 6.90744 | 48.6956 | 8.24176 |
| BlockHuber-RFOC-15D | 166.969 | 8.65187 | 37.9236 | 6.14922 | 46.0329 | 7.41059 |
| RCKF-RFOC-15D | 167.121 | 8.59308 | 38.551 | 6.2011 | 46.8035 | 7.41522 |
| ROCRCKF-credGate-15D | 167.582 | 9.35897 | 43.6292 | 7.13252 | 50.2541 | 8.36202 |
| HuberPos-RFOCVel-Fusion-15D | 168.899 | 8.59308 | 38.8567 | 6.2011 | 48.6956 | 7.41522 |
| CI-Huber-RFOC-Fusion-15D | 168.29 | 8.75676 | 38.8567 | 6.90744 | 48.6956 | 8.24176 |
| Federated-Huber-RFOC-Fusion-15D | 167.966 | 8.71689 | 37.8213 | 6.67767 | 47.2022 | 7.95447 |
