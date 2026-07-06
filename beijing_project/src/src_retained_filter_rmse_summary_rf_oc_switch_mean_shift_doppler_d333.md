# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:48:50
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[0; 333]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_rf_oc_switch_mean_shift_doppler_d333.png`

![src retained filter RMSE](src_retained_filter_rmse_all_rf_oc_switch_mean_shift_doppler_d333.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-core RF0 OC0 | ok | 20 | 230.484 | 13.971 | 48.2305 | 9.50088 |
| CKF-core RF1 OC0 | ok | 20 | 230.484 | 13.971 | 48.2305 | 9.50088 |
| CKF-core RF0 OC1 | ok | 20 | 208.428 | 14.3908 | 47.9643 | 10.8011 |
| CKF-core RF1 OC1 | ok | 20 | 208.428 | 14.3908 | 47.9643 | 10.8011 |
| ROCRCKF-credGate RF0 OC0 | ok | 20 | 193.999 | 14.6652 | 39.3948 | 10.9906 |
| ROCRCKF-credGate RF1 OC0 | ok | 20 | 193.999 | 14.6652 | 39.3948 | 10.9906 |
| ROCRCKF-credGate RF0 OC1 | ok | 20 | 193.999 | 14.6652 | 39.3948 | 10.9906 |
| ROCRCKF-credGate RF1 OC1 | ok | 20 | 193.999 | 14.6652 | 39.3948 | 10.9906 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-core RF0 OC0 | 176.053 | 10.4791 | 156.641 | 11.2713 | 186.499 | 19.3784 |
| CKF-core RF1 OC0 | 176.053 | 10.4791 | 156.641 | 11.2713 | 186.499 | 19.3784 |
| CKF-core RF0 OC1 | 162.519 | 11.5701 | 131.902 | 10.2489 | 115.473 | 19.8091 |
| CKF-core RF1 OC1 | 162.519 | 11.5701 | 131.902 | 10.2489 | 115.473 | 19.8091 |
| ROCRCKF-credGate RF0 OC0 | 158.283 | 13.7037 | 77.37 | 15.1389 | 58.9369 | 14.768 |
| ROCRCKF-credGate RF1 OC0 | 158.283 | 13.7037 | 77.37 | 15.1389 | 58.9369 | 14.768 |
| ROCRCKF-credGate RF0 OC1 | 158.283 | 13.7037 | 77.37 | 15.1389 | 58.9369 | 14.768 |
| ROCRCKF-credGate RF1 OC1 | 158.283 | 13.7037 | 77.37 | 15.1389 | 58.9369 | 14.768 |
