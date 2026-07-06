# SRC Literature Candidate CKF Suite

- Created: 2026-05-17 02:27:02
- Scenario: `src/main.m` geometry, 50 offline `greedy_rec` matching areas.
- Baseline: `CKF-15D`.
- Acceptance focus: outlier/recovery position RMSE vs CKF; velocity is a side constraint.

## CKF Position RMSE Improvements

| Scenario | Phase | Filter | CKF pos | Filter pos | Improvement |
|---|---|---|---:|---:|---:|
| clean | whole | Huber-CKF-15D | 187.544 | 187.557 | -0.0123362 |
| clean | whole | StudentT-CKF-15D | 187.544 | 187.653 | -0.108689 |
| clean | whole | MDScale-CKF-15D | 187.544 | 187.562 | -0.0177573 |
| clean | whole | BetaBernoulli-CKF-15D | 187.544 | 187.134 | 0.410161 |
| clean | whole | MCC-CKF-15D | 187.544 | 187.558 | -0.0134149 |
| clean | whole | MCC-RFOC-CKF-15D | 187.544 | 187.331 | 0.213563 |
| clean | whole | VRF-Switch-CKF-15D | 187.544 | 187.167 | 0.377036 |
| clean | whole | ROCRCKF-credGate-15D | 187.544 | 187.208 | 0.336822 |
| variance_sigma3 | outlier | Huber-CKF-15D | 37.6372 | 37.2688 | 0.368421 |
| variance_sigma3 | outlier | StudentT-CKF-15D | 37.6372 | 37.6833 | -0.0460687 |
| variance_sigma3 | outlier | MDScale-CKF-15D | 37.6372 | 37.5527 | 0.0845264 |
| variance_sigma3 | outlier | BetaBernoulli-CKF-15D | 37.6372 | 43.7009 | -6.06375 |
| variance_sigma3 | outlier | MCC-CKF-15D | 37.6372 | 37.8763 | -0.239102 |
| variance_sigma3 | outlier | MCC-RFOC-CKF-15D | 37.6372 | 39.2094 | -1.57219 |
| variance_sigma3 | outlier | VRF-Switch-CKF-15D | 37.6372 | 41.5065 | -3.8693 |
| variance_sigma3 | outlier | ROCRCKF-credGate-15D | 37.6372 | 45.284 | -7.64683 |
| mean_shift_range_r30 | outlier | Huber-CKF-15D | 35.924 | 34.602 | 1.322 |
| mean_shift_range_r30 | outlier | StudentT-CKF-15D | 35.924 | 33.2567 | 2.66731 |
| mean_shift_range_r30 | outlier | MDScale-CKF-15D | 35.924 | 33.8183 | 2.10575 |
| mean_shift_range_r30 | outlier | BetaBernoulli-CKF-15D | 35.924 | 43.2601 | -7.33604 |
| mean_shift_range_r30 | outlier | MCC-CKF-15D | 35.924 | 34.2164 | 1.70761 |
| mean_shift_range_r30 | outlier | MCC-RFOC-CKF-15D | 35.924 | 54.4587 | -18.5347 |
| mean_shift_range_r30 | outlier | VRF-Switch-CKF-15D | 35.924 | 34.4964 | 1.42761 |
| mean_shift_range_r30 | outlier | ROCRCKF-credGate-15D | 35.924 | 35.5894 | 0.334637 |
| mean_shift_doppler_d200 | outlier | Huber-CKF-15D | 97.2877 | 82.032 | 15.2557 |
| mean_shift_doppler_d200 | outlier | StudentT-CKF-15D | 97.2877 | 67.0864 | 30.2012 |
| mean_shift_doppler_d200 | outlier | MDScale-CKF-15D | 97.2877 | 75.4368 | 21.8508 |
| mean_shift_doppler_d200 | outlier | BetaBernoulli-CKF-15D | 97.2877 | 56.1938 | 41.0938 |
| mean_shift_doppler_d200 | outlier | MCC-CKF-15D | 97.2877 | 64.2679 | 33.0198 |
| mean_shift_doppler_d200 | outlier | MCC-RFOC-CKF-15D | 97.2877 | 72.9149 | 24.3727 |
| mean_shift_doppler_d200 | outlier | VRF-Switch-CKF-15D | 97.2877 | 48.1678 | 49.1199 |
| mean_shift_doppler_d200 | outlier | ROCRCKF-credGate-15D | 97.2877 | 54.9659 | 42.3218 |
| mean_shift_r30_d200 | outlier | Huber-CKF-15D | 118.142 | 99.6879 | 18.4538 |
| mean_shift_r30_d200 | outlier | StudentT-CKF-15D | 118.142 | 79.6636 | 38.4781 |
| mean_shift_r30_d200 | outlier | MDScale-CKF-15D | 118.142 | 82.2811 | 35.8606 |
| mean_shift_r30_d200 | outlier | BetaBernoulli-CKF-15D | 118.142 | 41.4483 | 76.6934 |
| mean_shift_r30_d200 | outlier | MCC-CKF-15D | 118.142 | 78.1692 | 39.9725 |
| mean_shift_r30_d200 | outlier | MCC-RFOC-CKF-15D | 118.142 | 103.783 | 14.3582 |
| mean_shift_r30_d200 | outlier | VRF-Switch-CKF-15D | 118.142 | 46.6428 | 71.4989 |
| mean_shift_r30_d200 | outlier | ROCRCKF-credGate-15D | 118.142 | 61.9882 | 56.1534 |
| mean_shift_range_r50 | outlier | Huber-CKF-15D | 51.3539 | 45.2278 | 6.12615 |
| mean_shift_range_r50 | outlier | StudentT-CKF-15D | 51.3539 | 37.5844 | 13.7695 |
| mean_shift_range_r50 | outlier | MDScale-CKF-15D | 51.3539 | 40.474 | 10.8799 |
| mean_shift_range_r50 | outlier | BetaBernoulli-CKF-15D | 51.3539 | 48.7592 | 2.59465 |
| mean_shift_range_r50 | outlier | MCC-CKF-15D | 51.3539 | 38.6252 | 12.7287 |
| mean_shift_range_r50 | outlier | MCC-RFOC-CKF-15D | 51.3539 | 77.1857 | -25.8318 |
| mean_shift_range_r50 | outlier | VRF-Switch-CKF-15D | 51.3539 | 36.4892 | 14.8647 |
| mean_shift_range_r50 | outlier | ROCRCKF-credGate-15D | 51.3539 | 35.8849 | 15.469 |
| mean_shift_doppler_d333 | outlier | Huber-CKF-15D | 156.641 | 118.885 | 37.7561 |
| mean_shift_doppler_d333 | outlier | StudentT-CKF-15D | 156.641 | 93.83 | 62.8111 |
| mean_shift_doppler_d333 | outlier | MDScale-CKF-15D | 156.641 | 94.1153 | 62.5258 |
| mean_shift_doppler_d333 | outlier | BetaBernoulli-CKF-15D | 156.641 | 56.1074 | 100.534 |
| mean_shift_doppler_d333 | outlier | MCC-CKF-15D | 156.641 | 80.4813 | 76.1598 |
| mean_shift_doppler_d333 | outlier | MCC-RFOC-CKF-15D | 156.641 | 94.3686 | 62.2725 |
| mean_shift_doppler_d333 | outlier | VRF-Switch-CKF-15D | 156.641 | 48.3024 | 108.339 |
| mean_shift_doppler_d333 | outlier | ROCRCKF-credGate-15D | 156.641 | 77.37 | 79.2711 |
| mean_shift_r50_d333 | outlier | Huber-CKF-15D | 197.933 | 151.16 | 46.7737 |
| mean_shift_r50_d333 | outlier | StudentT-CKF-15D | 197.933 | 116.946 | 80.9869 |
| mean_shift_r50_d333 | outlier | MDScale-CKF-15D | 197.933 | 93.7664 | 104.167 |
| mean_shift_r50_d333 | outlier | BetaBernoulli-CKF-15D | 197.933 | 36.6324 | 161.301 |
| mean_shift_r50_d333 | outlier | MCC-CKF-15D | 197.933 | 99.5584 | 98.3749 |
| mean_shift_r50_d333 | outlier | MCC-RFOC-CKF-15D | 197.933 | 145.801 | 52.1327 |
| mean_shift_r50_d333 | outlier | VRF-Switch-CKF-15D | 197.933 | 48.7839 | 149.149 |
| mean_shift_r50_d333 | outlier | ROCRCKF-credGate-15D | 197.933 | 80.0753 | 117.858 |

## Scenario Tables

### clean

- clean reference
- Measurement: `clean`, outlier model: `variance_burst`, sigma scale: 1, mean shift: `[0; 0]`.

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.544 | 8.13483 | NaN | NaN | NaN | NaN | 42.1008 | 8.17563 |
| Huber-CKF-15D | 187.557 | 8.21331 | NaN | NaN | NaN | NaN | 41.4525 | 9.06796 |
| StudentT-CKF-15D | 187.653 | 8.40088 | NaN | NaN | NaN | NaN | 40.5872 | 9.38614 |
| MDScale-CKF-15D | 187.562 | 8.19542 | NaN | NaN | NaN | NaN | 44.7931 | 9.6017 |
| BetaBernoulli-CKF-15D | 187.134 | 8.25931 | NaN | NaN | NaN | NaN | 50.7325 | 10.3162 |
| MCC-CKF-15D | 187.558 | 8.23902 | NaN | NaN | NaN | NaN | 41.0943 | 9.66264 |
| MCC-RFOC-CKF-15D | 187.331 | 8.01139 | NaN | NaN | NaN | NaN | 43.3124 | 8.79062 |
| VRF-Switch-CKF-15D | 187.167 | 8.36995 | NaN | NaN | NaN | NaN | 42.248 | 10.0672 |
| ROCRCKF-credGate-15D | 187.208 | 8.42718 | NaN | NaN | NaN | NaN | 36.5964 | 10.1089 |

### variance_sigma3

- zero-mean variance burst, sigma x3
- Measurement: `outlier_only`, outlier model: `variance_burst`, sigma scale: 3, mean shift: `[0; 0]`.

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.824 | 8.12027 | 37.6372 | 6.96134 | 46.9724 | 7.82751 | 42.1312 | 8.16432 |
| Huber-CKF-15D | 187.777 | 8.24657 | 37.2688 | 7.12024 | 46.498 | 7.98748 | 41.206 | 9.08363 |
| StudentT-CKF-15D | 187.805 | 8.48848 | 37.6833 | 7.44319 | 45.8593 | 8.29782 | 40.1957 | 9.41688 |
| MDScale-CKF-15D | 187.794 | 8.24561 | 37.5527 | 7.14953 | 46.5625 | 7.96895 | 44.3919 | 9.61645 |
| BetaBernoulli-CKF-15D | 187.921 | 8.49866 | 43.7009 | 7.66416 | 49.2705 | 8.33495 | 50.0015 | 10.2568 |
| MCC-CKF-15D | 187.801 | 8.31773 | 37.8763 | 7.2699 | 46.3681 | 8.05418 | 40.5954 | 9.68362 |
| MCC-RFOC-CKF-15D | 187.616 | 8.0567 | 39.2094 | 6.66852 | 47.3795 | 7.53086 | 43.0246 | 8.79424 |
| VRF-Switch-CKF-15D | 187.44 | 8.44828 | 41.5065 | 7.40127 | 47.1319 | 7.98169 | 41.5536 | 10.0746 |
| ROCRCKF-credGate-15D | 187.736 | 8.57096 | 45.284 | 7.67829 | 47.9371 | 8.15285 | 34.3962 | 10.0763 |

### mean_shift_range_r30

- range-only mean shift, +30 m
- Measurement: `outlier_only`, outlier model: `mean_shift`, sigma scale: 1, mean shift: `[30; 0]`.

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.423 | 9.07755 | 35.924 | 8.08128 | 44.0395 | 9.40581 | 46.1131 | 7.96573 |
| Huber-CKF-15D | 187.347 | 9.09192 | 34.602 | 8.13013 | 43.5211 | 9.36463 | 44.047 | 8.80294 |
| StudentT-CKF-15D | 187.327 | 9.14513 | 33.2567 | 8.31658 | 42.6468 | 9.29362 | 43.7649 | 9.18281 |
| MDScale-CKF-15D | 187.269 | 9.12693 | 33.8183 | 8.2495 | 42.8361 | 9.38573 | 46.0604 | 9.30546 |
| BetaBernoulli-CKF-15D | 187.754 | 9.22915 | 43.2601 | 9.00257 | 46.0922 | 9.26899 | 51.4038 | 10.1266 |
| MCC-CKF-15D | 187.321 | 9.07727 | 34.2164 | 8.11444 | 43.3598 | 9.31648 | 42.7508 | 9.39539 |
| MCC-RFOC-CKF-15D | 188.906 | 8.49974 | 54.4587 | 7.51473 | 54.5742 | 8.45967 | 45.0251 | 8.66281 |
| VRF-Switch-CKF-15D | 186.76 | 8.95983 | 34.4964 | 8.07835 | 44.1569 | 8.78438 | 44.7868 | 9.91406 |
| ROCRCKF-credGate-15D | 186.796 | 8.89164 | 35.5894 | 8.00732 | 43.8241 | 8.71503 | 41.0424 | 9.99364 |

### mean_shift_doppler_d200

- doppler-only mean shift, +200 in doppler channel
- Measurement: `outlier_only`, outlier model: `mean_shift`, sigma scale: 1, mean shift: `[0; 200]`.

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 204.068 | 11.1796 | 97.2877 | 8.51832 | 119.935 | 14.5202 | 45.3373 | 8.94881 |
| Huber-CKF-15D | 198.857 | 11.3394 | 82.032 | 8.24625 | 102.575 | 14.3096 | 49.9443 | 10.0025 |
| StudentT-CKF-15D | 195.382 | 11.8123 | 67.0864 | 8.24082 | 88.4793 | 13.9995 | 50.8364 | 10.3436 |
| MDScale-CKF-15D | 197.093 | 11.3311 | 75.4368 | 8.37984 | 96.0959 | 14.195 | 54.4089 | 10.5727 |
| BetaBernoulli-CKF-15D | 192.282 | 12.0708 | 56.1938 | 10.4874 | 74.0101 | 13.7622 | 57.3377 | 11.199 |
| MCC-CKF-15D | 194.293 | 11.5157 | 64.2679 | 8.72224 | 84.8428 | 14.0803 | 50.5636 | 10.704 |
| MCC-RFOC-CKF-15D | 193.991 | 11.6684 | 72.9149 | 8.47125 | 79.6123 | 14.6904 | 49.278 | 10.4711 |
| VRF-Switch-CKF-15D | 191.297 | 11.8587 | 48.1678 | 9.27511 | 75.0595 | 14.0241 | 49.8986 | 10.8656 |
| ROCRCKF-credGate-15D | 190.919 | 12.9341 | 54.9659 | 11.966 | 57.4109 | 14.172 | 38.7214 | 10.7477 |

### mean_shift_r30_d200

- range and doppler mean shift, +30 m and +200 doppler-channel value
- Measurement: `outlier_only`, outlier model: `mean_shift`, sigma scale: 1, mean shift: `[30; 200]`.

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 210.482 | 12.0951 | 118.142 | 9.30447 | 135.735 | 15.9184 | 43.2271 | 8.69344 |
| Huber-CKF-15D | 203.477 | 12.2587 | 99.6879 | 9.1627 | 115.827 | 15.6593 | 45.8589 | 9.67413 |
| StudentT-CKF-15D | 197.881 | 12.617 | 79.6636 | 9.10149 | 96.8215 | 15.1403 | 46.8359 | 10.061 |
| MDScale-CKF-15D | 197.875 | 11.9948 | 82.2811 | 9.16335 | 96.8374 | 15.1699 | 47.3544 | 10.1268 |
| BetaBernoulli-CKF-15D | 187.868 | 10.3034 | 41.4483 | 9.25608 | 47.3365 | 11.4782 | 50.1528 | 10.3728 |
| MCC-CKF-15D | 197.322 | 12.4886 | 78.1692 | 9.92037 | 95.0511 | 15.43 | 45.261 | 10.2977 |
| MCC-RFOC-CKF-15D | 198.983 | 12.2689 | 103.783 | 9.57389 | 92.5185 | 15.6736 | 43.8004 | 10.2942 |
| VRF-Switch-CKF-15D | 190.536 | 12.6332 | 46.6428 | 10.8448 | 69.7764 | 14.7045 | 46.3346 | 10.6213 |
| ROCRCKF-credGate-15D | 191.299 | 13.8107 | 61.9882 | 13.8546 | 56.585 | 15.332 | 36.8927 | 10.4617 |

### mean_shift_range_r50

- range-only mean shift, +50 m
- Measurement: `outlier_only`, outlier model: `mean_shift`, sigma scale: 1, mean shift: `[50; 0]`.

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 189.303 | 9.78484 | 51.3539 | 8.97796 | 54.2989 | 10.4731 | 50.9583 | 7.84836 |
| Huber-CKF-15D | 188.583 | 9.64324 | 45.2278 | 8.83579 | 50.768 | 10.2131 | 47.6099 | 8.66361 |
| StudentT-CKF-15D | 187.804 | 9.51595 | 37.5844 | 8.80712 | 45.7005 | 9.86243 | 45.9971 | 9.10487 |
| MDScale-CKF-15D | 188.088 | 9.69286 | 40.474 | 9.09145 | 47.5636 | 10.2009 | 48.6968 | 9.14111 |
| BetaBernoulli-CKF-15D | 188.196 | 9.2235 | 48.7592 | 9.01296 | 46.4015 | 9.53653 | 50.4017 | 10.0429 |
| MCC-CKF-15D | 187.859 | 9.2719 | 38.6252 | 8.3672 | 46.6206 | 9.64777 | 45.6615 | 9.31835 |
| MCC-RFOC-CKF-15D | 191.912 | 8.81466 | 77.1857 | 8.10218 | 66.8886 | 9.09437 | 48.2653 | 8.64807 |
| VRF-Switch-CKF-15D | 186.862 | 9.09663 | 36.4892 | 8.40213 | 43.321 | 8.94437 | 46.6767 | 9.91539 |
| ROCRCKF-credGate-15D | 186.863 | 8.75933 | 35.8849 | 7.85638 | 44.2366 | 8.49733 | 42.0955 | 10.0493 |

### mean_shift_doppler_d333

- doppler-only mean shift, +333 in doppler channel
- Measurement: `outlier_only`, outlier model: `mean_shift`, sigma scale: 1, mean shift: `[0; 333]`.

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 230.484 | 13.971 | 156.641 | 11.2713 | 186.499 | 19.3784 | 48.2305 | 9.50088 |
| Huber-CKF-15D | 211.863 | 13.989 | 118.885 | 9.58047 | 142.402 | 18.5067 | 59.6397 | 10.7612 |
| StudentT-CKF-15D | 203.317 | 14.2239 | 93.83 | 8.87819 | 116.074 | 17.4077 | 59.805 | 10.9402 |
| MDScale-CKF-15D | 203.721 | 14.111 | 94.1153 | 9.71391 | 119.504 | 17.9259 | 63.4354 | 11.41 |
| BetaBernoulli-CKF-15D | 191.948 | 12.9434 | 56.1074 | 11.7864 | 59.2009 | 12.3811 | 57.6308 | 11.0473 |
| MCC-CKF-15D | 199.71 | 14.4666 | 80.4813 | 9.80783 | 104.006 | 17.0875 | 58.2182 | 11.3463 |
| MCC-RFOC-CKF-15D | 200.22 | 14.7712 | 94.3686 | 10.3009 | 100.979 | 19.5126 | 62.173 | 11.7093 |
| VRF-Switch-CKF-15D | 192.208 | 14.6726 | 48.3024 | 12.1936 | 70.9043 | 16.4859 | 53.4277 | 11.4189 |
| ROCRCKF-credGate-15D | 193.999 | 14.6652 | 77.37 | 15.1389 | 58.9369 | 14.768 | 39.3948 | 10.9906 |

### mean_shift_r50_d333

- range and doppler mean shift, +50 m and +333 Hz-equivalent channel value
- Measurement: `outlier_only`, outlier model: `mean_shift`, sigma scale: 1, mean shift: `[50; 333]`.

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 248.441 | 15.4492 | 197.933 | 12.216 | 219.649 | 21.6559 | 41.5896 | 9.05558 |
| Huber-CKF-15D | 223.124 | 15.4958 | 151.16 | 10.952 | 167.852 | 20.6511 | 49.893 | 10.2254 |
| StudentT-CKF-15D | 209.404 | 15.4853 | 116.946 | 10.1068 | 132.599 | 19.1748 | 51.927 | 10.5416 |
| MDScale-CKF-15D | 200.554 | 13.9738 | 93.7664 | 10.1849 | 104.96 | 18.1641 | 46.0351 | 10.2899 |
| BetaBernoulli-CKF-15D | 187.519 | 9.49303 | 36.6324 | 8.30303 | 46.7004 | 10.3994 | 49.252 | 10.0803 |
| MCC-CKF-15D | 204.338 | 15.7892 | 99.5584 | 11.3908 | 117.329 | 18.8016 | 47.5279 | 10.7451 |
| MCC-RFOC-CKF-15D | 210.841 | 15.776 | 145.801 | 12.1179 | 124.707 | 21.0413 | 48.7015 | 11.3894 |
| VRF-Switch-CKF-15D | 188.929 | 12.3562 | 48.7839 | 11.5425 | 48.8611 | 13.2459 | 44.121 | 10.3706 |
| ROCRCKF-credGate-15D | 193.618 | 15.2846 | 80.0753 | 16.1273 | 57.1691 | 16.0154 | 38.1795 | 10.7338 |

