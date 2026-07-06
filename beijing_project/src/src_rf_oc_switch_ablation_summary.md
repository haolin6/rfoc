# SRC RF/OC 2x2 开关消融

- 生成时间：2026-05-12 01:50:30
- 评测场景：`src/main.m` 几何，50 个 `greedy_rec` 离线匹配区，20 次 Monte Carlo。
- 开关：RF=`force_resampling_free`，OC=`force_observability_constraint`。
- 家族：`CKF-core` 不启用 VB/credGate；`ROCRCKF-credGate` 保留 VB/credGate，只覆盖 RF/OC。
- clean 使用 whole RMSE 判读；粗差场景使用 outlier-phase RMSE 判读。

## clean

- 说明：clean reference

| Family | Switch | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---|---:|---:|---:|---:|---:|---:|
| CKF-core | RF0 OC0 | 187.544 | 8.13483 | 187.544 | 8.13483 | NaN | NaN |
| CKF-core | RF1 OC0 | 187.544 | 8.13483 | 187.544 | 8.13483 | NaN | NaN |
| CKF-core | RF0 OC1 | 187.303 | 7.95961 | 187.303 | 7.95961 | NaN | NaN |
| CKF-core | RF1 OC1 | 187.303 | 7.95961 | 187.303 | 7.95961 | NaN | NaN |
| ROCRCKF-credGate | RF0 OC0 | 187.208 | 8.42718 | 187.208 | 8.42718 | NaN | NaN |
| ROCRCKF-credGate | RF1 OC0 | 187.208 | 8.42718 | 187.208 | 8.42718 | NaN | NaN |
| ROCRCKF-credGate | RF0 OC1 | 187.208 | 8.42718 | 187.208 | 8.42718 | NaN | NaN |
| ROCRCKF-credGate | RF1 OC1 | 187.208 | 8.42718 | 187.208 | 8.42718 | NaN | NaN |

| Family | baseline pos | RF-only improvement | OC-only improvement | RF+OC improvement | OC marginal after RF |
|---|---:|---:|---:|---:|---:|
| CKF-core | 187.544 | 0 | 0.240909 | 0.240909 | 0.240909 |
| ROCRCKF-credGate | 187.208 | 0 | 0 | 0 | 0 |

说明：improvement 为正表示 target position RMSE 下降；为负表示变差。开关顺序为 RF0 OC0 / RF1 OC0 / RF0 OC1 / RF1 OC1。

## variance_sigma3

- 说明：zero-mean variance burst, sigma x3

| Family | Switch | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---|---:|---:|---:|---:|---:|---:|
| CKF-core | RF0 OC0 | 37.6372 | 6.96134 | 187.824 | 8.12027 | 46.9724 | 7.82751 |
| CKF-core | RF1 OC0 | 37.6372 | 6.96134 | 187.824 | 8.12027 | 46.9724 | 7.82751 |
| CKF-core | RF0 OC1 | 39.9396 | 6.55978 | 187.649 | 7.94735 | 47.8167 | 7.39053 |
| CKF-core | RF1 OC1 | 39.9396 | 6.55978 | 187.649 | 7.94735 | 47.8167 | 7.39053 |
| ROCRCKF-credGate | RF0 OC0 | 45.284 | 7.67829 | 187.736 | 8.57096 | 47.9371 | 8.15285 |
| ROCRCKF-credGate | RF1 OC0 | 45.284 | 7.67829 | 187.736 | 8.57096 | 47.9371 | 8.15285 |
| ROCRCKF-credGate | RF0 OC1 | 45.284 | 7.67829 | 187.736 | 8.57096 | 47.9371 | 8.15285 |
| ROCRCKF-credGate | RF1 OC1 | 45.284 | 7.67829 | 187.736 | 8.57096 | 47.9371 | 8.15285 |

| Family | baseline pos | RF-only improvement | OC-only improvement | RF+OC improvement | OC marginal after RF |
|---|---:|---:|---:|---:|---:|
| CKF-core | 37.6372 | 0 | -2.30244 | -2.30244 | -2.30244 |
| ROCRCKF-credGate | 45.284 | 0 | 0 | 0 | 0 |

说明：improvement 为正表示 target position RMSE 下降；为负表示变差。开关顺序为 RF0 OC0 / RF1 OC0 / RF0 OC1 / RF1 OC1。

## mean_shift_range_r50

- 说明：range-only mean shift, +50 m

| Family | Switch | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---|---:|---:|---:|---:|---:|---:|
| CKF-core | RF0 OC0 | 51.3539 | 8.97796 | 189.303 | 9.78484 | 54.2989 | 10.4731 |
| CKF-core | RF1 OC0 | 51.3539 | 8.97796 | 189.303 | 9.78484 | 54.2989 | 10.4731 |
| CKF-core | RF0 OC1 | 90.4012 | 8.4349 | 193.821 | 8.85643 | 70.9396 | 9.09639 |
| CKF-core | RF1 OC1 | 90.4012 | 8.4349 | 193.821 | 8.85643 | 70.9396 | 9.09639 |
| ROCRCKF-credGate | RF0 OC0 | 35.8849 | 7.85638 | 186.863 | 8.75933 | 44.2366 | 8.49733 |
| ROCRCKF-credGate | RF1 OC0 | 35.8849 | 7.85638 | 186.863 | 8.75933 | 44.2366 | 8.49733 |
| ROCRCKF-credGate | RF0 OC1 | 35.8849 | 7.85638 | 186.863 | 8.75933 | 44.2366 | 8.49733 |
| ROCRCKF-credGate | RF1 OC1 | 35.8849 | 7.85638 | 186.863 | 8.75933 | 44.2366 | 8.49733 |

| Family | baseline pos | RF-only improvement | OC-only improvement | RF+OC improvement | OC marginal after RF |
|---|---:|---:|---:|---:|---:|
| CKF-core | 51.3539 | 0 | -39.0473 | -39.0473 | -39.0473 |
| ROCRCKF-credGate | 35.8849 | 0 | 0 | 0 | 0 |

说明：improvement 为正表示 target position RMSE 下降；为负表示变差。开关顺序为 RF0 OC0 / RF1 OC0 / RF0 OC1 / RF1 OC1。

## mean_shift_doppler_d333

- 说明：doppler-only mean shift, +333 in doppler channel

| Family | Switch | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---|---:|---:|---:|---:|---:|---:|
| CKF-core | RF0 OC0 | 156.641 | 11.2713 | 230.484 | 13.971 | 186.499 | 19.3784 |
| CKF-core | RF1 OC0 | 156.641 | 11.2713 | 230.484 | 13.971 | 186.499 | 19.3784 |
| CKF-core | RF0 OC1 | 131.902 | 10.2489 | 208.428 | 14.3908 | 115.473 | 19.8091 |
| CKF-core | RF1 OC1 | 131.902 | 10.2489 | 208.428 | 14.3908 | 115.473 | 19.8091 |
| ROCRCKF-credGate | RF0 OC0 | 77.37 | 15.1389 | 193.999 | 14.6652 | 58.9369 | 14.768 |
| ROCRCKF-credGate | RF1 OC0 | 77.37 | 15.1389 | 193.999 | 14.6652 | 58.9369 | 14.768 |
| ROCRCKF-credGate | RF0 OC1 | 77.37 | 15.1389 | 193.999 | 14.6652 | 58.9369 | 14.768 |
| ROCRCKF-credGate | RF1 OC1 | 77.37 | 15.1389 | 193.999 | 14.6652 | 58.9369 | 14.768 |

| Family | baseline pos | RF-only improvement | OC-only improvement | RF+OC improvement | OC marginal after RF |
|---|---:|---:|---:|---:|---:|
| CKF-core | 156.641 | 0 | 24.7396 | 24.7396 | 24.7396 |
| ROCRCKF-credGate | 77.37 | 0 | 0 | 0 | 0 |

说明：improvement 为正表示 target position RMSE 下降；为负表示变差。开关顺序为 RF0 OC0 / RF1 OC0 / RF0 OC1 / RF1 OC1。

## mean_shift_r50_d333

- 说明：range and doppler mean shift, +50 m and +333 Hz-equivalent channel value

| Family | Switch | target pos | target vel | whole pos | whole vel | recovery pos | recovery vel |
|---|---|---:|---:|---:|---:|---:|---:|
| CKF-core | RF0 OC0 | 197.933 | 12.216 | 248.441 | 15.4492 | 219.649 | 21.6559 |
| CKF-core | RF1 OC0 | 197.933 | 12.216 | 248.441 | 15.4492 | 219.649 | 21.6559 |
| CKF-core | RF0 OC1 | 200.264 | 11.8842 | 227.454 | 15.3657 | 148.057 | 21.4003 |
| CKF-core | RF1 OC1 | 200.264 | 11.8842 | 227.454 | 15.3657 | 148.057 | 21.4003 |
| ROCRCKF-credGate | RF0 OC0 | 80.0753 | 16.1273 | 193.618 | 15.2846 | 57.1691 | 16.0154 |
| ROCRCKF-credGate | RF1 OC0 | 80.0753 | 16.1273 | 193.618 | 15.2846 | 57.1691 | 16.0154 |
| ROCRCKF-credGate | RF0 OC1 | 80.0753 | 16.1273 | 193.618 | 15.2846 | 57.1691 | 16.0154 |
| ROCRCKF-credGate | RF1 OC1 | 80.0753 | 16.1273 | 193.618 | 15.2846 | 57.1691 | 16.0154 |

| Family | baseline pos | RF-only improvement | OC-only improvement | RF+OC improvement | OC marginal after RF |
|---|---:|---:|---:|---:|---:|
| CKF-core | 197.933 | 0 | -2.33113 | -2.33113 | -2.33113 |
| ROCRCKF-credGate | 80.0753 | 0 | 0 | 0 | 0 |

说明：improvement 为正表示 target position RMSE 下降；为负表示变差。开关顺序为 RF0 OC0 / RF1 OC0 / RF0 OC1 / RF1 OC1。

## 总体判读

1. SRC 新匹配区选择场景下，RF-only 在本轮 5 个代表场景中没有改变 target position RMSE；不能把 SRC 结果中的收益写成 RF 单独贡献。
2. CKF-core 中实际改变结果的是 OC 开关，且方向强烈依赖粗差类型：range-only 和 sigma3 下会恶化 target position，Doppler-only 下改善明显，双通道强偏移下 outlier position 略差但 recovery position 明显改善。
3. ROCRCKF-credGate 家族中，RF/OC 四种开关在本轮表格精度下给出相同 RMSE；因此当前 SRC mean-shift 收益不能归因于 RF/OC。结合后续 VB-R/credGate 分层消融，应优先归因于 credGate 的可信门控；VB-R 形态和分通道 mask 属于次要且场景依赖的测量侧因素。
4. 文档口径应写成：RF/OC 是 ROCRCKF 理论文献模块；旧 zhu_INS 固定选点消融支持 RF 贡献，SRC 新匹配区消融显示 RF/OC 对当前主算法收益不是主导因素，两者是场景和实现口径差异，不是逻辑冲突。
