# SRC 三 sigma 粗差窗口算法筛选结论

- 日期: 2026-05-13
- 场景: `src/main.m` 几何, 50 个 `greedy_rec` 离线匹配区
- 量测设置: `measurement_scenario=outlier_only`, `outlier_model=variance_burst`, `outlier_sigma_scale=3.0`, `outlier_mean_shift=[0;0]`
- 基线: `CKF-15D`
- 主要验证: 20 次 Monte Carlo, SAR 更新帧分为 clean / outlier / recovery

## 联网筛选依据

本轮检索优先看能够处理非高斯厚尾量测或离群量测的 CKF/SRCKF 家族:

1. Huber M-estimation SRCKF: 文献明确针对 CKF/SRCKF 在 measurement outlier 或 contaminated distribution 下退化的问题, 用 Huber M 估计重构量测更新。
2. Student-t robust filtering / cubature filtering: Student-t 厚尾似然可把大创新解释为尾部分布, 避免直接按高斯二范数过度相信异常量测。
3. 最大相关熵 CKF: MCC 用非二次代价抑制大残差, 文献中常用于 outlier 和未知量测噪声协方差。
4. Gaussian-Student-t mixture / VB: 用高斯和厚尾分量的混合概率适应非平稳粗差, 理论上比固定 Student-t 更适合“有时干净、有时粗差”的窗口型量测。

参考来源:

- Li et al., Robust square-root cubature Kalman filter based on Huber's M-estimation methodology: https://doi.org/10.1177/0954410014548698
- Roth et al., Robust Bayesian Filtering and Smoothing Using Student's t Distribution: https://arxiv.org/abs/1703.02428
- Gu et al., Adaptive maximum correntropy cubature Kalman filter: https://doi.org/10.1177/01423312241229039
- Wu et al., Robust SCKF with Gaussian-Student's t mixture and VB: https://doi.org/10.23919/CCC63176.2024.10662182
- Shui et al., Robust Student's t-based cubature information filter: https://doi.org/10.1155/2020/7075037

## 本包新增和测试过的候选

已加入共享 15D 滤波入口的可复用候选:

- `StudentT-CKF-15D`: 逐通道 Student-t/Cauchy 量测软降权。
- `StudentT-RFOC-CKF-15D`: Student-t 量测软降权 + RFOC sigma propagation / observability constraint。
- `Huber-RFOC-CKF-15D`: Huber 逐通道软降权 + RFOC sigma propagation / observability constraint。
- `CKF-OutputSmooth-15D`: CKF 输出后的固定滞后多项式平滑。5 次烟测只给出极小 whole position 改善, 但 final / recovery / velocity 变差, 不作为主候选。
- `HuberPos-RFOCVel-Fusion-15D`: 两滤波器组件融合, position 取 `Huber-CKF`, velocity 取 `RCKF-RFOC`。它不是 oracle 窗口算法, 也不是单纯放大 R, 但牺牲了单一状态协方差的一致性。

另外用临时 registry override 测过:

- `CKF-known3sigmaR-15D`: oracle 控制, 已知三 sigma 窗口时把量测噪声放大为 9R。
- `Huber-RFOC-c0.8 / c1.5 / c2.5`: Huber 阈值扫描。
- `HuberRange-* / HuberDoppler-*`: 只对 range 或只对 Doppler 通道做 Huber。

## 关键 20 次 MC 结果

### 控制上界: 已知窗口 9R 也不能稳定赢

结果文件: `src_retained_filter_rmse_summary_oracle_known3sigmaR_mc20.md`

| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.824 | 8.12027 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| CKF-known3sigmaR-15D | 187.832 | 8.37506 | 38.2574 | 7.52852 | 45.2103 | 8.20772 |

判读: 即使用真实窗口做 9R, 也只改善 recovery position, 其余全程和窗口速度/位置多为变差。因此这个场景不是“把 R 放大就稳定收益”的问题, 后续所有 R 膨胀/厚尾降权方案都必须防止过度解释。

### 稳定位置收益: Huber-CKF

结果文件: `src_retained_filter_rmse_summary_huber_rfoc_sigma3_mc20.md`

| Filter | whole pos | final pos | clean pos | outlier pos | recovery pos |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 187.824 | 42.1312 | 154.790 | 37.6372 | 46.9724 |
| Huber-CKF-15D | 187.777 | 41.2060 | 154.752 | 37.2688 | 46.4980 |

判读: `Huber-CKF-15D` 在位置 RMSE 的 whole / final / clean / outlier / recovery 五个口径都小于 CKF, 是本轮最可靠的“位置稳定收益”算法。代价是速度 RMSE 变差, 不能写成位置和速度全指标统治。

### 全程 p/v 更均衡: Huber-RFOC-c2.5, 但不是窗口位置赢家

结果文件: `src_retained_filter_rmse_summary_huber_rfoc_c_sweep_sigma3_mc20.md`

| Filter | whole pos | whole vel | final pos | final vel | outlier pos | outlier vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.824 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 |
| Huber-RFOC-c2.5-15D | 187.632 | 7.96889 | 42.1429 | 8.08959 | 39.6742 | 6.57235 |

判读: 若只看 whole position / whole velocity / final velocity, `Huber-RFOC-c2.5` 更均衡; 但 outlier / recovery position 变差, 所以不能作为“三 sigma 窗口位置稳定收益”的主算法。

### 加入 credGate 的全程 RMSE 对比

结果文件: `src_retained_filter_rmse_summary_huber_credgate_sigma3_mc20.md`
全程 RMSE 图: `src_retained_filter_rmse_all_huber_credgate_sigma3_mc20.png`

| Filter | whole pos | whole vel | final pos | final vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.824 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-CKF-15D | 187.777 | 8.24657 | 41.2060 | 9.08363 | 37.2688 | 7.12024 | 46.4980 | 7.98748 |
| Huber-RFOC-c2.5-15D | 187.632 | 7.96889 | 42.1429 | 8.08959 | 39.6742 | 6.57235 | 47.6626 | 7.42144 |
| ROCRCKF-credGate-15D | 187.736 | 8.57096 | 34.3962 | 10.0763 | 45.2840 | 7.67829 | 47.9371 | 8.15285 |

判读: `credGate` 的最终位置误差最低, 但 outlier / recovery 分段和速度指标明显不如 CKF 与 Huber 系列。它更像“末端位置拉回来”的算法, 不是三 sigma 方差窗口内的稳定鲁棒收益算法。

### 换结构后的主候选: HuberPos-RFOCVel-Fusion

结果文件: `src_retained_filter_rmse_summary_component_fusion_credgate_oracle9r_sigma3_mc20.md`
全程 RMSE 图: `src_retained_filter_rmse_all_component_fusion_credgate_oracle9r_sigma3_mc20.png`

| Filter | whole pos | whole vel | final pos | final vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF-15D | 187.824 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber-CKF-15D | 187.777 | 8.24657 | 41.2060 | 9.08363 | 37.2688 | 7.12024 | 46.4980 | 7.98748 |
| RCKF-RFOC-15D | 187.649 | 7.94735 | 42.0418 | 7.94444 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| HuberPos-RFOCVel-Fusion-15D | 187.777 | 7.94735 | 41.2060 | 7.94444 | 37.2688 | 6.55978 | 46.4980 | 7.39053 |
| ROCRCKF-credGate-15D | 187.736 | 8.57096 | 34.3962 | 10.0763 | 45.2840 | 7.67829 | 47.9371 | 8.15285 |
| Oracle CKF known 3sigma window 9R | 187.832 | 8.37506 | 42.1842 | 8.39334 | 38.2574 | 7.52852 | 45.2103 | 8.20772 |

判读: 单滤波器里 `Huber-CKF` 和 `RCKF-RFOC` 各自只赢一半指标; 前者 position 稳, 后者 velocity 稳。组件融合后, whole / final / outlier / recovery 的 position 和 velocity 都低于 CKF, 且不需要已知粗差窗口。唯一没有同时赢的是 clean velocity: `8.12437` vs CKF `8.09575`, 差距很小但应保留为风险。

## 结论

1. 如果允许组件式输出融合, 当前推荐 `HuberPos-RFOCVel-Fusion-15D`。它在 20 次 MC 下的 whole / final / outlier / recovery 的 position 和 velocity 都优于 CKF, 且优于 oracle 已知窗口 9R 的整体稳定性。
2. 如果必须坚持单个滤波器闭环输出, 当前没有找到全指标统治 CKF 的算法。`Huber-CKF-15D` 是最稳的位置算法, `RCKF-RFOC-15D` 是最稳的全程/末端速度算法。
3. `credGate` 不适合作为三 sigma 方差窗口的主算法。它 final position 最好, 但窗口段位置和速度损失太大。
4. Oracle 9R 控制失败仍然成立: 这个场景不是“把已知粗差窗口的 R 放大”就能稳定收益的问题。

## 建议下一步

如果后续目标仍是三 sigma 方差窗口的全指标收益, 下一步不要继续优先堆鲁棒降权, 而应检查 range/Doppler 在当前几何下对位置和速度误差的实际敏感性, 尤其是为什么减少量测权重会改善位置却损害速度。
