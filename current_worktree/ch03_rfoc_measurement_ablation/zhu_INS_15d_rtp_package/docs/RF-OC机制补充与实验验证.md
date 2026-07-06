# RF-OC 机制补充与实验验证

本文档只补充 RF-SUF / RF-OC 的机制解释和实验验证逻辑，不替代原算法说明文档。重点是回答三个问题：

1. 为什么高维 CKF 中 RF-SUF 可能有帮助；
2. RF-SUF 后为什么还需要 OC 后验补偿；
3. 当前 SAR/INS 实验数据是否真的支撑上述解释。

为避免概念混乱，本文统一使用“协方差匹配变换”表述该线性点云变换。这里的核心是用线性变换让已有点云的样本协方差匹配目标协方差，同时尽量保留点云方向结构。

## 1. 来源论文定位

RF-SUF / RF-OC 的来源不是单篇论文，而是一条 sigma 点更新思想的发展线：

| 论文 | 场景 | 对本文算法的作用 | 不能直接归因的内容 |
|---|---|---|---|
| Cui 2017, *Improved Cubature Kalman Filter for GNSS/INS based on Transformation of Posterior Sigma-Points Error* | 高维 GNSS/INS，GNSS outage / 弱观测 | 后验 sigma 点误差变换；RF-SUF 的雏形；指出高维 CKF 的 non-local sampling 问题 | VB、2023 ROCRCKF 完整框架、SAR range-Doppler |
| Cui 2019, *On Sigma-point Update of Cubature Kalman Filter for GNSS/INS under GNSS-challenged Environment* | 车载 GNSS/INS，GNSS-challenged environment | 将 sigma-point update 发展为 NSUF 家族，区分 RCKF/TCKF/ArtCKF | 2023 的 OC-VB 组合、SAR 场景 |
| Cui 2021, *Improved high-degree cubature Kalman filter based on resampling-free sigma-point update framework...* | 航空 GNSS/INS，观测缺失，高维 HCKF | 明确使用 resampling-free SUF 概念，并讨论高维/高阶 CKF 下的作用边界 | 2023 ROCRCKF、SAR 几何权重 |
| Cui 2023, *Observability-Constrained Resampling-Free Cubature Kalman Filter for GNSS/INS with Measurement Outliers* | 车载 GNSS/INS，GNSS-challenged + measurement outliers | 将 RF-SUF、OC 后验点云重构和 VB outlier-aware 更新组合成 ROCRCKF | SAR range-Doppler 量测模型、本文的 GeomOC 权重 |

因此，本文 SAR/INS 算法可以引用 RF-SUF 和 OC-RCKF 的思想来源，但不能把 GNSS/INS 的量测模型、OC 权重设置、VB 异常模型原样说成适用于 SAR。

## 2. 协方差匹配变换

设已有中心化点云为

$$
\bar{\boldsymbol{\Xi}}_k,
\qquad
\operatorname{cov}(\bar{\boldsymbol{\Xi}}_k)=\mathbf{P}_{\mathrm{cloud},k}.
$$

若目标协方差为 \(\mathbf{P}_{\mathrm{target},k}\)，则协方差匹配变换写为

$$
\mathbf{T}_k
=
\mathbf{P}_{\mathrm{target},k}^{1/2}
\mathbf{P}_{\mathrm{cloud},k}^{-1/2},
\qquad
\boldsymbol{\Xi}_k^{\mathrm{matched}}
=
\mathbf{T}_k\bar{\boldsymbol{\Xi}}_k.
$$

它的目标是满足

$$
\operatorname{cov}
\left(
\boldsymbol{\Xi}_k^{\mathrm{matched}}
\right)
\approx
\mathbf{P}_{\mathrm{target},k}.
$$

这个操作不是随意改变协方差，也不是为了把协方差放大，而是让“继承下来的点云形状”和“滤波器递推得到的目标协方差”重新对齐。

## 3. RF-SUF 为什么可能在高维下有帮助

普通 CKF 在每个预测/更新周期只传递均值和协方差，下一帧重新从 \(\mathbf{P}_{k\mid k-1}\) 生成标准 cubature 点。对 15 维状态，标准三阶 CKF 点沿坐标轴分布，点到中心的距离含有 \(\sqrt{n}\) 因子。维度升高后，点云更容易呈现 non-local sampling，即 sigma 点离局部有效区域较远。

但本文 SAR 量测每帧只有 range 和 Doppler 两维：

$$
\mathbf{z}_k
=
h(\mathbf{p}_k,\mathbf{v}_k)
=
\begin{bmatrix}
r_k \\
f_{d,k}
\end{bmatrix}.
$$

这意味着状态是 15 维，单帧量测却是 2 维、非线性、局部低秩。RF-SUF 真正试图解决的问题不是“把预测协方差做得更大或更小”，而是：

> 在同一个 \(\mathbf{P}_{k\mid k-1}\) 下，继承上一帧后验点云经动力学传播后的方向结构，使这些点经过 SAR 非线性量测函数后，给出不同的 \(\mathbf{P}_{zz,k}\)、\(\mathbf{P}_{xz,k}\) 和 \(\mathbf{K}_k\) 估计。

所以，证明 RF-SUF 有机制作用时，不能只看 RMSE 变化，也不能只看预测协方差。关键证据应该是：

1. RF 点云和标准 CKF 点云都匹配同一个 \(\mathbf{P}_{k\mid k-1}\)；
2. 在同一 \(\hat{\mathbf{x}}_{k\mid k-1},\mathbf{P}_{k\mid k-1}\) 下，用高采样 Gaussian reference 近似非线性量测积分，检查 RF 点云是否比标准 CKF 点云更接近 reference；
3. 检查实际更新量是否更贴近真实先验误差方向，而不是只看最终 RMSE；
4. 若 reference 更接近但真实误差缩减指标不完全同步改善，应写成“统计积分证据支持、状态误差链条部分支持”，不能硬写成“RF 必然更优”。

## 4. RF-SUF 后为什么还需要 OC

RF-SUF-only 的后验点云重构若只以 \(\mathbf{P}_{k\mid k}\) 为目标，可能把某些弱几何或间接观测子空间压得过紧。OC 的做法是把量测噪声经过 Kalman 增益映射到状态空间后的不确定性按子空间补回：

$$
\Delta\mathbf{E}_k
=
\mathbf{W}_{\mathrm{OC},k}^{1/2}
\left(
\mathbf{K}_k\mathbf{R}_{\mathrm{used},k}\mathbf{K}_k^{T}
\right)
\mathbf{W}_{\mathrm{OC},k}^{1/2}.
$$

后验重构目标为

$$
\mathbf{A}_k^+
=
\mathbf{P}_{k\mid k}
+
\Delta\mathbf{E}_k.
$$

这里 \(w_{\mathrm{OC},i}=1\) 表示第 \(i\) 个状态维度完整接收这项补偿，\(w_{\mathrm{OC},i}=0\) 表示不接收。它不是说该维度“完全可观”，也不是无依据地放大协方差。

在 SAR range-Doppler 场景下，Doppler 对径向速度有直接敏感性：

$$
f_d
\propto
\mathbf{v}^{T}\mathbf{u}.
$$

所以速度子空间比姿态和 IMU 零偏更适合接收 \(\mathbf{K}\mathbf{R}\mathbf{K}^{T}\) 的补偿。但这不等价于三维速度单帧完全可观；完整三维速度可观性仍取决于航迹、视线几何、地标分布和多帧累积。

OC 的内部证据不能只看 \(\Delta\mathbf{E}_k\) 或 RMSE。更直接的检查是：

1. \(\mathbf{A}_k^+\) 是否确实在目标子空间提高后验点云 spread；
2. 使用 \(\mathbf{A}_k^+\) 进入下一帧后，位置/速度 NEES 是否更接近自由度 3；
3. 95% 椭球 coverage 是否更接近 0.95；
4. 若 NEES/coverage 未改善，则只能说“RMSE 有效”，不能说“一致性机制被证明”。

## 5. 几何自适应 OC 的边界

本文实现的 GeomOC 使用单帧 SAR 雅可比构造局部 Fisher 信息代理：

$$
\mathbf{J}_k
=
\mathbf{H}_k^{T}
\mathbf{R}_{\mathrm{used},k}^{-1}
\mathbf{H}_k.
$$

然后取 \(\operatorname{diag}(\mathbf{J}_k)\)，在位置块和速度块内分别归一化，生成动态 OC 权重。这样做的含义是：

> 当前 SAR 几何对哪个位置/速度维度更敏感，就让该维度更多接收 OC 补偿。

但它只是单帧局部几何敏感性代理，不是严格的多帧可观性矩阵，也不是 CRLB 全局下界证明。因此在论文表述里应写成“基于局部 Fisher 信息的几何敏感性权重”，而不是“证明该维度可观”。

## 6. 实验设置

正式机制补证实验为 [EXP-027](../experiment_history/artifacts/EXP-027/sar_rf_oc_mechanism_validation.md)。

| 项目 | 设置 |
|---|---|
| 蒙特卡洛次数 | 20 |
| 高采样 reference | 每个 SAR 更新帧 2048 个反对称 Gaussian 样本 |
| 场景 | clean SAR/INS，无粗差，无 VB |
| 状态维度 | 15 维误差状态 |
| 量测 | SAR range + Doppler |
| IMU 步长 | 0.01 s |
| SAR 步长 | 0.6 s |
| 仿真总时长 | 36 s |
| SAR 更新数 | 60 |
| 匹配区切换比例 | 0.800 |
| 平均切换数 | 48 / 60 SAR 更新 |
| range 噪声 | 3 m |
| Doppler 噪声 | 20 Hz |
| 波长 | 0.03 m |
| 地标标准差 | 8 m |
| 对比算法 | CKF、RF-SUF-only、RF-SUF+VelOC、RF-SUF+GeomOC |

实验图如下：

- [全程位置/速度 RMSE](../experiment_history/artifacts/EXP-027/sar_rf_oc_mechanism_validation_full_rmse.png)
- [RF 同协方差量测统计诊断](../experiment_history/artifacts/EXP-027/sar_rf_oc_mechanism_validation_rf_stats.png)
- [RF reference 准确性诊断](../experiment_history/artifacts/EXP-027/sar_rf_oc_mechanism_validation_rf_reference_accuracy.png)
- [更新方向真值诊断](../experiment_history/artifacts/EXP-027/sar_rf_oc_mechanism_validation_update_truth.png)
- [OC 后验补偿链条](../experiment_history/artifacts/EXP-027/sar_rf_oc_mechanism_validation_oc_chain.png)
- [OC NEES / coverage 一致性诊断](../experiment_history/artifacts/EXP-027/sar_rf_oc_mechanism_validation_oc_nees_coverage.png)
- [Fisher / pseudo-CRLB 局部几何代理](../experiment_history/artifacts/EXP-027/sar_rf_oc_mechanism_validation_fisher_crlb.png)

## 7. 实验结果

### 7.1 全程 RMSE

| 算法 | 位置 RMSE / m | 速度 RMSE / m/s |
|---|---:|---:|
| CKF | 413.263254 | 9.020507 |
| RF-SUF-only | 395.962864 | 9.729236 |
| RF-SUF+VelOC | 394.657318 | 8.031278 |
| RF-SUF+GeomOC | 393.645673 | 8.493771 |

现象层结论：

- RF-SUF-only 相对 CKF：位置提升 4.186%，速度下降 7.857%。
- VelOC 相对 RF-SUF-only：位置提升 0.330%，速度提升 17.452%。
- GeomOC 相对 VelOC：位置提升 0.256%，速度下降 5.759%。

RMSE 只说明最终误差变化，不能单独证明内部机制。下面的补证指标用于检查“为什么会这样”。

### 7.2 RF 补证：同协方差与 reference

同协方差检查如下：

| 算法 | 标准点云协方差误差 | 当前点云协方差误差 | \(P_{zz}\) 差异 | \(P_{xz}\) 差异 | \(K\) 差异 |
|---|---:|---:|---:|---:|---:|
| CKF | 1.910e-15 | 1.910e-15 | 0 | 0 | 2.244e-17 |
| RF-SUF-only | 1.773e-15 | 3.255e-05 | 1.321e-02 | 4.672e-03 | 2.180e-02 |
| RF-SUF+VelOC | 1.813e-15 | 3.196e-05 | 1.277e-02 | 4.453e-03 | 2.492e-02 |
| RF-SUF+GeomOC | 1.823e-15 | 3.496e-05 | 1.298e-02 | 4.638e-03 | 2.296e-02 |

这说明 RF 与标准 CKF 点云的差异不是由 \(\mathbf{P}_{k\mid k-1}\) 不匹配直接造成，而是在同一个预测协方差下，点云方向结构经过 SAR 非线性量测后给出了不同统计。

高采样 reference 对照如下。这里 reference 是数值近似，不是解析真值；它用于判断“有差异”是否更接近高采样非线性积分。

| 算法 | \(P_{zz}\) used/std err | \(P_{xz}\) used/std err | \(K\) used/std err | \(K\) better fraction | \(K\) gain |
|---|---:|---:|---:|---:|---:|
| CKF | 3.441e-02 / 3.441e-02 | 6.905e-03 / 6.905e-03 | 3.074e-02 / 3.074e-02 | 0.058 | -0.001 |
| RF-SUF-only | 6.156e-03 / 2.242e-02 | 2.064e-03 / 5.305e-03 | 1.088e-02 / 2.403e-02 | 0.980 | 0.854 |
| RF-SUF+VelOC | 5.695e-03 / 2.175e-02 | 2.262e-03 / 5.303e-03 | 1.023e-02 / 2.518e-02 | 0.986 | 0.830 |
| RF-SUF+GeomOC | 5.577e-03 / 2.180e-02 | 2.078e-03 / 5.311e-03 | 1.048e-02 / 2.225e-02 | 0.984 | 0.838 |

匹配区切换帧上，RF-SUF-only 的 \(K\) used/std err 为 \(1.297\times10^{-2}/2.940\times10^{-2}\)，better fraction 为 0.988。这说明在匹配区切换帧，RF 点云相对标准 CKF 点云更接近 reference 的趋势没有消失，反而更明显。

这部分能补上的逻辑链是：

1. RF 点云没有显著破坏 \(\mathbf{P}_{k\mid k-1}\)；
2. RF 点云经过 SAR 非线性量测后，\(\mathbf{P}_{zz}\)、\(\mathbf{P}_{xz}\)、\(\mathbf{K}\) 与标准 CKF 有差异；
3. 这些差异不是任意差异，而是在高采样 reference 口径下更接近数值积分结果。

这部分不能证明的是：RF 一定会让状态误差每个子空间都更小。状态误差还受真实误差方向、匹配区切换、几何和后验重构影响。

### 7.3 RF 补证：真实更新方向

用真实轨迹构造先验待修正误差：

$$
\mathbf{e}_{p,k}^{-}
=
\mathbf{p}_{k}^{\mathrm{true}}
-
\mathbf{p}_{k}^{-},
\qquad
\mathbf{e}_{v,k}^{-}
=
\mathbf{v}_{k}^{\mathrm{true}}
-
\mathbf{v}_{k}^{-}.
$$

再比较实际更新量

$$
\Delta\mathbf{p}_k
=
\mathbf{p}_{k}^{+}
-
\mathbf{p}_{k}^{-},
\qquad
\Delta\mathbf{v}_k
=
\mathbf{v}_{k}^{+}
-
\mathbf{v}_{k}^{-}.
$$

全部 SAR 更新帧结果如下：

| 算法 | pos cosine | pos projection | pos error reduction | vel cosine | vel projection | vel error reduction |
|---|---:|---:|---:|---:|---:|---:|
| CKF | 0.4819 | 0.1462 | 0.0704 | 0.3377 | 0.1004 | 0.0034 |
| RF-SUF-only | 0.5071 | 0.1507 | 0.0641 | 0.3749 | 0.1046 | 0.0062 |
| RF-SUF+VelOC | 0.3922 | 0.1723 | 0.0537 | 0.3386 | 0.1237 | 0.0307 |
| RF-SUF+GeomOC | 0.3824 | 0.2106 | 0.0524 | 0.3433 | 0.0985 | 0.0270 |

这部分结论要保守：

- RF-SUF-only 的位置 cosine 高于 CKF，但位置 error reduction 低于 CKF，因此“RF 的位置收益来自每次更新都更大幅缩小真实位置误差”这一强结论不成立。
- RF-SUF-only 的速度 cosine 和 velocity error reduction 均略高于 CKF，但全程速度 RMSE 仍差于 CKF。这说明速度 RMSE 变差不能简单归因于“RF 速度更新方向更差”，更可能和长时序协方差一致性、后验点云重构以及速度子空间累计误差有关。
- VelOC 的速度 error reduction 明显高于 RF-only，这与其速度 RMSE 改善方向一致。

因此，真实更新方向指标对 RF 的位置链条是“部分支持”，对“RF 速度更新方向更差”的解释则“不支持”。这正是补证实验需要保留下来的负面证据。

### 7.4 OC 补证：补偿链条与一致性

OC 补偿链条如下：

| 算法 | \(\Delta E_{\mathrm{pos}}\) | \(\Delta E_{\mathrm{vel}}\) | \(P_{k\mid k}\) 速度收缩比 | \(\mathbf{A}_k^+\) 速度收缩比 | \(P_{k\mid k}\) 位置收缩比 | \(\mathbf{A}_k^+\) 位置收缩比 |
|---|---:|---:|---:|---:|---:|---:|
| CKF | 0 | 0 | 0.851419 | 0.851419 | 0.821704 | 0.821704 |
| RF-SUF-only | 0 | 0 | 0.849205 | 0.849205 | 0.827950 | 0.827950 |
| RF-SUF+VelOC | 3.000e-10 | 2.287e+00 | 0.816547 | 0.882846 | 0.803129 | 0.803129 |
| RF-SUF+GeomOC | 1.275e+02 | 5.714e-01 | 0.842071 | 0.861553 | 0.787827 | 0.840925 |

一致性指标如下。NIS 自由度为 2；位置/速度 NEES 自由度为 3；95% coverage 越接近 0.95，说明后验协方差覆盖真实误差越一致。

| 算法 | NIS | NIS 95% | active NEES pos/vel | active 95% pos/vel | Pkk NEES pos/vel | Pkk 95% pos/vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF | 4.8486 | 0.715 | 26.6605 / 208.1055 | 0.329 / 0.216 | 26.6605 / 208.1055 | 0.329 / 0.216 |
| RF-SUF-only | 6.6341 | 0.630 | 52.2930 / 254.9016 | 0.295 / 0.201 | 52.2862 / 254.6655 | 0.295 / 0.202 |
| RF-SUF+VelOC | 2.8983 | 0.870 | 8.8976 / 28.9953 | 0.532 / 0.284 | 8.8967 / 30.9844 | 0.532 / 0.273 |
| RF-SUF+GeomOC | 2.4715 | 0.898 | 4.9964 / 49.6867 | 0.786 / 0.268 | 5.5811 / 52.2270 | 0.742 / 0.267 |

OC 这条链能补得比较完整：

1. VelOC 的 \(\Delta E_{\mathrm{vel}}=2.287\)，速度块收缩比由 \(0.816547\) 提高到 \(0.882846\)，说明补偿确实作用在速度子空间；
2. VelOC 的速度 NEES 从 RF-only 的 254.9016 降到 28.9953，速度 coverage 从 0.201 提高到 0.284；
3. VelOC active 后验相对未加 OC 的 \(P_{k\mid k}\) 也略有改善：速度 NEES \(28.9953 < 30.9844\)，coverage \(0.284 > 0.273\)；
4. 因此可以写“VelOC 改善了速度后验一致性”，但不能写成“已经达到理想一致性”，因为 NEES 仍明显大于 3，coverage 仍明显低于 0.95。

GeomOC 的位置一致性更好，位置 coverage 为 0.786，高于 VelOC 的 0.532；但速度 NEES 为 49.6867，速度 RMSE 也不如 VelOC。因此 GeomOC 不能写成当前更优方案，只能写成几何自适应权重候选。

### 7.5 Fisher / pseudo-CRLB 证据

| 算法 | 位置 rank | 速度 rank | 位置信息迹 | 速度信息迹 | 位置 pseudo-CRLB | 速度 pseudo-CRLB |
|---|---:|---:|---:|---:|---:|---:|
| CKF | 2.000 | 1.000 | 2.725e-02 | 1.475e+00 | 1.476e+02 | 2.370e+00 |
| RF-SUF-only | 2.000 | 1.000 | 2.725e-02 | 1.473e+00 | 1.476e+02 | 2.384e+00 |
| RF-SUF+VelOC | 2.000 | 1.000 | 2.724e-02 | 1.480e+00 | 1.477e+02 | 2.306e+00 |
| RF-SUF+GeomOC | 2.000 | 1.000 | 2.724e-02 | 1.478e+00 | 1.477e+02 | 2.317e+00 |

这组数据只用于单帧局部几何敏感性说明：

- 单帧 range + Doppler 对位置块的局部 rank 约为 2，对速度块的局部 rank 约为 1；
- Doppler 的速度信息迹更大，但主要对应径向速度方向；
- 不能说三维速度完全可观，只能说速度，尤其径向速度，有更直接的量测通道；
- pseudo-CRLB 这里只用于被观测子空间的局部几何代理，不代表严格全局 CRLB。

## 8. 证据审查

| 逻辑链 | 判定 | 关键数据 | 能证明什么 | 不能证明什么 |
|---|---|---|---|---|
| RF 点云是否更接近 reference | 支持 | K better 0.980，K gain 0.854，Pzz gain 0.616，Pxz gain 0.723 | RF 改善了 SAR 非线性统计积分近似 | reference 是数值近似，不是解析真值 |
| RF 位置收益是否来自更好的更新方向 | 部分支持 | pos reduction CKF/RF 0.0704/0.0641，pos cosine CKF/RF 0.4819/0.5071 | RF 修正方向更贴近真实先验位置误差 | 不能说明每次更新都更大幅缩小位置误差 |
| RF 速度子空间未稳定受益 | 不支持 | vel reduction CKF/RF 0.0034/0.0062，vel cosine CKF/RF 0.3377/0.3749 | 该指标不支持“RF 速度方向更差” | 不能解释 RF-only 全程速度 RMSE 变差的全部原因 |
| VelOC 是否改善速度后验一致性 | 支持 | vel NEES RF/VelOC 254.9016/28.9953，coverage RF/VelOC 0.201/0.284 | OC 明显改善速度子空间一致性 | 不能说明固定 VelOC 是全局最优权重 |
| OC 是否不是简单放大 | 支持 | VelOC active/Pkk vel NEES 28.9953/30.9844，coverage 0.284/0.273 | \(\mathbf{A}_k^+\) 相对 \(P_{k\mid k}\) 有一致性收益 | 不能说已经达到理想 coverage |
| GeomOC 是否可写成更优 | 不支持 | vel RMSE VelOC/GeomOC 8.031278/8.493771，vel NEES 28.9953/49.6867 | GeomOC 可解释几何分配 | 不能写成稳定优于 VelOC |

## 9. 最终结论

当前数据能支撑的结论是：

1. RF-SUF 的机制证据可以补上，但补上的主要是“非线性统计积分更接近高采样 reference”，不是“每个状态子空间误差都必然更小”。RF-only 的 \(K\) reference better fraction 为 0.980，K gain 为 0.854，这是比单纯 RMSE 更直接的内部证据。
2. RF-SUF-only 的位置 RMSE 相对 CKF 改善 4.186%，但真实更新方向指标只给出部分支持：位置 cosine 更高，位置 error reduction 更低。因此论文里应写“RF 改善量测统计积分并对应位置 RMSE 收益”，不要写成“每次位置更新方向都更优”。
3. RF-SUF-only 的速度 RMSE 差于 CKF，但内部更新方向指标并不支持“RF 速度方向更差”。更合理的表述是：RF 点云继承本身不保证速度子空间长期一致性，速度问题需要结合后验协方差覆盖、点云重构和多帧几何解释。
4. VelOC 的机制证据比较充分：它把 \(\mathbf{K}\mathbf{R}\mathbf{K}^{T}\) 的不确定性主要补到速度块，使速度块 \(\mathbf{A}_k^+\) 收缩比从 0.816547 提高到 0.882846，速度 NEES 从 254.9016 降到 28.9953，并带来 17.452% 的速度 RMSE 改善。
5. GeomOC 能解释几何敏感性权重如何分配到位置/速度，但当前结果不能写成优于固定 VelOC。它的位置一致性更好，速度一致性和速度 RMSE 不如 VelOC，所以只能写成候选方案。
6. Fisher / pseudo-CRLB 结果提醒论文表述要克制：SAR Doppler 对径向速度直接敏感，但不能写成三维速度单帧完全可观。
