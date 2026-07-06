# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-14 16:47:57
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[0; 333]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_vbr_credgate_ablation_mean_shift_doppler_d333.png`

![src retained filter RMSE](src_retained_filter_rmse_all_vbr_credgate_ablation_mean_shift_doppler_d333.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF nominal | ok | 20 | 230.484 | 13.971 | 48.2305 | 9.50088 |
| VB-R scalar noGate | ok | 20 | 209.752 | 14.0179 | 66.2213 | 12.6621 |
| VB-R diag noGate | ok | 20 | 206.799 | 14.2389 | 62.4588 | 12.7528 |
| credGate scalar global | ok | 20 | 193.201 | 15.671 | 54.8818 | 11.6723 |
| credGate diag global | ok | 20 | 195.081 | 15.9408 | 45.3989 | 11.4174 |
| credGate diag channel | ok | 20 | 193.999 | 14.6652 | 39.3948 | 10.9906 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 176.053 | 10.4791 | 156.641 | 11.2713 | 186.499 | 19.3784 |
| VB-R scalar noGate | 162.308 | 13.7848 | 111.372 | 9.74209 | 143.523 | 15.9251 |
| VB-R diag noGate | 162.467 | 14.2639 | 100.33 | 10.3281 | 133.912 | 15.5232 |
| credGate scalar global | 158.34 | 14.475 | 66.7654 | 15.5561 | 62.0298 | 16.5521 |
| credGate diag global | 159.067 | 14.6867 | 81.8998 | 16.5846 | 61.1985 | 16.3406 |
| credGate diag channel | 158.283 | 13.7037 | 77.37 | 15.1389 | 58.9369 | 14.768 |
