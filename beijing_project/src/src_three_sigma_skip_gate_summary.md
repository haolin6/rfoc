# SRC 三 sigma 硬门控跳过更新诊断

- 生成时间：2026-05-25 15:32:05
- Monte Carlo：20 次。
- 门控定义：`CKF-3SigmaSkip-15D` 在 SAR 更新时计算 `sqrt(NIS)`；若 `sqrt(NIS) > 3`，直接跳过该次 SAR 更新，只保留预测。
- 对比算法：`CKF-15D`、`CKF-3SigmaSkip-15D`、`Huber-CKF-15D`、`ROCRCKF-credGate-15D`。
- 图像：`/Users/haolin6/Desktop/北京项目/src/src_three_sigma_skip_gate_diagnostic.png`

![three sigma skip gate](/Users/haolin6/Desktop/北京项目/src/src_three_sigma_skip_gate_diagnostic.png)

## clean

- 说明：clean reference
- 均值偏移：`[0; 0]`

| Filter | valid | whole p | whole v | final p | final v | outlier p | outlier v | recovery p | recovery v | clean gate | outlier gate | recovery gate |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 20 | 187.544 | 8.13483 | 42.1008 | 8.17563 | NaN | NaN | NaN | NaN | 0.000 | NaN | NaN |
| CKF-3SigmaSkip-15D | 20 | 209.691 | 10.3785 | 198.902 | 14.4244 | NaN | NaN | NaN | NaN | 0.355 | NaN | NaN |
| Huber-CKF-15D | 20 | 187.557 | 8.21331 | 41.4525 | 9.06796 | NaN | NaN | NaN | NaN | 0.000 | NaN | NaN |
| ROCRCKF-credGate-15D | 20 | 187.208 | 8.42718 | 36.5964 | 10.1089 | NaN | NaN | NaN | NaN | 0.253 | NaN | NaN |

## groupA_doppler

- 说明：Group A Doppler-dominant wrong-match proxy, [200;4500]
- 均值偏移：`[200; 4500]`

| Filter | valid | whole p | whole v | final p | final v | outlier p | outlier v | recovery p | recovery v | clean gate | outlier gate | recovery gate |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 20 | 724.861 | 117.861 | 421.275 | 48.253 | 1029.11 | 105.4 | 743.515 | 176.965 | 0.000 | 0.000 | 0.000 |
| CKF-3SigmaSkip-15D | 20 | 234.801 | 12.4088 | 294.969 | 17.9805 | 124.239 | 11.495 | 154.057 | 13.4844 | 0.400 | 1.000 | 0.657 |
| Huber-CKF-15D | 20 | 386.849 | 80.1575 | 238.509 | 23.2224 | 438.98 | 45.4794 | 398.951 | 100.413 | 0.000 | 0.000 | 0.000 |
| ROCRCKF-credGate-15D | 20 | 191.952 | 13.9012 | 44.3064 | 10.3897 | 56.4102 | 11.2667 | 67.9732 | 16.0478 | 0.293 | 1.000 | 0.617 |

## groupB_range

- 说明：Group B range-dominant wrong-match proxy, [1000;300]
- 均值偏移：`[1000; 300]`

| Filter | valid | whole p | whole v | final p | final v | outlier p | outlier v | recovery p | recovery v | clean gate | outlier gate | recovery gate |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 20 | 1089.86 | 48.0397 | 507.541 | 18.4308 | 1471.38 | 51.8644 | 1277.3 | 59.7781 | 0.000 | 0.000 | 0.000 |
| CKF-3SigmaSkip-15D | 20 | 234.801 | 12.4088 | 294.969 | 17.9805 | 124.239 | 11.495 | 154.057 | 13.4844 | 0.400 | 1.000 | 0.657 |
| Huber-CKF-15D | 20 | 681.727 | 35.8572 | 401.303 | 8.95552 | 814.759 | 35.9577 | 838.565 | 46.7126 | 0.000 | 0.000 | 0.000 |
| ROCRCKF-credGate-15D | 20 | 195.552 | 14.4251 | 52.9923 | 9.75443 | 87.8094 | 15.7333 | 73.3746 | 15.8441 | 0.382 | 1.000 | 0.937 |

## groupC_both

- 说明：Group C dual-channel wrong-match proxy, [1000;4500]
- 均值偏移：`[1000; 4500]`

| Filter | valid | whole p | whole v | final p | final v | outlier p | outlier v | recovery p | recovery v | clean gate | outlier gate | recovery gate |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 20 | 1777.56 | 125.174 | 454.544 | 40.7785 | 2361.85 | 109.43 | 2197.49 | 180.409 | 0.000 | 0.000 | 0.000 |
| CKF-3SigmaSkip-15D | 20 | 234.801 | 12.4088 | 294.969 | 17.9805 | 124.239 | 11.495 | 154.057 | 13.4844 | 0.400 | 1.000 | 0.657 |
| Huber-CKF-15D | 20 | 744.185 | 107.64 | 185.83 | 26.7509 | 977.269 | 73.2478 | 950.163 | 133.39 | 0.000 | 0.000 | 0.000 |
| ROCRCKF-credGate-15D | 20 | 199.011 | 16.5005 | 61.6516 | 9.91888 | 90.1211 | 14.2634 | 94.2121 | 17.4335 | 0.343 | 1.000 | 0.743 |

## 结论

1. 这个实验检验的是“只要一层三 sigma 门控并跳过 SAR 更新，是否足以替代 credGate”。
2. `CKF-3SigmaSkip-15D` 的 gate rate 可直接理解为跳过 SAR 更新的比例；`ROCRCKF-credGate-15D` 的 gate rate 是启用可信门控 / VB-R 的比例，不等同于丢弃量测。
3. 若三 sigma 在 outlier 和 recovery 都接近 credGate，说明当前强错配主要靠拒绝异常创新即可；若 recovery 明显更差，则说明 credGate 的“降权但不完全丢弃”和持续保守化仍有作用。

## 本轮直接判读

1. 三 sigma 硬门控能显著压住强错配：三组错配的 outlier position 都被压到 `124.239 m`，远好于 CKF 的 `1029.11 / 1471.38 / 2361.85 m`。
2. 但它不能等价替代 credGate：credGate 三组 outlier position 为 `56.4102 / 87.8094 / 90.1211 m`，recovery position 为 `67.9732 / 73.3746 / 94.2121 m`，仍明显优于三 sigma 硬跳过的 `124.239 m` 和 `154.057 m`。
3. 最大问题是 clean 误拒绝：三 sigma clean gate rate 为 `0.355`，导致 clean whole/final position 从 CKF 的 `187.544 / 42.1008 m` 变成 `209.691 / 198.902 m`。这说明当前 SRC 量测模型下，简单 `sqrt(NIS)>3` 会把不少正常 SAR 更新也丢掉。
4. 因此结论不是“只要门控就够了”，而是“强错配下硬门控是有效下限，但需要更聪明的门控策略”：至少需要 warmup、滑窗/相对基线、恢复段处理，或者从硬丢弃改成降权。
