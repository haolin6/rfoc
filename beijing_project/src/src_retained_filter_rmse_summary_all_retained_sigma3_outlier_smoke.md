# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 01:44:37
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_all_retained_sigma3_outlier_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_all_retained_sigma3_outlier_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| IESKF-15D | ok | 5 | 183.636 | 10.7526 | 57.2023 | 12.1809 |
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| CKF-OutputSmooth-15D | ok | 5 | 180.345 | 8.557 | 46.6852 | 9.16811 |
| Huber-CKF-15D | ok | 5 | 180.33 | 8.66018 | 44.5167 | 9.48103 |
| Huber-RFOC-CKF-15D | ok | 5 | 179.337 | 8.36095 | 45.1578 | 8.61355 |
| StudentT-CKF-15D | ok | 5 | 180.361 | 8.873 | 43.7804 | 9.76537 |
| StudentT-RFOC-CKF-15D | ok | 5 | 179.335 | 8.51593 | 46.3341 | 9.15681 |
| RCKF-RFOC-15D | ok | 5 | 179.329 | 8.25216 | 44.0656 | 8.18192 |
| ROCRCKF-credGate-15D | ok | 5 | 180.198 | 9.03679 | 39.6815 | 10.4189 |
| DualR-IMM-CKF-15D | ok | 5 | 180.776 | 8.98124 | 46.8898 | 9.69311 |
| FixedLag-robust-15D | ok | 5 | 180.214 | 8.53113 | 46.0784 | 8.57077 |
| root alg_ckf_md_new -> gainGate-15D | ok | 5 | 181.475 | 9.87467 | 31.6951 | 9.50745 |
| root alg_fkf -> temporalDCS-15D | ok | 5 | 180.375 | 8.54968 | 45.4376 | 9.13483 |
| root alg_vbfkf -> ROCRCKF-gated-15D | ok | 5 | 179.99 | 8.85047 | 49.6947 | 10.4761 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 5 | 180.129 | 8.66462 | 46.0093 | 9.77926 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| IESKF-15D | 164.845 | 10.3227 | 68.36 | 9.69702 | 83.4548 | 11.1962 |
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| CKF-OutputSmooth-15D | 169.278 | 8.93165 | 39.3815 | 6.98334 | 49.76 | 8.1773 |
| Huber-CKF-15D | 168.899 | 8.76253 | 38.8567 | 6.90744 | 48.6956 | 8.24176 |
| Huber-RFOC-CKF-15D | 167.178 | 8.68206 | 38.1295 | 6.28421 | 46.7306 | 7.62634 |
| StudentT-CKF-15D | 169.023 | 8.95274 | 38.5977 | 7.15831 | 47.9927 | 8.50078 |
| StudentT-RFOC-CKF-15D | 167.248 | 8.81686 | 37.6868 | 6.45605 | 46.2916 | 7.86433 |
| RCKF-RFOC-15D | 167.121 | 8.59308 | 38.551 | 6.2011 | 46.8035 | 7.41522 |
| ROCRCKF-credGate-15D | 167.582 | 9.35897 | 43.6292 | 7.13252 | 50.2541 | 8.36202 |
| DualR-IMM-CKF-15D | 169.429 | 9.05746 | 40.8207 | 7.26979 | 49.2548 | 8.63732 |
| FixedLag-robust-15D | 168.803 | 8.64197 | 38.5812 | 6.79814 | 48.3027 | 8.00547 |
| root alg_ckf_md_new -> gainGate-15D | 170.103 | 9.93721 | 46.267 | 8.54018 | 47.7152 | 9.26444 |
| root alg_fkf -> temporalDCS-15D | 168.921 | 8.67474 | 39.2954 | 6.8007 | 49.103 | 8.04991 |
| root alg_vbfkf -> ROCRCKF-gated-15D | 167.664 | 9.23189 | 41.0678 | 6.8299 | 49.9643 | 8.1136 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | 168.863 | 8.89971 | 37.3982 | 6.81824 | 47.1339 | 8.07331 |
