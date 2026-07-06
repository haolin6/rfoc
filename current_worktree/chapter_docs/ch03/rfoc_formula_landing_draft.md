# 第 3 章 RFOC 能力边界公式落版草稿

更新时间：2026-07-05

本文档把 `rfoc_writing_evidence_index.md` 中的公式建议整理成可放入论文正文的公式草稿。编号仍为占位编号，正式写作时按论文模板统一重编号。

## 1. 状态与量测模型

15 维 INS 误差状态采用：

```math
\delta x_k =
\begin{bmatrix}
\delta p_k^T & \delta v_k^T & \delta \theta_k^T &
\delta b_{g,k}^T & \delta b_{a,k}^T
\end{bmatrix}^T .
\tag{3-x1}
```

其中，`\delta p_k`、`\delta v_k`、`\delta \theta_k`、`\delta b_{g,k}`、`\delta b_{a,k}` 分别表示位置误差、速度误差、姿态误差、陀螺零偏误差和加速度计零偏误差。

雷达三维位置类量测写为：

```math
z_k =
\begin{bmatrix}
\rho_k & \theta_k & \phi_k
\end{bmatrix}^T + n_k,
\quad n_k \sim \mathcal{N}(0,R_k),
\tag{3-x2}
```

```math
\rho_k = \|p_k-r_k\|,
\quad
\theta_k = \operatorname{atan2}(p_{y,k}-r_{y,k},p_{x,k}-r_{x,k}),
```

```math
\phi_k =
\operatorname{atan2}
\left(
p_{z,k}-r_{z,k},
\sqrt{(p_{x,k}-r_{x,k})^2+(p_{y,k}-r_{y,k})^2}
\right).
\tag{3-x3}
```

为分析速度量测通道边界，`range+Doppler` 或 `rho/rhodot` 量测写为：

```math
z^{rd}_k =
\begin{bmatrix}
\rho_k & \dot{\rho}_k
\end{bmatrix}^T + n^{rd}_k,
\tag{3-x4}
```

```math
\dot{\rho}_k =
\frac{(p_k-r_k)^T(v_k-v_{r,k})}{\|p_k-r_k\|}.
\tag{3-x5}
```

当前第 3 章原始场景主要使用式 (3-x2) 到式 (3-x3)。RF10/RF12 等边界放宽实验使用式 (3-x4) 到式 (3-x5)，其作用是验证 `range+Doppler` 统计结构是否比 `rho/theta/phi` 更容易激活 RF 点云继承。

## 2. RF-SUF 与 CKF 点云统计

标准 CKF 在预测协方差 `P^-_k` 上重新生成 cubature 点：

```math
X^{-}_{\mathrm{CKF},k,i}
= \hat{x}^{-}_k + S^{-}_k \xi_i,
\quad
S^{-}_k(S^{-}_k)^T=P^{-}_k .
\tag{3-x6}
```

RF-SUF 则保留上一拍后验点云并经过动力学传播：

```math
X^{-}_{\mathrm{RF},k,i}
= f\!\left(X^{+}_{\mathrm{RF},k-1,i}\right).
\tag{3-x7}
```

两者可以具有接近的预测均值和协方差，但点云方向结构不同。因此，第 3 章不只比较 RMSE，还比较该点云结构进入量测统计后的 `P_{zz}`、`P_{xz}` 和 `K`。

对任意一组预测点云 `X^-_{k,i}`，量测点为：

```math
Z_{k,i}=h(X^-_{k,i}).
\tag{3-x8}
```

量测均值、量测协方差和状态-量测互协方差估计为：

```math
\bar{z}_k = \sum_i w_i Z_{k,i},
\tag{3-x9}
```

```math
P_{zz,k} =
\sum_i w_i (Z_{k,i}-\bar{z}_k)(Z_{k,i}-\bar{z}_k)^T,
\tag{3-x10}
```

```math
P_{xz,k} =
\sum_i w_i (X^-_{k,i}-\hat{x}^{-}_k)(Z_{k,i}-\bar{z}_k)^T.
\tag{3-x11}
```

Kalman 增益为：

```math
K_k = P_{xz,k}(P_{zz,k}+R_k)^{-1}.
\tag{3-x12}
```

这组公式对应正文中的机制链：

```text
后验点云传播形状 -> Pzz/Pxz/K 统计响应 -> reference K 误差 -> RMSE/NEES/coverage
```

## 3. Reference 误差与机制指标

设 high-sample reference 对应的 Kalman gain 为 `K^{ref}_k`，RF-SUF used 点云得到的增益为 `K^{used}_k`，标准 CKF 重采样点云得到的增益为 `K^{std}_k`。本文用相对 Frobenius 误差衡量两者到 reference 的距离：

```math
e^{used}_{K,k}
=
\frac{\|K^{used}_k-K^{ref}_k\|_F}
{\|K^{ref}_k\|_F},
\quad
e^{std}_{K,k}
=
\frac{\|K^{std}_k-K^{ref}_k\|_F}
{\|K^{ref}_k\|_F}.
\tag{3-x13}
```

`P_{zz}` 和 `P_{xz}` 的 reference 误差定义同理。机制筛选主要使用：

```math
\mathrm{Kbetter}
=
\frac{1}{N_u}\sum_{k=1}^{N_u}
\mathbf{1}\left(e^{used}_{K,k}<e^{std}_{K,k}\right),
\tag{3-x14}
```

```math
\mathrm{Kgain}
=
\frac{1}{N_u}\sum_{k=1}^{N_u}
\frac{e^{std}_{K,k}-e^{used}_{K,k}}
{e^{std}_{K,k}}.
\tag{3-x15}
```

其中 `N_u` 为有效更新次数。若 `Kbetter` 和 `Kgain` 同时为正且超过筛选线，说明 RF 点云在当前量测统计中比标准 CKF 点云更接近 reference。若二者未改善，即使 RMSE 或 coverage 有变化，也不能直接归因于 RF-SUF。

## 4. OC 补偿形式

OC 补偿采用：

```math
\Delta E_k =
W_k^{1/2} K_k R_k K_k^T W_k^{1/2},
\tag{3-x16}
```

```math
P^{+}_{OC,k}=P^{+}_{k}+\Delta E_k.
\tag{3-x17}
```

其中 `W_k` 是状态维度上的 OC 权重矩阵。Cui 2023 的 GNSS/INS 原设定中，position / velocity 权重大于 1，attitude / sensor biases 权重为 0。当前 `rho/theta/phi` 场景中，位置单帧近全可观，因此不能直接照搬该权重。实验中 `WeakVelOC`、`IndirectOC`、`PaperPVOC` 和 `NonPVOC` 均设置了 CKF+OC-like 控制，用于判断收益来自 RF 点云继承还是单纯协方差补偿。

## 5. Fisher / pseudo-CRLB 代理

单帧线性化 Fisher 信息可写为：

```math
I_{1,k}=H_k^T R_k^{-1}H_k.
\tag{3-x18}
```

对简化的 `[p^T,v^T]^T` 代理状态，多帧累计信息写为：

```math
I_N=\sum_{k=1}^{N} J_k^T R_k^{-1}J_k.
\tag{3-x19}
```

其中 `J_k` 是第 `k` 帧量测对初始位置和速度代理状态的雅可比。pseudo-CRLB 代理取累计 Fisher 信息矩阵或其子块逆矩阵的 trace：

```math
\mathrm{pCRLB}_{p}=\operatorname{tr}\left(I_{N,p}^{-1}\right),
\quad
\mathrm{pCRLB}_{v}=\operatorname{tr}\left(I_{N,v}^{-1}\right).
\tag{3-x20}
```

该指标只用于说明 `rho/theta/phi` 单帧不直接给出速度信息，而多帧动态传播可以间接累积速度信息。它不能单独证明 RFOC 有效；RFOC 是否有效仍需回到式 (3-x13) 到式 (3-x15) 的 reference 机制指标，以及 RMSE/NEES/coverage 性能指标。

## 6. 与当前实验结论的对应关系

| 公式组 | 对应实验结论 | 写作边界 |
| --- | --- | --- |
| 式 (3-x2)-(3-x5) | `rho/theta/phi`、`rhodot`、`range+Doppler` 量测通道边界 | 量测形式变化必须重新验证，不能直接迁移 SAR 正例 |
| 式 (3-x6)-(3-x12) | RF 点云形状必须进入 `Pzz/Pxz/K` 才有意义 | RF 点云变形不是充分条件 |
| 式 (3-x13)-(3-x15) | RF09 负例、SAR 正例、RF10 机制苗头 | 机制指标优先于单次 RMSE 变化 |
| 式 (3-x16)-(3-x17) | OC 子空间归因隔离 | CKF+OC-like 可复现时不能写成 RF 贡献 |
| 式 (3-x18)-(3-x20) | 多帧可观性代理 | Fisher / CRLB 是信息结构解释，不是 RFOC 生效证明 |
