# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 00:40:16
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_studentt_rfoc_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_studentt_rfoc_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| Huber-CKF-15D | ok | 5 | 180.33 | 8.66018 | 44.5167 | 9.48103 |
| StudentT-CKF-15D | ok | 5 | 180.361 | 8.873 | 43.7804 | 9.76537 |
| StudentT-RFOC-CKF-15D | ok | 5 | 179.335 | 8.51593 | 46.3341 | 9.15681 |
| RCKF-RFOC-15D | ok | 5 | 179.329 | 8.25216 | 44.0656 | 8.18192 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| Huber-CKF-15D | 168.899 | 8.76253 | 38.8567 | 6.90744 | 48.6956 | 8.24176 |
| StudentT-CKF-15D | 169.023 | 8.95274 | 38.5977 | 7.15831 | 47.9927 | 8.50078 |
| StudentT-RFOC-CKF-15D | 167.248 | 8.81686 | 37.6868 | 6.45605 | 46.2916 | 7.86433 |
| RCKF-RFOC-15D | 167.121 | 8.59308 | 38.551 | 6.2011 | 46.8035 | 7.41522 |
