# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-17 02:25:23
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[0; 333]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_literature_candidates_mean_shift_doppler_d333.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_literature_candidates_mean_shift_doppler_d333.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 230.484 | 13.971 | 48.2305 | 9.50088 |
| Huber-CKF-15D | ok | 20 | 211.863 | 13.989 | 59.6397 | 10.7612 |
| StudentT-CKF-15D | ok | 20 | 203.317 | 14.2239 | 59.805 | 10.9402 |
| MDScale-CKF-15D | ok | 20 | 203.721 | 14.111 | 63.4354 | 11.41 |
| BetaBernoulli-CKF-15D | ok | 20 | 191.948 | 12.9434 | 57.6308 | 11.0473 |
| MCC-CKF-15D | ok | 20 | 199.71 | 14.4666 | 58.2182 | 11.3463 |
| MCC-RFOC-CKF-15D | ok | 20 | 200.22 | 14.7712 | 62.173 | 11.7093 |
| VRF-Switch-CKF-15D | ok | 20 | 192.208 | 14.6726 | 53.4277 | 11.4189 |
| ROCRCKF-credGate-15D | ok | 20 | 193.999 | 14.6652 | 39.3948 | 10.9906 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 176.053 | 10.4791 | 156.641 | 11.2713 | 186.499 | 19.3784 |
| Huber-CKF-15D | 165.397 | 12.0913 | 118.885 | 9.58047 | 142.402 | 18.5067 |
| StudentT-CKF-15D | 162.389 | 13.679 | 93.83 | 8.87819 | 116.074 | 17.4077 |
| MDScale-CKF-15D | 162.343 | 12.7869 | 94.1153 | 9.71391 | 119.504 | 17.9259 |
| BetaBernoulli-CKF-15D | 158.818 | 13.1285 | 56.1074 | 11.7864 | 59.2009 | 12.3811 |
| MCC-CKF-15D | 161.29 | 14.1024 | 80.4813 | 9.80783 | 104.006 | 17.0875 |
| MCC-RFOC-CKF-15D | 160.027 | 12.7909 | 94.3686 | 10.3009 | 100.979 | 19.5126 |
| VRF-Switch-CKF-15D | 158.022 | 14.0114 | 48.3024 | 12.1936 | 70.9043 | 16.4859 |
| ROCRCKF-credGate-15D | 158.283 | 13.7037 | 77.37 | 15.1389 | 58.9369 | 14.768 |
