# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-17 02:17:27
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_literature_candidates_variance_sigma3.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_literature_candidates_variance_sigma3.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| Huber-CKF-15D | ok | 20 | 187.777 | 8.24657 | 41.206 | 9.08363 |
| StudentT-CKF-15D | ok | 20 | 187.805 | 8.48848 | 40.1957 | 9.41688 |
| MDScale-CKF-15D | ok | 20 | 187.794 | 8.24561 | 44.3919 | 9.61645 |
| BetaBernoulli-CKF-15D | ok | 20 | 187.921 | 8.49866 | 50.0015 | 10.2568 |
| MCC-CKF-15D | ok | 20 | 187.801 | 8.31773 | 40.5954 | 9.68362 |
| MCC-RFOC-CKF-15D | ok | 20 | 187.616 | 8.0567 | 43.0246 | 8.79424 |
| VRF-Switch-CKF-15D | ok | 20 | 187.44 | 8.44828 | 41.5536 | 10.0746 |
| ROCRCKF-credGate-15D | ok | 20 | 187.736 | 8.57096 | 34.3962 | 10.0763 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-CKF-15D | 154.752 | 8.22327 | 37.2688 | 7.12024 | 46.498 | 7.98748 |
| StudentT-CKF-15D | 154.784 | 8.40549 | 37.6833 | 7.44319 | 45.8593 | 8.29782 |
| MDScale-CKF-15D | 154.775 | 8.24067 | 37.5527 | 7.14953 | 46.5625 | 7.96895 |
| BetaBernoulli-CKF-15D | 153.763 | 8.37499 | 43.7009 | 7.66416 | 49.2705 | 8.33495 |
| MCC-CKF-15D | 154.727 | 8.2862 | 37.8763 | 7.2699 | 46.3681 | 8.05418 |
| MCC-RFOC-CKF-15D | 153.97 | 8.24984 | 39.2094 | 6.66852 | 47.3795 | 7.53086 |
| VRF-Switch-CKF-15D | 153.109 | 8.55761 | 41.5065 | 7.40127 | 47.1319 | 7.98169 |
| ROCRCKF-credGate-15D | 153.061 | 8.60047 | 45.284 | 7.67829 | 47.9371 | 8.15285 |
