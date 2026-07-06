# SRC VB-R / credGate 分层消融

- 生成时间：2026-05-14 16:49:25
- 评测场景：`src/main.m` 几何，50 个 `greedy_rec` 离线匹配区，20 次 Monte Carlo。
- 固定项：所有 ROCRCKF 消融项均令 RF=`off`、OC=`off`，用于隔离 measurement-side 的 VB-R / credGate / 分通道贡献。
- 对比项：`CKF nominal`、`VB-R scalar noGate`、`VB-R diag noGate`、`credGate scalar global`、`credGate diag global`、`credGate diag channel`。
- clean 使用 whole RMSE 判读；粗差场景使用 outlier-phase RMSE 判读。

## clean

- 说明：clean reference

| Variant | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 187.544 | 8.13483 | 187.544 | 8.13483 | NaN | NaN |
| VB-R scalar noGate | 191.432 | 10.3603 | 191.432 | 10.3603 | NaN | NaN |
| VB-R diag noGate | 191.264 | 10.3267 | 191.264 | 10.3267 | NaN | NaN |
| credGate scalar global | 187.204 | 8.34085 | 187.204 | 8.34085 | NaN | NaN |
| credGate diag global | 187.2 | 8.34216 | 187.2 | 8.34216 | NaN | NaN |
| credGate diag channel | 187.208 | 8.42718 | 187.208 | 8.42718 | NaN | NaN |

| Effect | target position RMSE change |
|---|---:|
| Full measurement-side vs CKF | 0.336822 |
| diag VB-R noGate vs scalar VB-R noGate | 0.168147 |
| credGate global on scalar VB-R | 4.22744 |
| credGate global on diag VB-R | 4.06344 |
| channel mask on gated diag VB-R | -0.00743849 |

说明：change 为正表示 target position RMSE 下降；为负表示变差。

## variance_sigma3

- 说明：zero-mean variance burst, sigma x3

| Variant | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 37.6372 | 6.96134 | 187.824 | 8.12027 | 46.9724 | 7.82751 |
| VB-R scalar noGate | 53.4716 | 8.57602 | 191.65 | 10.3602 | 78.8272 | 9.74816 |
| VB-R diag noGate | 53.7996 | 8.56734 | 191.505 | 10.3252 | 78.2945 | 9.75146 |
| credGate scalar global | 39.9789 | 7.24209 | 187.445 | 8.46221 | 48.156 | 8.13222 |
| credGate diag global | 41.0429 | 7.29961 | 187.564 | 8.48785 | 48.8654 | 8.18666 |
| credGate diag channel | 45.284 | 7.67829 | 187.736 | 8.57096 | 47.9371 | 8.15285 |

| Effect | target position RMSE change |
|---|---:|
| Full measurement-side vs CKF | -7.64683 |
| diag VB-R noGate vs scalar VB-R noGate | -0.327958 |
| credGate global on scalar VB-R | 13.4927 |
| credGate global on diag VB-R | 12.7566 |
| channel mask on gated diag VB-R | -4.24109 |

说明：change 为正表示 target position RMSE 下降；为负表示变差。

## mean_shift_range_r50

- 说明：range-only mean shift, +50 m

| Variant | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 51.3539 | 8.97796 | 189.303 | 9.78484 | 54.2989 | 10.4731 |
| VB-R scalar noGate | 54.6209 | 10.9852 | 192.81 | 11.8845 | 79.1188 | 11.8889 |
| VB-R diag noGate | 52.1928 | 10.312 | 192.323 | 11.6063 | 82.5525 | 12.0574 |
| credGate scalar global | 40.7354 | 8.90283 | 187.206 | 9.32357 | 43.497 | 9.30752 |
| credGate diag global | 39.3565 | 8.51335 | 187.178 | 9.08097 | 45.0537 | 8.88048 |
| credGate diag channel | 35.8849 | 7.85638 | 186.863 | 8.75933 | 44.2366 | 8.49733 |

| Effect | target position RMSE change |
|---|---:|
| Full measurement-side vs CKF | 15.469 |
| diag VB-R noGate vs scalar VB-R noGate | 2.42816 |
| credGate global on scalar VB-R | 13.8855 |
| credGate global on diag VB-R | 12.8363 |
| channel mask on gated diag VB-R | 3.47157 |

说明：change 为正表示 target position RMSE 下降；为负表示变差。

## mean_shift_doppler_d333

- 说明：doppler-only mean shift, +333 in doppler channel

| Variant | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 156.641 | 11.2713 | 230.484 | 13.971 | 186.499 | 19.3784 |
| VB-R scalar noGate | 111.372 | 9.74209 | 209.752 | 14.0179 | 143.523 | 15.9251 |
| VB-R diag noGate | 100.33 | 10.3281 | 206.799 | 14.2389 | 133.912 | 15.5232 |
| credGate scalar global | 66.7654 | 15.5561 | 193.201 | 15.671 | 62.0298 | 16.5521 |
| credGate diag global | 81.8998 | 16.5846 | 195.081 | 15.9408 | 61.1985 | 16.3406 |
| credGate diag channel | 77.37 | 15.1389 | 193.999 | 14.6652 | 58.9369 | 14.768 |

| Effect | target position RMSE change |
|---|---:|
| Full measurement-side vs CKF | 79.2711 |
| diag VB-R noGate vs scalar VB-R noGate | 11.0421 |
| credGate global on scalar VB-R | 44.6064 |
| credGate global on diag VB-R | 18.43 |
| channel mask on gated diag VB-R | 4.52982 |

说明：change 为正表示 target position RMSE 下降；为负表示变差。

## mean_shift_r50_d333

- 说明：range and doppler mean shift, +50 m and +333 Hz-equivalent channel value

| Variant | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF nominal | 197.933 | 12.216 | 248.441 | 15.4492 | 219.649 | 21.6559 |
| VB-R scalar noGate | 65.204 | 10.3114 | 196.252 | 13.2746 | 100.738 | 14.7508 |
| VB-R diag noGate | 77.7172 | 11.5704 | 200.467 | 14.6583 | 114.524 | 16.3969 |
| credGate scalar global | 39.309 | 9.64337 | 187.73 | 10.7543 | 49.1841 | 12.124 |
| credGate diag global | 60.9869 | 13.6493 | 190.535 | 13.925 | 51.6343 | 15.1052 |
| credGate diag channel | 80.0753 | 16.1273 | 193.618 | 15.2846 | 57.1691 | 16.0154 |

| Effect | target position RMSE change |
|---|---:|
| Full measurement-side vs CKF | 117.858 |
| diag VB-R noGate vs scalar VB-R noGate | -12.5132 |
| credGate global on scalar VB-R | 25.895 |
| credGate global on diag VB-R | 16.7303 |
| channel mask on gated diag VB-R | -19.0884 |

说明：change 为正表示 target position RMSE 下降；为负表示变差。

## 总体判读

| Scenario | Full vs CKF | diag noGate | gate scalar | gate diag | channel mask |
|---|---:|---:|---:|---:|---:|
| clean | 0.336822 | 0.168147 | 4.22744 | 4.06344 | -0.00743849 |
| variance_sigma3 | -7.64683 | -0.327958 | 13.4927 | 12.7566 | -4.24109 |
| mean_shift_range_r50 | 15.469 | 2.42816 | 13.8855 | 12.8363 | 3.47157 |
| mean_shift_doppler_d333 | 79.2711 | 11.0421 | 44.6064 | 18.43 | 4.52982 |
| mean_shift_r50_d333 | 117.858 | -12.5132 | 25.895 | 16.7303 | -19.0884 |

粗差场景平均位置 RMSE change：

| Effect | mean change |
|---|---:|
| full_vs_ckf | 51.2378 |
| diag_no_gate | 0.157268 |
| gate_scalar | 24.4699 |
| gate_diag | 15.1883 |
| channel_mask | -3.83202 |

1. `Full vs CKF` 衡量 measurement-side 完整链路相对 CKF 的总收益。
2. `diag noGate` 只衡量把 scalar VB-R 改成 range/doppler 分通道 VB-R 的影响。
3. `gate scalar` 和 `gate diag` 衡量 credGate 冻结/放开 VB 学习的影响。
4. `channel mask` 衡量在 gate 已触发时，只让异常通道参与 R 学习是否比全通道一起学习更好。
5. 由于 RF/OC 已固定为 off，本表不能用于评价 RF/OC，只用于回答 VB-R / credGate / 分通道谁贡献更大。
6. 本轮结论：credGate 是主要收益来源；VB-R scalar/diag 形态本身贡献很小且场景依赖；分通道 channel mask 只在单通道均值偏移下有小幅正贡献，在 sigma3 和双通道强偏移下会变差。
