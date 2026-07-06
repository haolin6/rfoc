# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 01:48:47
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_range_huber_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_range_huber_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| RangeHuber-CKF c0.8 | ok | 5 | 180.458 | 8.4918 | 46.4255 | 8.65456 |
| RangeHuber-CKF c1.0 | ok | 5 | 180.43 | 8.49913 | 45.9901 | 8.6454 |
| RangeHuber-CKF c1.2 | ok | 5 | 180.414 | 8.5032 | 45.6907 | 8.63908 |
| RangeHuber-CKF c1.5 | ok | 5 | 180.398 | 8.50695 | 45.3922 | 8.63254 |
| RangeHuber-CKF c2.0 | ok | 5 | 180.39 | 8.50812 | 45.1032 | 8.62654 |
| RangeHuber-CKF c2.5 | ok | 5 | 180.385 | 8.50947 | 44.9398 | 8.62323 |
| RangeHuber-RFOC c0.8 | ok | 5 | 179.301 | 8.25132 | 44.8259 | 8.20082 |
| RangeHuber-RFOC c1.0 | ok | 5 | 179.305 | 8.25375 | 44.6217 | 8.19655 |
| RangeHuber-RFOC c1.2 | ok | 5 | 179.309 | 8.25413 | 44.4711 | 8.19283 |
| RangeHuber-RFOC c1.5 | ok | 5 | 179.316 | 8.2529 | 44.308 | 8.18874 |
| RangeHuber-RFOC c2.0 | ok | 5 | 179.323 | 8.25172 | 44.1635 | 8.18526 |
| RangeHuber-RFOC c2.5 | ok | 5 | 179.328 | 8.25172 | 44.092 | 8.18299 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| RangeHuber-CKF c0.8 | 169.014 | 8.62065 | 39.651 | 6.74125 | 49.4756 | 7.95019 |
| RangeHuber-CKF c1.0 | 168.98 | 8.62346 | 39.5621 | 6.75146 | 49.3629 | 7.96343 |
| RangeHuber-CKF c1.2 | 168.959 | 8.62495 | 39.5099 | 6.75757 | 49.2928 | 7.97054 |
| RangeHuber-CKF c1.5 | 168.941 | 8.62649 | 39.4635 | 6.76331 | 49.2197 | 7.97652 |
| RangeHuber-CKF c2.0 | 168.928 | 8.62663 | 39.4528 | 6.76585 | 49.1898 | 7.97833 |
| RangeHuber-CKF c2.5 | 168.92 | 8.62698 | 39.4444 | 6.76838 | 49.1775 | 7.98048 |
| RangeHuber-RFOC c0.8 | 167.135 | 8.59924 | 38.1978 | 6.18386 | 46.562 | 7.41233 |
| RangeHuber-RFOC c1.0 | 167.128 | 8.59915 | 38.2921 | 6.18959 | 46.5926 | 7.41754 |
| RangeHuber-RFOC c1.2 | 167.124 | 8.59821 | 38.3717 | 6.19228 | 46.6227 | 7.41905 |
| RangeHuber-RFOC c1.5 | 167.123 | 8.59596 | 38.446 | 6.19384 | 46.6756 | 7.41774 |
| RangeHuber-RFOC c2.0 | 167.122 | 8.59382 | 38.506 | 6.19616 | 46.7358 | 7.41579 |
| RangeHuber-RFOC c2.5 | 167.122 | 8.59329 | 38.5522 | 6.1982 | 46.7839 | 7.41525 |
