# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-17 02:27:00
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 333]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_literature_candidates_mean_shift_r50_d333.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_literature_candidates_mean_shift_r50_d333.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 248.441 | 15.4492 | 41.5896 | 9.05558 |
| Huber-CKF-15D | ok | 20 | 223.124 | 15.4958 | 49.893 | 10.2254 |
| StudentT-CKF-15D | ok | 20 | 209.404 | 15.4853 | 51.927 | 10.5416 |
| MDScale-CKF-15D | ok | 20 | 200.554 | 13.9738 | 46.0351 | 10.2899 |
| BetaBernoulli-CKF-15D | ok | 20 | 187.519 | 9.49303 | 49.252 | 10.0803 |
| MCC-CKF-15D | ok | 20 | 204.338 | 15.7892 | 47.5279 | 10.7451 |
| MCC-RFOC-CKF-15D | ok | 20 | 210.841 | 15.776 | 48.7015 | 11.3894 |
| VRF-Switch-CKF-15D | ok | 20 | 188.929 | 12.3562 | 44.121 | 10.3706 |
| ROCRCKF-credGate-15D | ok | 20 | 193.618 | 15.2846 | 38.1795 | 10.7338 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 185.819 | 11.4834 | 197.933 | 12.216 | 219.649 | 21.6559 |
| Huber-CKF-15D | 170.842 | 13.1582 | 151.16 | 10.952 | 167.852 | 20.6511 |
| StudentT-CKF-15D | 164.786 | 14.625 | 116.946 | 10.1068 | 132.599 | 19.1748 |
| MDScale-CKF-15D | 160.626 | 12.1201 | 93.7664 | 10.1849 | 104.96 | 18.1641 |
| BetaBernoulli-CKF-15D | 153.991 | 8.89883 | 36.6324 | 8.30303 | 46.7004 | 10.3994 |
| MCC-CKF-15D | 163.706 | 15.0845 | 99.5584 | 11.3908 | 117.329 | 18.8016 |
| MCC-RFOC-CKF-15D | 161.366 | 13.0249 | 145.801 | 12.1179 | 124.707 | 21.0413 |
| VRF-Switch-CKF-15D | 154.742 | 11.5511 | 48.7839 | 11.5425 | 48.8611 | 13.2459 |
| ROCRCKF-credGate-15D | 157.11 | 13.7325 | 80.0753 | 16.1273 | 57.1691 | 16.0154 |
