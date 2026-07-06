# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:50:27
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 333]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_rf_oc_switch_mean_shift_r50_d333.png`

![src retained filter RMSE](src_retained_filter_rmse_all_rf_oc_switch_mean_shift_r50_d333.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-core RF0 OC0 | ok | 20 | 248.441 | 15.4492 | 41.5896 | 9.05558 |
| CKF-core RF1 OC0 | ok | 20 | 248.441 | 15.4492 | 41.5896 | 9.05558 |
| CKF-core RF0 OC1 | ok | 20 | 227.454 | 15.3657 | 38.3389 | 10.2552 |
| CKF-core RF1 OC1 | ok | 20 | 227.454 | 15.3657 | 38.3389 | 10.2552 |
| ROCRCKF-credGate RF0 OC0 | ok | 20 | 193.618 | 15.2846 | 38.1795 | 10.7338 |
| ROCRCKF-credGate RF1 OC0 | ok | 20 | 193.618 | 15.2846 | 38.1795 | 10.7338 |
| ROCRCKF-credGate RF0 OC1 | ok | 20 | 193.618 | 15.2846 | 38.1795 | 10.7338 |
| ROCRCKF-credGate RF1 OC1 | ok | 20 | 193.618 | 15.2846 | 38.1795 | 10.7338 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-core RF0 OC0 | 185.819 | 11.4834 | 197.933 | 12.216 | 219.649 | 21.6559 |
| CKF-core RF1 OC0 | 185.819 | 11.4834 | 197.933 | 12.216 | 219.649 | 21.6559 |
| CKF-core RF0 OC1 | 167.368 | 11.6709 | 200.264 | 11.8842 | 148.057 | 21.4003 |
| CKF-core RF1 OC1 | 167.368 | 11.6709 | 200.264 | 11.8842 | 148.057 | 21.4003 |
| ROCRCKF-credGate RF0 OC0 | 157.11 | 13.7325 | 80.0753 | 16.1273 | 57.1691 | 16.0154 |
| ROCRCKF-credGate RF1 OC0 | 157.11 | 13.7325 | 80.0753 | 16.1273 | 57.1691 | 16.0154 |
| ROCRCKF-credGate RF0 OC1 | 157.11 | 13.7325 | 80.0753 | 16.1273 | 57.1691 | 16.0154 |
| ROCRCKF-credGate RF1 OC1 | 157.11 | 13.7325 | 80.0753 | 16.1273 | 57.1691 | 16.0154 |
