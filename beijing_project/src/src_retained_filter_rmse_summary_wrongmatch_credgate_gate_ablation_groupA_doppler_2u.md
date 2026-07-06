# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-25 17:19:29
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[200; 4500]`。
- SAR更新帧分段数量：clean=39, outlier=6, recovery=15。
- 图像：`src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupA_doppler_2u.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupA_doppler_2u.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| credGate full current | ok | 20 | 187.353 | 9.10582 | 41.5708 | 10.2905 |
| credGate all triggers off | ok | 20 | 458.913 | 57.1323 | 174.102 | 24.2317 |
| credGate no hard | ok | 20 | 187.353 | 9.10582 | 41.5708 | 10.2905 |
| credGate no relative | ok | 20 | 187.353 | 9.10582 | 41.5708 | 10.2905 |
| credGate no channel | ok | 20 | 187.344 | 9.04321 | 47.4503 | 10.3218 |
| credGate full + global window | ok | 20 | 187.353 | 9.10582 | 41.5708 | 10.2905 |
| credGate only hard | ok | 20 | 187.376 | 8.91672 | 47.7496 | 10.286 |
| credGate only relative | ok | 20 | 187.344 | 9.04321 | 47.4503 | 10.3218 |
| credGate only channel | ok | 20 | 187.353 | 9.10582 | 41.5708 | 10.2905 |
| credGate only global window | ok | 20 | 187.336 | 9.04687 | 46.5692 | 10.3246 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| credGate full current | 136.559 | 8.96494 | 30.9925 | 7.95129 | 42.3191 | 8.54391 |
| credGate all triggers off | 286.4 | 31.0613 | 968.032 | 96.8259 | 393.189 | 76.4459 |
| credGate no hard | 136.559 | 8.96494 | 30.9925 | 7.95129 | 42.3191 | 8.54391 |
| credGate no relative | 136.559 | 8.96494 | 30.9925 | 7.95129 | 42.3191 | 8.54391 |
| credGate no channel | 136.589 | 8.88112 | 30.4511 | 7.84989 | 42.5929 | 8.55531 |
| credGate full + global window | 136.559 | 8.96494 | 30.9925 | 7.95129 | 42.3191 | 8.54391 |
| credGate only hard | 136.559 | 8.75337 | 30.4425 | 7.84731 | 43.61 | 8.38969 |
| credGate only relative | 136.589 | 8.88112 | 30.4511 | 7.84989 | 42.5929 | 8.55531 |
| credGate only channel | 136.559 | 8.96494 | 30.9925 | 7.95129 | 42.3191 | 8.54391 |
| credGate only global window | 136.565 | 8.88836 | 30.4581 | 7.8515 | 42.573 | 8.54991 |
