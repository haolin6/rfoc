# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-14 16:44:00
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_vbr_credgate_ablation_variance_sigma3.png`

![src retained filter RMSE](src_retained_filter_rmse_all_vbr_credgate_ablation_variance_sigma3.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF nominal | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| VB-R scalar noGate | ok | 20 | 191.65 | 10.3602 | 48.9915 | 10.4988 |
| VB-R diag noGate | ok | 20 | 191.505 | 10.3252 | 47.334 | 10.4417 |
| credGate scalar global | ok | 20 | 187.445 | 8.46221 | 47.252 | 10.246 |
| credGate diag global | ok | 20 | 187.564 | 8.48785 | 44.7894 | 10.2164 |
| credGate diag channel | ok | 20 | 187.736 | 8.57096 | 34.3962 | 10.0763 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| VB-R scalar noGate | 154.642 | 10.6608 | 53.4716 | 8.57602 | 78.8272 | 9.74816 |
| VB-R diag noGate | 154.356 | 10.5955 | 53.7996 | 8.56734 | 78.2945 | 9.75146 |
| credGate scalar global | 153.224 | 8.57929 | 39.9789 | 7.24209 | 48.156 | 8.13222 |
| credGate diag global | 153.22 | 8.5796 | 41.0429 | 7.29961 | 48.8654 | 8.18666 |
| credGate diag channel | 153.061 | 8.60047 | 45.284 | 7.67829 | 47.9371 | 8.15285 |
