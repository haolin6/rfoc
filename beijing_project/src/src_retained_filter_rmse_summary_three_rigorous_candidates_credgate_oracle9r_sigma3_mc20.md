# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 10:38:26
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_three_rigorous_candidates_credgate_oracle9r_sigma3_mc20.png`

![src retained filter RMSE](src_retained_filter_rmse_all_three_rigorous_candidates_credgate_oracle9r_sigma3_mc20.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| Huber-CKF-15D | ok | 20 | 187.777 | 8.24657 | 41.206 | 9.08363 |
| RCKF-RFOC-15D | ok | 20 | 187.649 | 7.94735 | 42.0418 | 7.94444 |
| BlockHuber-RFOC-15D | ok | 20 | 187.522 | 7.95853 | 41.7102 | 8.16354 |
| CI-Huber-RFOC-Fusion-15D | ok | 20 | 187.735 | 8.24488 | 41.206 | 9.08363 |
| Federated-Huber-RFOC-Fusion-15D | ok | 20 | 187.545 | 8.16058 | 42.0215 | 8.51664 |
| HuberPos-RFOCVel-Fusion-15D | ok | 20 | 187.777 | 7.94735 | 41.206 | 7.94444 |
| ROCRCKF-credGate-15D | ok | 20 | 187.736 | 8.57096 | 34.3962 | 10.0763 |
| Oracle CKF known 3sigma window 9R | ok | 20 | 187.832 | 8.37506 | 42.1842 | 8.39334 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.79 | 8.09575 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-CKF-15D | 154.752 | 8.22327 | 37.2688 | 7.12024 | 46.498 | 7.98748 |
| RCKF-RFOC-15D | 153.908 | 8.12437 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| BlockHuber-RFOC-15D | 153.787 | 8.18426 | 39.0749 | 6.47963 | 47.0967 | 7.37069 |
| CI-Huber-RFOC-Fusion-15D | 154.648 | 8.22079 | 37.2688 | 7.12024 | 46.498 | 7.98748 |
| Federated-Huber-RFOC-Fusion-15D | 154.27 | 8.19171 | 37.1081 | 6.96664 | 45.9034 | 7.81855 |
| HuberPos-RFOCVel-Fusion-15D | 154.752 | 8.12437 | 37.2688 | 6.55978 | 46.498 | 7.39053 |
| ROCRCKF-credGate-15D | 153.061 | 8.60047 | 45.284 | 7.67829 | 47.9371 | 8.15285 |
| Oracle CKF known 3sigma window 9R | 154.897 | 8.16826 | 38.2574 | 7.52852 | 45.2103 | 8.20772 |
