# SRC ROCRCKF-credGate 粗差场景精选评测

- 生成时间：2026-05-12 01:23:26
- 精选算法：`CKF-15D / Huber-CKF-15D / RCKF-RFOC-15D / ROCRCKF-credGate-15D`
- 评测场景：`src/main.m` 几何，50 个 `greedy_rec` 离线匹配区，20 次 Monte Carlo。
- 分段 RMSE 只在 SAR 更新帧上统计；whole/final RMSE 沿用全时间轴统计。

## clean

- 说明：clean reference
- 量测场景：`clean`，粗差模型：`variance_burst`，sigma倍率：1，均值偏移：`[0; 0]`。
- 分段更新数：clean=60，outlier=0，recovery=0。

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.544 | 8.13483 | NaN | NaN | NaN | NaN | 42.1008 | 8.17563 |
| Huber-CKF-15D | 187.557 | 8.21331 | NaN | NaN | NaN | NaN | 41.4525 | 9.06796 |
| RCKF-RFOC-15D | 187.303 | 7.95961 | NaN | NaN | NaN | NaN | 42.573 | 7.97881 |
| ROCRCKF-credGate-15D | 187.208 | 8.42718 | NaN | NaN | NaN | NaN | 36.5964 | 10.1089 |

## variance_sigma3

- 说明：zero-mean variance burst, sigma x3
- 量测场景：`outlier_only`，粗差模型：`variance_burst`，sigma倍率：3，均值偏移：`[0; 0]`。
- 分段更新数：clean=30，outlier=15，recovery=15。

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.824 | 8.12027 | 37.6372 | 6.96134 | 46.9724 | 7.82751 | 42.1312 | 8.16432 |
| Huber-CKF-15D | 187.777 | 8.24657 | 37.2688 | 7.12024 | 46.498 | 7.98748 | 41.206 | 9.08363 |
| RCKF-RFOC-15D | 187.649 | 7.94735 | 39.9396 | 6.55978 | 47.8167 | 7.39053 | 42.0418 | 7.94444 |
| ROCRCKF-credGate-15D | 187.736 | 8.57096 | 45.284 | 7.67829 | 47.9371 | 8.15285 | 34.3962 | 10.0763 |

## mean_shift_range_r30

- 说明：range-only mean shift, +30 m
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[30; 0]`。
- 分段更新数：clean=30，outlier=15，recovery=15。

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.423 | 9.07755 | 35.924 | 8.08128 | 44.0395 | 9.40581 | 46.1131 | 7.96573 |
| Huber-CKF-15D | 187.347 | 9.09192 | 34.602 | 8.13013 | 43.5211 | 9.36463 | 44.047 | 8.80294 |
| RCKF-RFOC-15D | 189.143 | 8.45146 | 56.9575 | 7.53207 | 55.262 | 8.40806 | 46.3696 | 7.68647 |
| ROCRCKF-credGate-15D | 186.796 | 8.89164 | 35.5894 | 8.00732 | 43.8241 | 8.71503 | 41.0424 | 9.99364 |

## mean_shift_doppler_d200

- 说明：doppler-only mean shift, +200 in doppler channel
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[0; 200]`。
- 分段更新数：clean=30，outlier=15，recovery=15。

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 204.068 | 11.1796 | 97.2877 | 8.51832 | 119.935 | 14.5202 | 45.3373 | 8.94881 |
| Huber-CKF-15D | 198.857 | 11.3394 | 82.032 | 8.24625 | 102.575 | 14.3096 | 49.9443 | 10.0025 |
| RCKF-RFOC-15D | 196.487 | 11.4377 | 86.2062 | 7.93054 | 87.081 | 14.6883 | 43.415 | 9.53275 |
| ROCRCKF-credGate-15D | 190.919 | 12.9341 | 54.9659 | 11.966 | 57.4109 | 14.172 | 38.7214 | 10.7477 |

## mean_shift_r30_d200

- 说明：range and doppler mean shift, +30 m and +200 doppler-channel value
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[30; 200]`。
- 分段更新数：clean=30，outlier=15，recovery=15。

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 210.482 | 12.0951 | 118.142 | 9.30447 | 135.735 | 15.9184 | 43.2271 | 8.69344 |
| Huber-CKF-15D | 203.477 | 12.2587 | 99.6879 | 9.1627 | 115.827 | 15.6593 | 45.8589 | 9.67413 |
| RCKF-RFOC-15D | 203.164 | 12.0091 | 121.038 | 8.98846 | 102.248 | 15.661 | 40.0033 | 9.19184 |
| ROCRCKF-credGate-15D | 191.299 | 13.8107 | 61.9882 | 13.8546 | 56.585 | 15.332 | 36.8927 | 10.4617 |

## mean_shift_range_r50

- 说明：range-only mean shift, +50 m
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 0]`。
- 分段更新数：clean=30，outlier=15，recovery=15。

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 189.303 | 9.78484 | 51.3539 | 8.97796 | 54.2989 | 10.4731 | 50.9583 | 7.84836 |
| Huber-CKF-15D | 188.583 | 9.64324 | 45.2278 | 8.83579 | 50.768 | 10.2131 | 47.6099 | 8.66361 |
| RCKF-RFOC-15D | 193.821 | 8.85643 | 90.4012 | 8.4349 | 70.9396 | 9.09639 | 51.8292 | 7.54687 |
| ROCRCKF-credGate-15D | 186.863 | 8.75933 | 35.8849 | 7.85638 | 44.2366 | 8.49733 | 42.0955 | 10.0493 |

## mean_shift_doppler_d333

- 说明：doppler-only mean shift, +333 in doppler channel
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[0; 333]`。
- 分段更新数：clean=30，outlier=15，recovery=15。

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 230.484 | 13.971 | 156.641 | 11.2713 | 186.499 | 19.3784 | 48.2305 | 9.50088 |
| Huber-CKF-15D | 211.863 | 13.989 | 118.885 | 9.58047 | 142.402 | 18.5067 | 59.6397 | 10.7612 |
| RCKF-RFOC-15D | 208.428 | 14.3908 | 131.902 | 10.2489 | 115.473 | 19.8091 | 47.9643 | 10.8011 |
| ROCRCKF-credGate-15D | 193.999 | 14.6652 | 77.37 | 15.1389 | 58.9369 | 14.768 | 39.3948 | 10.9906 |

## mean_shift_r50_d333

- 说明：range and doppler mean shift, +50 m and +333 Hz-equivalent channel value
- 量测场景：`outlier_only`，粗差模型：`mean_shift`，sigma倍率：1，均值偏移：`[50; 333]`。
- 分段更新数：clean=30，outlier=15，recovery=15。

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 248.441 | 15.4492 | 197.933 | 12.216 | 219.649 | 21.6559 | 41.5896 | 9.05558 |
| Huber-CKF-15D | 223.124 | 15.4958 | 151.16 | 10.952 | 167.852 | 20.6511 | 49.893 | 10.2254 |
| RCKF-RFOC-15D | 227.454 | 15.3657 | 200.264 | 11.8842 | 148.057 | 21.4003 | 38.3389 | 10.2552 |
| ROCRCKF-credGate-15D | 193.618 | 15.2846 | 80.0753 | 16.1273 | 57.1691 | 16.0154 | 38.1795 | 10.7338 |

## 对 CKF 的位置 RMSE 改善

| Scenario | target phase | CKF pos | ROCRCKF-credGate pos | improvement |
|---|---|---:|---:|---:|
| clean | whole | 187.544 | 187.208 | 0.336822 |
| variance_sigma3 | outlier | 37.6372 | 45.284 | -7.64683 |
| mean_shift_range_r30 | outlier | 35.924 | 35.5894 | 0.334637 |
| mean_shift_doppler_d200 | outlier | 97.2877 | 54.9659 | 42.3218 |
| mean_shift_r30_d200 | outlier | 118.142 | 61.9882 | 56.1534 |
| mean_shift_range_r50 | outlier | 51.3539 | 35.8849 | 15.469 |
| mean_shift_doppler_d333 | outlier | 156.641 | 77.37 | 79.2711 |
| mean_shift_r50_d333 | outlier | 197.933 | 80.0753 | 117.858 |
