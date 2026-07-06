# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 01:50:58
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_range_huber_rfoc_credgate_oracle9r_sigma3_mc20.png`

![src retained filter RMSE](src_retained_filter_rmse_all_range_huber_rfoc_credgate_oracle9r_sigma3_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| RCKF-RFOC-15D | ok | 20 | 187.649 | 7.94735 | 42.0418 | 7.94444 |
| Huber-RFOC-CKF-15D | ok | 20 | 187.613 | 8.02164 | 42.436 | 8.31631 |
| ROCRCKF-credGate-15D | ok | 20 | 187.736 | 8.57096 | 34.3962 | 10.0763 |
| RangeHuber-RFOC c0.8 | ok | 20 | 187.629 | 7.94716 | 42.5589 | 7.96106 |
| RangeHuber-RFOC c1.5 | ok | 20 | 187.644 | 7.9475 | 42.1782 | 7.94864 |
| RangeHuber-RFOC c2.5 | ok | 20 | 187.649 | 7.94717 | 42.052 | 7.94474 |
| Oracle CKF known 3sigma window 9R | ok | 20 | 187.832 | 8.37506 | 42.1842 | 8.39334 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| RCKF-RFOC-15D | 153.908 | 8.12437 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| Huber-RFOC-CKF-15D | 153.937 | 8.19829 | 39.3215 | 6.62938 | 47.49 | 7.49905 |
| ROCRCKF-credGate-15D | 153.061 | 8.60047 | 45.284 | 7.67829 | 47.9371 | 8.15285 |
| RangeHuber-RFOC c0.8 | 153.916 | 8.12802 | 39.6788 | 6.5516 | 47.6657 | 7.38967 |
| RangeHuber-RFOC c1.5 | 153.91 | 8.12572 | 39.8635 | 6.5572 | 47.7792 | 7.39075 |
| RangeHuber-RFOC c2.5 | 153.909 | 8.12441 | 39.9273 | 6.55897 | 47.8115 | 7.39041 |
| Oracle CKF known 3sigma window 9R | 154.897 | 8.16826 | 38.2574 | 7.52852 | 45.2103 | 8.20772 |
