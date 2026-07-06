# SRC wrong-match credGate 门控内部机制消融

- 生成时间：2026-05-25 17:25:28
- 评测场景：当前 `src` 几何，50 个 `greedy_rec` 离线匹配区，20 次 Monte Carlo。
- 错配窗口：SAR update `[14 15; 29 30; 44 45]`，即每段 2 个错配更新。
- 被消融的门控机制：hard 瞬时阈值、global window 全局滑窗、relative 相对基线、channel 分通道触发与 mask。
- 注意：当前 `ROCRCKF-credGate-15D` 预设里 `global window` 触发默认关闭；本实验把 `full + global window` 和 `only global window` 作为额外对照。
- 判读：粗差场景用 outlier-phase RMSE 作为 target；recovery / final 用于检查副作用。

## groupA_doppler_2u

- 说明：Group A Doppler-dominant wrong match, [dR; dD]=[200; 4500], 2 updates per episode.

| Variant | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel | valid |
|---|---:|---:|---:|---:|---:|---:|---:|
| credGate full current | 30.9925 | 7.95129 | 42.3191 | 8.54391 | 41.5708 | 10.2905 | 20/20 |
| credGate all triggers off | 968.032 | 96.8259 | 393.189 | 76.4459 | 174.102 | 24.2317 | 20/20 |
| credGate no hard | 30.9925 | 7.95129 | 42.3191 | 8.54391 | 41.5708 | 10.2905 | 20/20 |
| credGate no relative | 30.9925 | 7.95129 | 42.3191 | 8.54391 | 41.5708 | 10.2905 | 20/20 |
| credGate no channel | 30.4511 | 7.84989 | 42.5929 | 8.55531 | 47.4503 | 10.3218 | 20/20 |
| credGate full + global window | 30.9925 | 7.95129 | 42.3191 | 8.54391 | 41.5708 | 10.2905 | 20/20 |
| credGate only hard | 30.4425 | 7.84731 | 43.61 | 8.38969 | 47.7496 | 10.286 | 20/20 |
| credGate only relative | 30.4511 | 7.84989 | 42.5929 | 8.55531 | 47.4503 | 10.3218 | 20/20 |
| credGate only channel | 30.9925 | 7.95129 | 42.3191 | 8.54391 | 41.5708 | 10.2905 | 20/20 |
| credGate only global window | 30.4581 | 7.8515 | 42.573 | 8.54991 | 46.5692 | 10.3246 | 20/20 |

| Drop-one/control | outlier pos delta vs full | recovery pos delta vs full | final pos delta vs full |
|---|---:|---:|---:|
| all triggers off | 937.039 | 350.87 | 132.531 |
| remove hard | 0 | 0 | 0 |
| remove relative | 0 | 0 | 0 |
| remove channel | -0.541402 | 0.273846 | 5.87949 |
| add global window | 0 | 0 | 0 |

说明：delta 为 `variant - full`，正数表示该改动让 RMSE 变差；`add global window` 为开启当前预设中默认关闭的全局滑窗触发。

| Single mechanism | outlier pos improvement vs all-off | recovery pos improvement vs all-off | final pos improvement vs all-off |
|---|---:|---:|---:|
| hard only | 937.589 | 349.579 | 126.353 |
| relative only | 937.581 | 350.596 | 126.652 |
| channel only | 937.039 | 350.87 | 132.531 |
| global window only | 937.574 | 350.616 | 127.533 |

说明：improvement 为正表示相对 all-off RMSE 下降；为负表示单独启用该机制反而变差。

| Full-current gate evidence | all count/rate | outlier count/rate | recovery count/rate | clean count/rate |
|---|---:|---:|---:|---:|
| gate active | 421 / 0.351 | 120 / 1.000 | 155 / 0.517 | 146 / 0.187 |
| hard evidence | 183 / 0.152 | 120 / 1.000 | 2 / 0.007 | 61 / 0.078 |
| global-window evidence | 328 / 0.273 | 120 / 1.000 | 125 / 0.417 | 83 / 0.106 |
| relative evidence | 317 / 0.264 | 120 / 1.000 | 124 / 0.413 | 73 / 0.094 |
| channel evidence | 421 / 0.351 | 120 / 1.000 | 155 / 0.517 | 146 / 0.187 |

说明：此表只统计 `credGate full current` 的证据满足次数；`global-window evidence` 是“若开启全局滑窗触发会满足”的证据计数，当前 preset 中它默认不作为触发源。

## groupB_range_2u

- 说明：Group B range-dominant wrong match, [dR; dD]=[1000; 300], 2 updates per episode.

| Variant | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel | valid |
|---|---:|---:|---:|---:|---:|---:|---:|
| credGate full current | 40.8154 | 9.04107 | 36.9949 | 8.35355 | 39.7114 | 10.038 | 20/20 |
| credGate all triggers off | 612.086 | 24.6627 | 479.686 | 27.0725 | 193.32 | 9.59133 | 20/20 |
| credGate no hard | 40.8154 | 9.04107 | 36.9949 | 8.35355 | 39.7114 | 10.038 | 20/20 |
| credGate no relative | 40.8154 | 9.04107 | 36.9949 | 8.35355 | 39.7114 | 10.038 | 20/20 |
| credGate no channel | 39.0887 | 8.84328 | 37.4506 | 8.2628 | 45.5331 | 10.0695 | 20/20 |
| credGate full + global window | 40.8154 | 9.04107 | 36.9949 | 8.35355 | 39.7114 | 10.038 | 20/20 |
| credGate only hard | 39.1461 | 8.82522 | 37.4354 | 7.89491 | 46.5665 | 10.0752 | 20/20 |
| credGate only relative | 39.0887 | 8.84328 | 37.4506 | 8.2628 | 45.5331 | 10.0695 | 20/20 |
| credGate only channel | 40.8154 | 9.04107 | 36.9949 | 8.35355 | 39.7114 | 10.038 | 20/20 |
| credGate only global window | 39.1062 | 8.84203 | 37.3545 | 8.26555 | 44.9233 | 10.0682 | 20/20 |

| Drop-one/control | outlier pos delta vs full | recovery pos delta vs full | final pos delta vs full |
|---|---:|---:|---:|
| all triggers off | 571.27 | 442.691 | 153.608 |
| remove hard | 0 | 0 | 0 |
| remove relative | 0 | 0 | 0 |
| remove channel | -1.72667 | 0.455768 | 5.82172 |
| add global window | 0 | 0 | 0 |

说明：delta 为 `variant - full`，正数表示该改动让 RMSE 变差；`add global window` 为开启当前预设中默认关闭的全局滑窗触发。

| Single mechanism | outlier pos improvement vs all-off | recovery pos improvement vs all-off | final pos improvement vs all-off |
|---|---:|---:|---:|
| hard only | 572.94 | 442.251 | 146.753 |
| relative only | 572.997 | 442.235 | 147.786 |
| channel only | 571.27 | 442.691 | 153.608 |
| global window only | 572.98 | 442.332 | 148.396 |

说明：improvement 为正表示相对 all-off RMSE 下降；为负表示单独启用该机制反而变差。

| Full-current gate evidence | all count/rate | outlier count/rate | recovery count/rate | clean count/rate |
|---|---:|---:|---:|---:|
| gate active | 448 / 0.373 | 120 / 1.000 | 188 / 0.627 | 140 / 0.179 |
| hard evidence | 189 / 0.158 | 120 / 1.000 | 9 / 0.030 | 60 / 0.077 |
| global-window evidence | 360 / 0.300 | 120 / 1.000 | 158 / 0.527 | 82 / 0.105 |
| relative evidence | 347 / 0.289 | 120 / 1.000 | 152 / 0.507 | 75 / 0.096 |
| channel evidence | 448 / 0.373 | 120 / 1.000 | 188 / 0.627 | 140 / 0.179 |

说明：此表只统计 `credGate full current` 的证据满足次数；`global-window evidence` 是“若开启全局滑窗触发会满足”的证据计数，当前 preset 中它默认不作为触发源。

## groupC_both_2u

- 说明：Group C dual-channel wrong match, [dR; dD]=[1000; 4500], 2 updates per episode.

| Variant | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel | valid |
|---|---:|---:|---:|---:|---:|---:|---:|
| credGate full current | 33.4268 | 8.54999 | 42.2539 | 9.06878 | 42.7627 | 10.1912 | 20/20 |
| credGate all triggers off | 1569.67 | 99.3631 | 1482.42 | 82.2383 | 315.135 | 16.8945 | 20/20 |
| credGate no hard | 33.4268 | 8.54999 | 42.2539 | 9.06878 | 42.7627 | 10.1912 | 20/20 |
| credGate no relative | 33.4268 | 8.54999 | 42.2539 | 9.06878 | 42.7627 | 10.1912 | 20/20 |
| credGate no channel | 32.8407 | 8.40121 | 42.4993 | 9.06809 | 46.7677 | 10.2203 | 20/20 |
| credGate full + global window | 33.4268 | 8.54999 | 42.2539 | 9.06878 | 42.7627 | 10.1912 | 20/20 |
| credGate only hard | 32.7408 | 8.37608 | 43.616 | 8.80952 | 47.1793 | 10.1956 | 20/20 |
| credGate only relative | 32.8407 | 8.40121 | 42.4993 | 9.06809 | 46.7677 | 10.2203 | 20/20 |
| credGate only channel | 33.4268 | 8.54999 | 42.2539 | 9.06878 | 42.7627 | 10.1912 | 20/20 |
| credGate only global window | 32.8443 | 8.40457 | 42.4246 | 9.05821 | 46.4895 | 10.2238 | 20/20 |

| Drop-one/control | outlier pos delta vs full | recovery pos delta vs full | final pos delta vs full |
|---|---:|---:|---:|
| all triggers off | 1536.24 | 1440.16 | 272.372 |
| remove hard | 0 | 0 | 0 |
| remove relative | 0 | 0 | 0 |
| remove channel | -0.586141 | 0.245429 | 4.00496 |
| add global window | 0 | 0 | 0 |

说明：delta 为 `variant - full`，正数表示该改动让 RMSE 变差；`add global window` 为开启当前预设中默认关闭的全局滑窗触发。

| Single mechanism | outlier pos improvement vs all-off | recovery pos improvement vs all-off | final pos improvement vs all-off |
|---|---:|---:|---:|
| hard only | 1536.93 | 1438.8 | 267.956 |
| relative only | 1536.83 | 1439.92 | 268.367 |
| channel only | 1536.24 | 1440.16 | 272.372 |
| global window only | 1536.82 | 1439.99 | 268.646 |

说明：improvement 为正表示相对 all-off RMSE 下降；为负表示单独启用该机制反而变差。

| Full-current gate evidence | all count/rate | outlier count/rate | recovery count/rate | clean count/rate |
|---|---:|---:|---:|---:|
| gate active | 403 / 0.336 | 120 / 1.000 | 153 / 0.510 | 130 / 0.167 |
| hard evidence | 182 / 0.152 | 120 / 1.000 | 2 / 0.007 | 60 / 0.077 |
| global-window evidence | 323 / 0.269 | 120 / 1.000 | 131 / 0.437 | 72 / 0.092 |
| relative evidence | 307 / 0.256 | 120 / 1.000 | 125 / 0.417 | 62 / 0.079 |
| channel evidence | 403 / 0.336 | 120 / 1.000 | 153 / 0.510 | 130 / 0.167 |

说明：此表只统计 `credGate full current` 的证据满足次数；`global-window evidence` 是“若开启全局滑窗触发会满足”的证据计数，当前 preset 中它默认不作为触发源。

## 总体判读

| Scenario | all-off loss | remove hard loss | remove relative loss | remove channel loss | add window delta | best single mechanism |
|---|---:|---:|---:|---:|---:|---|
| groupA_doppler_2u | 937.039 | 0 | 0 | -0.541402 | 0 | hard only |
| groupB_range_2u | 571.27 | 0 | 0 | -1.72667 | 0 | relative only |
| groupC_both_2u | 1536.24 | 0 | 0 | -0.586141 | 0 | hard only |

三组平均 outlier-position 指标：

| Metric | value |
|---|---:|
| all-off loss vs full | 1014.85 |
| remove hard loss vs full | 0 |
| remove relative loss vs full | 0 |
| remove channel loss vs full | -0.951404 |
| add global window delta vs full | 0 |
| hard-only improvement vs all-off | 1015.82 |
| relative-only improvement vs all-off | 1015.8 |
| channel-only improvement vs all-off | 1014.85 |
| global-window-only improvement vs all-off | 1015.79 |

结论口径：

1. `remove ... loss` 为正，表示移除该机制会让 outlier-position RMSE 变差，因此该机制对 full credGate 有正贡献。
2. `single mechanism improvement` 为正，表示只启用该机制也能相对 all-off 改善 outlier-position RMSE。
3. `global window` 在当前 preset 中默认关闭；若 `add global window delta` 接近 0 或为正，说明不应把现有收益归因于全局滑窗触发。
4. 最终机制排序应优先看三组平均的 drop-one loss，再用 single-mechanism 表检查该机制是否单独足够。
5. 本轮三组强错配下，outlier 窗口太显著，hard / relative / global-window evidence / channel 在 outlier 段都达到 120/120 的证据命中；因此 drop-one 对 outlier RMSE 不敏感，不能解释为每个机制都同等必要。
6. 真正决定当前 full-current 行为的是 `channel` 分通道触发与 mask：`channel only` 在三组里复现了 full-current 的 outlier / recovery / final 指标，而 `hard only`、`relative only`、`global window only` 虽然 outlier position 略低，但 final position 普遍比 full-current 差约 4-6 m。
7. `hard` 瞬时阈值是强错配窗口的充分触发器，但不是当前 full-current 最稳 final/recovery 的核心解释；`relative` 和 `global-window evidence` 主要提供恢复段持续证据，且与 channel 机制高度重叠。
8. `global window` 触发在当前 preset 默认关闭；开启 `full + global window` 对三组结果均为 0 变化，所以不能把现在的 credGate 收益归因于全局滑窗触发。
