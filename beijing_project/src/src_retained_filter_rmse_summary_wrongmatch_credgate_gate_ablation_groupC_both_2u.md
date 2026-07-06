# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-25 17:24:48
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[1000; 4500]`。
- SAR更新帧分段数量：clean=39, outlier=6, recovery=15。
- 图像：`src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupC_both_2u.png`

- 图中红色阴影带标记粗差窗口。

![src retained filter RMSE](src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupC_both_2u.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| credGate full current | ok | 20 | 187.382 | 9.49998 | 42.7627 | 10.1912 |
| credGate all triggers off | ok | 20 | 1111.11 | 60.7335 | 315.135 | 16.8945 |
| credGate no hard | ok | 20 | 187.382 | 9.49998 | 42.7627 | 10.1912 |
| credGate no relative | ok | 20 | 187.382 | 9.49998 | 42.7627 | 10.1912 |
| credGate no channel | ok | 20 | 187.303 | 9.42287 | 46.7677 | 10.2203 |
| credGate full + global window | ok | 20 | 187.382 | 9.49998 | 42.7627 | 10.1912 |
| credGate only hard | ok | 20 | 187.33 | 9.22346 | 47.1793 | 10.1956 |
| credGate only relative | ok | 20 | 187.303 | 9.42287 | 46.7677 | 10.2203 |
| credGate only channel | ok | 20 | 187.382 | 9.49998 | 42.7627 | 10.1912 |
| credGate only global window | ok | 20 | 187.302 | 9.43073 | 46.4895 | 10.2238 |

## SAR更新帧分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| credGate full current | 136.652 | 9.26599 | 33.4268 | 8.54999 | 42.2539 | 9.06878 |
| credGate all triggers off | 793.642 | 34.12 | 1569.67 | 99.3631 | 1482.42 | 82.2383 |
| credGate no hard | 136.652 | 9.26599 | 33.4268 | 8.54999 | 42.2539 | 9.06878 |
| credGate no relative | 136.652 | 9.26599 | 33.4268 | 8.54999 | 42.2539 | 9.06878 |
| credGate no channel | 136.528 | 9.17005 | 32.8407 | 8.40121 | 42.4993 | 9.06809 |
| credGate full + global window | 136.652 | 9.26599 | 33.4268 | 8.54999 | 42.2539 | 9.06878 |
| credGate only hard | 136.478 | 8.97073 | 32.7408 | 8.37608 | 43.616 | 8.80952 |
| credGate only relative | 136.528 | 9.17005 | 32.8407 | 8.40121 | 42.4993 | 9.06809 |
| credGate only channel | 136.652 | 9.26599 | 33.4268 | 8.54999 | 42.2539 | 9.06878 |
| credGate only global window | 136.529 | 9.18536 | 32.8443 | 8.40457 | 42.4246 | 9.05821 |
