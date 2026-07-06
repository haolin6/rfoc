# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-14 16:40:03
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`clean`，粗差模型：`variance_burst`，sigma倍率：1，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=60, outlier=0, recovery=0。
- 图像：`src_retained_filter_rmse_all_vbr_credgate_ablation_clean.png`

![src retained filter RMSE](src_retained_filter_rmse_all_vbr_credgate_ablation_clean.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF nominal | ok | 20 | 187.544 | 8.13483 | 42.1008 | 8.17563 |
| VB-R scalar noGate | ok | 20 | 191.432 | 10.3603 | 49.3466 | 10.5268 |
| VB-R diag noGate | ok | 20 | 191.264 | 10.3267 | 47.7949 | 10.4735 |
| credGate scalar global | ok | 20 | 187.204 | 8.34085 | 48.1401 | 10.2348 |
| credGate diag global | ok | 20 | 187.2 | 8.34216 | 46.4006 | 10.2235 |
| credGate diag channel | ok | 20 | 187.208 | 8.42718 | 36.5964 | 10.1089 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 113.056 | 7.77516 | NaN | NaN | NaN | NaN |
| VB-R scalar noGate | 118.929 | 9.94785 | NaN | NaN | NaN | NaN |
| VB-R diag noGate | 118.656 | 9.91348 | NaN | NaN | NaN | NaN |
| credGate scalar global | 112.413 | 8.02793 | NaN | NaN | NaN | NaN |
| credGate diag global | 112.394 | 8.02904 | NaN | NaN | NaN | NaN |
| credGate diag channel | 112.328 | 8.11602 | NaN | NaN | NaN | NaN |
