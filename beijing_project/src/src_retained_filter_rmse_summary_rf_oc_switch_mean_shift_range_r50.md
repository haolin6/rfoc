# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:47:12
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_rf_oc_switch_mean_shift_range_r50.png`

![src retained filter RMSE](src_retained_filter_rmse_all_rf_oc_switch_mean_shift_range_r50.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-core RF0 OC0 | ok | 20 | 189.303 | 9.78484 | 50.9583 | 7.84836 |
| CKF-core RF1 OC0 | ok | 20 | 189.303 | 9.78484 | 50.9583 | 7.84836 |
| CKF-core RF0 OC1 | ok | 20 | 193.821 | 8.85643 | 51.8292 | 7.54687 |
| CKF-core RF1 OC1 | ok | 20 | 193.821 | 8.85643 | 51.8292 | 7.54687 |
| ROCRCKF-credGate RF0 OC0 | ok | 20 | 186.863 | 8.75933 | 42.0955 | 10.0493 |
| ROCRCKF-credGate RF1 OC0 | ok | 20 | 186.863 | 8.75933 | 42.0955 | 10.0493 |
| ROCRCKF-credGate RF0 OC1 | ok | 20 | 186.863 | 8.75933 | 42.0955 | 10.0493 |
| ROCRCKF-credGate RF1 OC1 | ok | 20 | 186.863 | 8.75933 | 42.0955 | 10.0493 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-core RF0 OC0 | 155.786 | 8.99461 | 51.3539 | 8.97796 | 54.2989 | 10.4731 |
| CKF-core RF1 OC0 | 155.786 | 8.99461 | 51.3539 | 8.97796 | 54.2989 | 10.4731 |
| CKF-core RF0 OC1 | 155.077 | 8.12766 | 90.4012 | 8.4349 | 70.9396 | 9.09639 |
| CKF-core RF1 OC1 | 155.077 | 8.12766 | 90.4012 | 8.4349 | 70.9396 | 9.09639 |
| ROCRCKF-credGate RF0 OC0 | 152.934 | 8.687 | 35.8849 | 7.85638 | 44.2366 | 8.49733 |
| ROCRCKF-credGate RF1 OC0 | 152.934 | 8.687 | 35.8849 | 7.85638 | 44.2366 | 8.49733 |
| ROCRCKF-credGate RF0 OC1 | 152.934 | 8.687 | 35.8849 | 7.85638 | 44.2366 | 8.49733 |
| ROCRCKF-credGate RF1 OC1 | 152.934 | 8.687 | 35.8849 | 7.85638 | 44.2366 | 8.49733 |
