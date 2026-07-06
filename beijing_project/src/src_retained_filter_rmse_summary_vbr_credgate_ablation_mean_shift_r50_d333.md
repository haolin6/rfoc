# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-14 16:49:22
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 333]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_vbr_credgate_ablation_mean_shift_r50_d333.png`

![src retained filter RMSE](src_retained_filter_rmse_all_vbr_credgate_ablation_mean_shift_r50_d333.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF nominal | ok | 20 | 248.441 | 15.4492 | 41.5896 | 9.05558 |
| VB-R scalar noGate | ok | 20 | 196.252 | 13.2746 | 52.7033 | 10.9655 |
| VB-R diag noGate | ok | 20 | 200.467 | 14.6583 | 55.4959 | 11.8792 |
| credGate scalar global | ok | 20 | 187.73 | 10.7543 | 47.6978 | 10.2749 |
| credGate diag global | ok | 20 | 190.535 | 13.925 | 44.3946 | 10.7227 |
| credGate diag channel | ok | 20 | 193.618 | 15.2846 | 38.1795 | 10.7338 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 185.819 | 11.4834 | 197.933 | 12.216 | 219.649 | 21.6559 |
| VB-R scalar noGate | 157.436 | 12.88 | 65.204 | 10.3114 | 100.738 | 14.7508 |
| VB-R diag noGate | 160.47 | 14.162 | 77.7172 | 11.5704 | 114.524 | 16.3969 |
| credGate scalar global | 153.585 | 9.79757 | 39.309 | 9.64337 | 49.1841 | 12.124 |
| credGate diag global | 155.596 | 12.6865 | 60.9869 | 13.6493 | 51.6343 | 15.1052 |
| credGate diag channel | 157.11 | 13.7325 | 80.0753 | 16.1273 | 57.1691 | 16.0154 |
