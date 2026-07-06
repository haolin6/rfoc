# SRC 错匹配建模诊断

- 生成时间：2026-05-22 02:27:01
- MC 次数：1
- 对比滤波器：`ckf_15d`, `huber_ckf_15d`, `studentt_ckf_15d`, `vrf_switch_ckf_15d`, `rocrckf_credgate_15d`
- 图：`/Users/haolin6/Desktop/北京项目/src/src_wrong_match_association_diagnostic.png`

## 结论摘要

1. 错匹配不是单纯的 `R` 放大：固定 `a -> b` 时，条件在具体匹配对和帧上看是确定的 `h(x,s_b)-h(x,s_a)` 偏移。
2. 因而单次固定错配更接近“时变均值偏移”；只有把随机邻居身份混合后，总体统计才可能伪装成方差放大或厚尾。
3. 第三帧切换对应 hidden association / fixed-lag 多假设问题；per-area bias 增广只能解释地图点固定偏差，不能完整解释身份错配。

## 几何一致性检查

| Scenario | mismatch updates | third-frame switch | class | mean dR | mean dD | std dR | std dD | mean NIS | p95 sqrt(NIS) |
|---|---:|---|---|---:|---:|---:|---:|---:|---:|
| clean | 0 | no | not_applicable | NaN | NaN | NaN | NaN | NaN | NaN |
| variance_sigma3 | 0 | no | not_applicable | NaN | NaN | NaN | NaN | NaN | NaN |
| mean_shift_r50_d333 | 0 | no | not_applicable | NaN | NaN | NaN | NaN | NaN | NaN |
| wrong_match_nearest_delay3 | 6 | yes | conditional_time_varying_mean_shift | 1259.1 | -1029.07 | 417.7 | 1727.71 | 25638.5 | 222.342 |
| wrong_match_random_neighbor | 6 | yes | discrete_association_mixture | 1853.9 | -2513.63 | 166.685 | 739.999 | 52285.3 | 246.818 |

## 滤波 RMSE 对照

### clean

- clean reference
- event updates: 0, recovery updates: 0

| Filter | valid | whole pos | event pos | wrong pos | switched pos | recovery pos | final pos | whole vel | event vel | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1 | 163.898 | NaN | NaN | NaN | NaN | 36.6218 | 8.00877 | NaN | NaN |
| Huber-CKF-15D | 1 | 163.892 | NaN | NaN | NaN | NaN | 35.6232 | 8.08262 | NaN | NaN |
| StudentT-CKF-15D | 1 | 163.873 | NaN | NaN | NaN | NaN | 33.9977 | 8.276 | NaN | NaN |
| VRF-Switch-CKF-15D | 1 | 163.941 | NaN | NaN | NaN | NaN | 35.8654 | 8.08125 | NaN | NaN |
| ROCRCKF-credGate-15D | 1 | 163.843 | NaN | NaN | NaN | NaN | 30.6413 | 8.14824 | NaN | NaN |

### variance_sigma3

- zero-mean variance burst, sigma x3
- event updates: 15, recovery updates: 15

| Filter | valid | whole pos | event pos | wrong pos | switched pos | recovery pos | final pos | whole vel | event vel | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1 | 164.134 | 30.6155 | NaN | NaN | 40.534 | 36.4927 | 8.01631 | 7.10966 | 8.32214 |
| Huber-CKF-15D | 1 | 164.049 | 29.7198 | NaN | NaN | 39.9814 | 35.1448 | 8.12845 | 7.28172 | 8.43545 |
| StudentT-CKF-15D | 1 | 163.983 | 28.8805 | NaN | NaN | 39.2716 | 33.7785 | 8.43461 | 7.72866 | 8.81713 |
| VRF-Switch-CKF-15D | 1 | 164.226 | 30.7701 | NaN | NaN | 41.4736 | 35.5675 | 8.13993 | 7.39207 | 8.3672 |
| ROCRCKF-credGate-15D | 1 | 164.045 | 31.3201 | NaN | NaN | 39.6281 | 27.2293 | 8.23509 | 7.65363 | 8.48833 |

### mean_shift_r50_d333

- constant range/doppler mean shift, +50 m and +333 channel units
- event updates: 15, recovery updates: 15

| Filter | valid | whole pos | event pos | wrong pos | switched pos | recovery pos | final pos | whole vel | event vel | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1 | 231.712 | 198.413 | NaN | NaN | 218.698 | 36.5254 | 15.627 | 12.5603 | 22.2744 |
| Huber-CKF-15D | 1 | 205.845 | 154.543 | NaN | NaN | 170.752 | 45.3635 | 15.7735 | 11.4808 | 21.4979 |
| StudentT-CKF-15D | 1 | 189.248 | 120.375 | NaN | NaN | 130.847 | 43.64 | 15.9323 | 10.6265 | 20.3724 |
| VRF-Switch-CKF-15D | 1 | 164.935 | 28.9657 | NaN | NaN | 46.0073 | 39.6052 | 10.6649 | 9.65566 | 12.8807 |
| ROCRCKF-credGate-15D | 1 | 169.485 | 68.2312 | NaN | NaN | 45.4901 | 34.7792 | 14.8609 | 15.4999 | 16.8123 |

### wrong_match_nearest_delay3

- wrong association a->nearest b, switch visible on the third SAR update
- event updates: 15, recovery updates: 15

| Filter | valid | whole pos | event pos | wrong pos | switched pos | recovery pos | final pos | whole vel | event vel | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1 | 621.001 | 968.096 | 974.009 | 964.134 | 583.147 | 380.7 | 39.2471 | 47.3559 | 51.0388 |
| Huber-CKF-15D | 1 | 325.7 | 422.132 | 402.154 | 434.941 | 305.556 | 234.269 | 25.923 | 30.6793 | 33.3372 |
| StudentT-CKF-15D | 1 | 510.004 | 732.406 | 718.279 | 741.675 | 507.448 | 415.087 | 34.4234 | 40.3767 | 43.139 |
| VRF-Switch-CKF-15D | 1 | 164.816 | 41.7045 | 42.2198 | 41.3573 | 42.3531 | 39.3805 | 9.61461 | 9.60413 | 10.9977 |
| ROCRCKF-credGate-15D | 1 | 164.854 | 42.1057 | 42.6626 | 41.7303 | 42.281 | 37.7985 | 9.65077 | 9.70154 | 11.0401 |

### wrong_match_random_neighbor

- wrong association a->random nearby visible b, switch visible on the third SAR update
- event updates: 15, recovery updates: 15

| Filter | valid | whole pos | event pos | wrong pos | switched pos | recovery pos | final pos | whole vel | event vel | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1 | 870.447 | 1319.63 | 1140.48 | 1426.62 | 860.062 | 707.915 | 36.2938 | 55.1721 | 37.9358 |
| Huber-CKF-15D | 1 | 520.592 | 701.578 | 621.184 | 750.405 | 566.357 | 371.089 | 24.4547 | 36.7754 | 22.1071 |
| StudentT-CKF-15D | 1 | 711.794 | 1002.67 | 873.233 | 1080.38 | 765.377 | 614.621 | 30.1392 | 46.8679 | 24.8283 |
| VRF-Switch-CKF-15D | 1 | 165.011 | 53.1257 | 47.4613 | 56.5879 | 39.9869 | 38.5077 | 8.84952 | 9.86876 | 8.38123 |
| ROCRCKF-credGate-15D | 1 | 165.703 | 57.4619 | 51.3903 | 61.1757 | 43.5842 | 35.7603 | 8.97672 | 10.1007 | 8.59215 |

## 建模建议

- 如果实验目标是“错把 a 当成 b”，优先用离散关联状态或 fixed-lag multi-hypothesis 表达，而不是只调 `R`。
- 如果只想做鲁棒滤波压力测试，可把固定 `a -> b` 近似成均值偏移控制，把 random neighbor 近似成离散混合/厚尾控制。
- 如果研究的是每个匹配区自己的固定位置误差，才对应 per-area latent bias 增广；这和身份错配是相邻但不同的问题。
