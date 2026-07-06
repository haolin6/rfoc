# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-28 04:26:27
- MC 次数：1
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`clean`，粗差模型：`variance_burst`，sigma倍率：1，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=60, outlier=0, recovery=0。
- 图像：`src_retained_filter_rmse_all_full15ci_ckf_rfoc_clean_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_full15ci_ckf_rfoc_clean_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 1 | 163.898 | 8.00877 | 36.6218 | 8.367 |
| Huber-CKF-15D | ok | 1 | 163.892 | 8.08262 | 35.6232 | 9.30371 |
| RCKF-RFOC-15D | ok | 1 | 163.927 | 7.90543 | 39.918 | 8.17124 |
| Full15D-CI-CKF-RFOC-15D | ok | 1 | 163.889 | 8.00757 | 36.6218 | 8.367 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 117.467 | 7.65957 | NaN | NaN | NaN | NaN |
| Huber-CKF-15D | 117.444 | 7.75053 | NaN | NaN | NaN | NaN |
| RCKF-RFOC-15D | 117.572 | 7.54743 | NaN | NaN | NaN | NaN |
| Full15D-CI-CKF-RFOC-15D | 117.454 | 7.65861 | NaN | NaN | NaN | NaN |
