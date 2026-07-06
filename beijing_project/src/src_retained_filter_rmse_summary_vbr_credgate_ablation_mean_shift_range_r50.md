# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-14 16:46:31
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_vbr_credgate_ablation_mean_shift_range_r50.png`

![src retained filter RMSE](src_retained_filter_rmse_all_vbr_credgate_ablation_mean_shift_range_r50.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF nominal | ok | 20 | 189.303 | 9.78484 | 50.9583 | 7.84836 |
| VB-R scalar noGate | ok | 20 | 192.81 | 11.8845 | 55.1615 | 9.87979 |
| VB-R diag noGate | ok | 20 | 192.323 | 11.6063 | 55.8643 | 10.0024 |
| credGate scalar global | ok | 20 | 187.206 | 9.32357 | 49.2408 | 9.94599 |
| credGate diag global | ok | 20 | 187.178 | 9.08097 | 48.1663 | 10.0067 |
| credGate diag channel | ok | 20 | 186.863 | 8.75933 | 42.0955 | 10.0493 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 155.786 | 8.99461 | 51.3539 | 8.97796 | 54.2989 | 10.4731 |
| VB-R scalar noGate | 157.119 | 11.5136 | 54.6209 | 10.9852 | 79.1188 | 11.8889 |
| VB-R diag noGate | 155.679 | 11.1677 | 52.1928 | 10.312 | 82.5525 | 12.0574 |
| credGate scalar global | 153.311 | 8.88638 | 40.7354 | 8.90283 | 43.497 | 9.30752 |
| credGate diag global | 153.225 | 8.8134 | 39.3565 | 8.51335 | 45.0537 | 8.88048 |
| credGate diag channel | 152.934 | 8.687 | 35.8849 | 7.85638 | 44.2366 | 8.49733 |
