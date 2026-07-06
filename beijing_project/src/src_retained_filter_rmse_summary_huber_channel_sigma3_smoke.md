# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-13 00:53:26
- MC 次数：5
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_huber_channel_sigma3_smoke.png`

![src retained filter RMSE](src_retained_filter_rmse_all_huber_channel_sigma3_smoke.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 5 | 180.383 | 8.51023 | 44.8118 | 8.61949 |
| HuberRange-CKF-15D | ok | 5 | 180.398 | 8.50695 | 45.3922 | 8.63254 |
| HuberDoppler-CKF-15D | ok | 5 | 180.316 | 8.66401 | 43.8513 | 9.46507 |
| HuberRange-RFOC-CKF-15D | ok | 5 | 179.316 | 8.2529 | 44.308 | 8.18874 |
| HuberDoppler-RFOC-CKF-15D | ok | 5 | 179.349 | 8.36035 | 44.8927 | 8.60545 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 168.916 | 8.62704 | 39.4341 | 6.77011 | 49.1714 | 7.98168 |
| HuberRange-CKF-15D | 168.941 | 8.62649 | 39.4635 | 6.76331 | 49.2197 | 7.97652 |
| HuberDoppler-CKF-15D | 168.876 | 8.76316 | 38.8305 | 6.91496 | 48.6521 | 8.24803 |
| HuberRange-RFOC-CKF-15D | 167.123 | 8.59596 | 38.446 | 6.19384 | 46.6756 | 7.41774 |
| HuberDoppler-RFOC-CKF-15D | 167.175 | 8.67914 | 38.2205 | 6.29181 | 46.8558 | 7.6241 |
