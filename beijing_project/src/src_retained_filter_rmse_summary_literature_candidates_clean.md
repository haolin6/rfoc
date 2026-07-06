# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-17 02:15:47
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`clean`，粗差模型：`variance_burst`，sigma倍率：1，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=60, outlier=0, recovery=0。
- 图像：`src_retained_filter_rmse_all_literature_candidates_clean.png`

![src retained filter RMSE](src_retained_filter_rmse_all_literature_candidates_clean.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.544 | 8.13483 | 42.1008 | 8.17563 |
| Huber-CKF-15D | ok | 20 | 187.557 | 8.21331 | 41.4525 | 9.06796 |
| StudentT-CKF-15D | ok | 20 | 187.653 | 8.40088 | 40.5872 | 9.38614 |
| MDScale-CKF-15D | ok | 20 | 187.562 | 8.19542 | 44.7931 | 9.6017 |
| BetaBernoulli-CKF-15D | ok | 20 | 187.134 | 8.25931 | 50.7325 | 10.3162 |
| MCC-CKF-15D | ok | 20 | 187.558 | 8.23902 | 41.0943 | 9.66264 |
| MCC-RFOC-CKF-15D | ok | 20 | 187.331 | 8.01139 | 43.3124 | 8.79062 |
| VRF-Switch-CKF-15D | ok | 20 | 187.167 | 8.36995 | 42.248 | 10.0672 |
| ROCRCKF-credGate-15D | ok | 20 | 187.208 | 8.42718 | 36.5964 | 10.1089 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 113.056 | 7.77516 | NaN | NaN | NaN | NaN |
| Huber-CKF-15D | 113.057 | 7.86929 | NaN | NaN | NaN | NaN |
| StudentT-CKF-15D | 113.168 | 8.06245 | NaN | NaN | NaN | NaN |
| MDScale-CKF-15D | 113.09 | 7.86192 | NaN | NaN | NaN | NaN |
| BetaBernoulli-CKF-15D | 112.386 | 7.94924 | NaN | NaN | NaN | NaN |
| MCC-CKF-15D | 113.052 | 7.90611 | NaN | NaN | NaN | NaN |
| MCC-RFOC-CKF-15D | 112.676 | 7.65594 | NaN | NaN | NaN | NaN |
| VRF-Switch-CKF-15D | 112.309 | 8.0548 | NaN | NaN | NaN | NaN |
| ROCRCKF-credGate-15D | 112.328 | 8.11602 | NaN | NaN | NaN | NaN |
