# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-12 01:18:08
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[30; 0]`。
- SAR更新帧分段数量：clean=30, outlier=15, recovery=15。
- 图像：`src_retained_filter_rmse_all_rocrckf_credgate_mean_shift_range_r30.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_rocrckf_credgate_mean_shift_range_r30.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| CKF-15D | ok | 20 | 187.423 | 9.07755 | 46.1131 | 7.96573 |
| Huber-CKF-15D | ok | 20 | 187.347 | 9.09192 | 44.047 | 8.80294 |
| RCKF-RFOC-15D | ok | 20 | 189.143 | 8.45146 | 46.3696 | 7.68647 |
| ROCRCKF-credGate-15D | ok | 20 | 186.796 | 8.89164 | 41.0424 | 9.99364 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 154.715 | 8.61303 | 35.924 | 8.08128 | 44.0395 | 9.40581 |
| Huber-CKF-15D | 154.686 | 8.67285 | 34.602 | 8.13013 | 43.5211 | 9.36463 |
| RCKF-RFOC-15D | 154.159 | 8.13793 | 56.9575 | 7.53207 | 55.262 | 8.40806 |
| ROCRCKF-credGate-15D | 152.885 | 8.76427 | 35.5894 | 8.00732 | 43.8241 | 8.71503 |
