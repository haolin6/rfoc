# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-25 17:22:11
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[1000; 300]`。
- SAR更新帧分段数量：clean=39, outlier=6, recovery=15。
- 图像：`src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupB_range_2u.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupB_range_2u.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| credGate full current | ok | 20 | 186.925 | 9.05096 | 39.7114 | 10.038 |
| credGate all triggers off | ok | 20 | 394.682 | 22.8382 | 193.32 | 9.59133 |
| credGate no hard | ok | 20 | 186.925 | 9.05096 | 39.7114 | 10.038 |
| credGate no relative | ok | 20 | 186.925 | 9.05096 | 39.7114 | 10.038 |
| credGate no channel | ok | 20 | 186.973 | 8.99458 | 45.5331 | 10.0695 |
| credGate full + global window | ok | 20 | 186.925 | 9.05096 | 39.7114 | 10.038 |
| credGate only hard | ok | 20 | 186.965 | 8.86867 | 46.5665 | 10.0752 |
| credGate only relative | ok | 20 | 186.973 | 8.99458 | 45.5331 | 10.0695 |
| credGate only channel | ok | 20 | 186.925 | 9.05096 | 39.7114 | 10.038 |
| credGate only global window | ok | 20 | 186.958 | 8.99507 | 44.9233 | 10.0682 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| credGate full current | 135.925 | 8.82431 | 40.8154 | 9.04107 | 36.9949 | 8.35355 |
| credGate all triggers off | 253.109 | 19.5059 | 612.086 | 24.6627 | 479.686 | 27.0725 |
| credGate no hard | 135.925 | 8.82431 | 40.8154 | 9.04107 | 36.9949 | 8.35355 |
| credGate no relative | 135.925 | 8.82431 | 40.8154 | 9.04107 | 36.9949 | 8.35355 |
| credGate no channel | 136.114 | 8.80054 | 39.0887 | 8.84328 | 37.4506 | 8.2628 |
| credGate full + global window | 135.925 | 8.82431 | 40.8154 | 9.04107 | 36.9949 | 8.35355 |
| credGate only hard | 136.137 | 8.74149 | 39.1461 | 8.82522 | 37.4354 | 7.89491 |
| credGate only relative | 136.114 | 8.80054 | 39.0887 | 8.84328 | 37.4506 | 8.2628 |
| credGate only channel | 135.925 | 8.82431 | 40.8154 | 9.04107 | 36.9949 | 8.35355 |
| credGate only global window | 136.088 | 8.80065 | 39.1062 | 8.84203 | 37.3545 | 8.26555 |
