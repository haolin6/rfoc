# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:45:33
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_rf_oc_switch_variance_sigma3.png`

![src retained filter RMSE](src_retained_filter_rmse_all_rf_oc_switch_variance_sigma3.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-core RF0 OC0 | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| CKF-core RF1 OC0 | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| CKF-core RF0 OC1 | ok | 20 | 187.649 | 7.94735 | 42.0418 | 7.94444 |
| CKF-core RF1 OC1 | ok | 20 | 187.649 | 7.94735 | 42.0418 | 7.94444 |
| ROCRCKF-credGate RF0 OC0 | ok | 20 | 187.736 | 8.57096 | 34.3962 | 10.0763 |
| ROCRCKF-credGate RF1 OC0 | ok | 20 | 187.736 | 8.57096 | 34.3962 | 10.0763 |
| ROCRCKF-credGate RF0 OC1 | ok | 20 | 187.736 | 8.57096 | 34.3962 | 10.0763 |
| ROCRCKF-credGate RF1 OC1 | ok | 20 | 187.736 | 8.57096 | 34.3962 | 10.0763 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-core RF0 OC0 | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| CKF-core RF1 OC0 | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| CKF-core RF0 OC1 | 153.908 | 8.12437 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| CKF-core RF1 OC1 | 153.908 | 8.12437 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| ROCRCKF-credGate RF0 OC0 | 153.061 | 8.60047 | 45.284 | 7.67829 | 47.9371 | 8.15285 |
| ROCRCKF-credGate RF1 OC0 | 153.061 | 8.60047 | 45.284 | 7.67829 | 47.9371 | 8.15285 |
| ROCRCKF-credGate RF0 OC1 | 153.061 | 8.60047 | 45.284 | 7.67829 | 47.9371 | 8.15285 |
| ROCRCKF-credGate RF1 OC1 | 153.061 | 8.60047 | 45.284 | 7.67829 | 47.9371 | 8.15285 |
