# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-17 02:19:02
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[30; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_literature_candidates_mean_shift_range_r30.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_literature_candidates_mean_shift_range_r30.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.423 | 9.07755 | 46.1131 | 7.96573 |
| Huber-CKF-15D | ok | 20 | 187.347 | 9.09192 | 44.047 | 8.80294 |
| StudentT-CKF-15D | ok | 20 | 187.327 | 9.14513 | 43.7649 | 9.18281 |
| MDScale-CKF-15D | ok | 20 | 187.269 | 9.12693 | 46.0604 | 9.30546 |
| BetaBernoulli-CKF-15D | ok | 20 | 187.754 | 9.22915 | 51.4038 | 10.1266 |
| MCC-CKF-15D | ok | 20 | 187.321 | 9.07727 | 42.7508 | 9.39539 |
| MCC-RFOC-CKF-15D | ok | 20 | 188.906 | 8.49974 | 45.0251 | 8.66281 |
| VRF-Switch-CKF-15D | ok | 20 | 186.76 | 8.95983 | 44.7868 | 9.91406 |
| ROCRCKF-credGate-15D | ok | 20 | 186.796 | 8.89164 | 41.0424 | 9.99364 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.715 | 8.61303 | 35.924 | 8.08128 | 44.0395 | 9.40581 |
| Huber-CKF-15D | 154.686 | 8.67285 | 34.602 | 8.13013 | 43.5211 | 9.36463 |
| StudentT-CKF-15D | 154.787 | 8.75402 | 33.2567 | 8.31658 | 42.6468 | 9.29362 |
| MDScale-CKF-15D | 154.68 | 8.69442 | 33.8183 | 8.2495 | 42.8361 | 9.38573 |
| BetaBernoulli-CKF-15D | 153.912 | 8.68648 | 43.2601 | 9.00257 | 46.0922 | 9.26899 |
| MCC-CKF-15D | 154.655 | 8.69956 | 34.2164 | 8.11444 | 43.3598 | 9.31648 |
| MCC-RFOC-CKF-15D | 154.112 | 8.24585 | 54.4587 | 7.51473 | 54.5742 | 8.45967 |
| VRF-Switch-CKF-15D | 152.944 | 8.81941 | 34.4964 | 8.07835 | 44.1569 | 8.78438 |
| ROCRCKF-credGate-15D | 152.885 | 8.76427 | 35.5894 | 8.00732 | 43.8241 | 8.71503 |
