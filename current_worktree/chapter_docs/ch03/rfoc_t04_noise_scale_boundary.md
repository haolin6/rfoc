# T04 Q/R 噪声尺度与一致性边界证据表

更新时间：2026-07-05

本文档补强 T04“Q/R 噪声尺度与一致性边界”的证据链。目的不是宣称 Q/R 已完整排查，而是把 RF10 已有 `R` 标量缩放实验整理成一张可复用的边界表，回答一个更窄但关键的问题：

```text
RF10 卡在机制筛选线附近，是否只是因为 range+Doppler 的 R 标量给得太大或太小？
```

当前证据给出的回答是：不是。`R x0.5` 10MC screen 没有把 RF-SUF-only 推过机制线；`R x2` debug 的单次 RMSE 改善不伴随 RF-SUF-only 机制改善，反而出现负 `K_gain`。因此，RF10 的不足更像量测统计结构、几何时段和后验点云形状匹配不稳定，而不是一个简单 R 标量问题。

## 1. 证据来源

| 证据 | 路径 | MC | 用途 |
| --- | --- | ---: | --- |
| RF10 baseline | `experiment_history/artifacts/EXP-004/screen/rf10_range_doppler_only_screen_report.md` | 10 | `range+Doppler` 基准机制苗头 |
| RF10 `R x0.5` | `experiment_history/artifacts/EXP-005/rf10_t04_rscale0p5_screen/rf10_range_doppler_only_t04_rscale0p5_screen_report.md` | 10 | 检查 RF10 是否因为量测噪声太大而卡线 |
| RF10 `R x2` | `experiment_history/artifacts/EXP-005/rf10_t04_rscale2_debug/rf10_range_doppler_only_t04_rscale2_debug_report.md` | 1 | 检查更软量测是否能暴露 RF 点云差异 |

说明：`R x2` 只有 1 次 debug，不能作为 screen 结论，只能作为方向性反证；`run_ch03_rfoc_tracking_smoke.m` 已支持 `rscale4`，但在 `R x2` 已出现 RF-SUF-only 负 `K_gain` 的情况下，当前不建议继续沿简单 R 标量放大路线消耗实验预算。

## 2. RF-SUF-only 对照

| 条件 | MC | `K_better_fraction` | `K_gain` | stress pos gain | stress vel gain | pos/vel NEES | pos/vel coverage | `Pzz/Pxz/K` used-vs-std diff | 判定 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- | --- | --- |
| RF10 baseline `R x1` | 10 | `0.566` | `0.116` | `0.004` | `0.028` | `13.003 / 6.285` | `0.698 / 0.765` | `2.231e-01 / 1.269e-01 / 2.819e-01` | 最强机制苗头，但 `K_better_fraction` 未过 `0.60` |
| RF10 `R x0.5` | 10 | `0.543` | `0.100` | `0.004` | `0.026` | `29.854 / 8.870` | `0.652 / 0.656` | `2.340e-01 / 1.358e-01 / 2.816e-01` | 更紧 R 未推过机制线，一致性更差 |
| RF10 `R x2` | 1 | `0.443` | `-0.254` | `0.110` | `0.136` | `1.210 / 1.373` | `1.000 / 1.000` | `2.219e-01 / 2.534e-01 / 2.519e-01` | 单次 RMSE 改善不伴随 RF 机制，不能晋级 |

## 3. 解释

1. `R x0.5` 后，`Pzz/Pxz/K` 的 used-vs-std diff 仍保持 `1e-1` 量级，说明 RF 点云差异没有消失；但 `K_better_fraction` 从 RF10 baseline 的 `0.566` 降到 `0.543`，没有跨过机制线。这排除了“RF10 只是量测噪声太大”的简单解释。
2. `R x2` debug 中，RF-SUF-only 的 stress RMSE 单次改善较明显，但 `K_gain=-0.254`，说明该单次性能现象不能归因于 RF 点云更接近 high-sample reference。coverage 全为 `1.000` 且 NEES 偏低，也提示更软量测可能转向保守协方差，而不是稳定 RF 激活。
3. 某些 RF+OC 变体在 `R x2` 单次 debug 中可能过机制/性能线，但没有 10MC screen，也没有足够 CKF+OC-like 隔离证据；因此不能把它们写成 T04 正例。
4. 因为 `R x0.5` 和 `R x2` 分别代表更紧与更松的标量方向，且二者都没有给出稳定 RF-SUF-only 正例，当前不应继续做 `R x4` 或更多单一 R 标量尝试。RF13-A/B 与 RF14-A 关闭后，Q/R 扫描只有在更高保真北京链条复核重新出现 screen 级苗头时才有意义。

## 4. 能写入论文的结论

可以写：

```text
RF10 的 range+Doppler 量测能显著增强 RF 点云对 Pzz/Pxz/K 的统计响应，
但简单缩放量测噪声 R 不能把该机制苗头稳定推过筛选线。
R x0.5 的 10MC screen 未过机制线，R x2 的单次 RMSE 改善也不伴随正 K_gain。
因此，RF10 的缺口不是单一 R 标量调参可以解释或修复的问题。
```

不应写：

```text
T04 已完整排查所有 Q/R 参数。
只要把 R 调到某个值，RFOC 就会稳定有效。
R x2 debug 的单次 RMSE 改善证明 RF-SUF 有效。
```

## 5. 对后续任务的影响

补充本表后，T04 的状态应保持为：

```text
部分完成 / 边界关闭到当前 T08-B 需求。
```

也就是说，T04 足以支持当前能力边界结论中的“不是简单 R 标量问题”，但仍不能支持“Q/R 全局敏感性地图已完成”。如果将来导师明确要求继续追正例，T04 的合理下一步不是继续单独做 `R x4`，而是在更高保真北京链条复核重新出现机制苗头后，再围绕该组合做局部分通道 Q/R 扫描。
