# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:15:56
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`clean`，粗差模型：`variance_burst`，sigma倍率：1，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=60, outlier=0, recovery=0。
- 图像：`src_retained_filter_rmse_all_rocrckf_credgate_clean.png`

![src retained filter RMSE](src_retained_filter_rmse_all_rocrckf_credgate_clean.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.544 | 8.13483 | 42.1008 | 8.17563 |
| Huber-CKF-15D | ok | 20 | 187.557 | 8.21331 | 41.4525 | 9.06796 |
| RCKF-RFOC-15D | ok | 20 | 187.303 | 7.95961 | 42.573 | 7.97881 |
| ROCRCKF-credGate-15D | ok | 20 | 187.208 | 8.42718 | 36.5964 | 10.1089 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 113.056 | 7.77516 | NaN | NaN | NaN | NaN |
| Huber-CKF-15D | 113.057 | 7.86929 | NaN | NaN | NaN | NaN |
| RCKF-RFOC-15D | 112.634 | 7.59035 | NaN | NaN | NaN | NaN |
| ROCRCKF-credGate-15D | 112.328 | 8.11602 | NaN | NaN | NaN | NaN |
