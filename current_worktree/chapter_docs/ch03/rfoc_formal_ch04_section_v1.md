# 第 4 章 RFOC 在雷达三维位置量测下的适用边界分析 v1

更新时间：2026-07-05

本文档是 `rfoc_boundary_manuscript_section_v1.md` 的正式第 4 章落版版本，适用于 `thesis_outline.md` 中“工作流 ch03 -> 正式论文第 4 章”的结构。与工作流追踪版相比，本版已完成以下替换：

- 公式编号由 `(3-1)` 到 `(3-15)` 改为 `(4-1)` 到 `(4-15)`。
- 图号由图 3-1 到图 3-8 改为图 4-1 到图 4-8。
- `CH03-Lxxx` 文献占位已替换为 BibTeX citation key。

正式进入论文模板时，只需根据全文目录层级调整小节编号，并由参考文献系统生成最终编号。

## 4.x.1 场景建模与迁移验证问题

本章研究 INS 辅助雷达跟踪场景下 RFOC 的适用边界。系统采用 15 维 INS 误差状态：

```math
\delta x_k =
\begin{bmatrix}
\delta p_k^T & \delta v_k^T & \delta \theta_k^T &
\delta b_{g,k}^T & \delta b_{a,k}^T
\end{bmatrix}^T ,
\tag{4-1}
```

其中，`\delta p_k`、`\delta v_k`、`\delta \theta_k`、`\delta b_{g,k}` 和 `\delta b_{a,k}` 分别表示位置误差、速度误差、姿态误差、陀螺零偏误差和加速度计零偏误差。基础雷达量测为距离、方位角和俯仰角：

```math
z_k =
\begin{bmatrix}
\rho_k & \theta_k & \phi_k
\end{bmatrix}^T + n_k,\quad
n_k \sim \mathcal{N}(0,R_k),
\tag{4-2}
```

其中：

```math
\rho_k=\|p_k-r_k\|,\quad
\theta_k=\operatorname{atan2}(p_{y,k}-r_{y,k},p_{x,k}-r_{x,k}),
\tag{4-3}
```

```math
\phi_k =
\operatorname{atan2}
\left(
p_{z,k}-r_{z,k},
\sqrt{(p_{x,k}-r_{x,k})^2+(p_{y,k}-r_{y,k})^2}
\right).
\tag{4-4}
```

式 (4-2) 到式 (4-4) 的量测主要直接约束目标相对位置，并不直接给出速度、姿态和惯性器件误差。相比之下，北京 SAR/INS 正例中的 `range+Doppler` 量测包含径向速度信息：

```math
z^{rd}_k =
\begin{bmatrix}
\rho_k & \dot{\rho}_k
\end{bmatrix}^T+n^{rd}_k,\quad
\dot{\rho}_k =
\frac{(p_k-r_k)^T(v_k-v_{r,k})}{\|p_k-r_k\|}.
\tag{4-5}
```

已有 ROCRCKF/RF-SUF 文献表明，后验 sigma 点继承和无重采样传播可以在 GNSS/INS 等非线性组合导航问题中保留额外的点云结构信息 \cite{Cui2023ROCRCKF,Cui2019SigmaPointUpdate,Cui2021HighDegreeRFSUF}。但式 (4-2) 的 `rho/theta/phi` 三维位置量测与式 (4-5) 的 `range+Doppler` 量测并不等价。因此，不能将 SAR/INS 正例中的 RFOC 收益直接外推到当前雷达跟踪场景，必须重新验证 RF 点云是否能在新的量测统计中形成收益。

## 4.x.2 RF-SUF 与 OC 的诊断指标

标准 CKF 在每一拍预测协方差上重新生成 cubature 点：

```math
X^{-}_{\mathrm{CKF},k,i}
=\hat{x}^{-}_k+S^{-}_k\xi_i,\quad
S^{-}_k(S^{-}_k)^T=P^{-}_k .
\tag{4-6}
```

RF-SUF 则保留上一拍后验点云并经动力学传播：

```math
X^{-}_{\mathrm{RF},k,i}
=f\left(X^{+}_{\mathrm{RF},k-1,i}\right).
\tag{4-7}
```

两类点云可以具有接近的预测均值和协方差，但其点云方向结构不同。为判断这种结构差异是否被量测模型利用，本文对任意一组预测点云计算：

```math
Z_{k,i}=h(X^-_{k,i}),\quad
\bar{z}_k=\sum_i w_i Z_{k,i},
\tag{4-8}
```

```math
P_{zz,k}=\sum_i w_i(Z_{k,i}-\bar{z}_k)(Z_{k,i}-\bar{z}_k)^T,\quad
P_{xz,k}=\sum_i w_i(X^-_{k,i}-\hat{x}^{-}_k)(Z_{k,i}-\bar{z}_k)^T,
\tag{4-9}
```

```math
K_k=P_{xz,k}(P_{zz,k}+R_k)^{-1}.
\tag{4-10}
```

CKF 和 sigma-point 类滤波的基础可参考 \cite{Arasaratnam2009CubatureKalmanFilters,Julier2004UnscentedFiltering}。本章不只观察 RMSE，而是以 high-sample reference 为准，比较 RF 点云和标准 CKF 点云得到的 Kalman gain 是否更接近 reference：

```math
e^{used}_{K,k}=
\frac{\|K^{used}_k-K^{ref}_k\|_F}{\|K^{ref}_k\|_F},\quad
e^{std}_{K,k}=
\frac{\|K^{std}_k-K^{ref}_k\|_F}{\|K^{ref}_k\|_F}.
\tag{4-11}
```

进一步定义：

```math
\mathrm{Kbetter}=
\frac{1}{N_u}\sum_{k=1}^{N_u}
\mathbf{1}(e^{used}_{K,k}<e^{std}_{K,k}),\quad
\mathrm{Kgain}=
\frac{1}{N_u}\sum_{k=1}^{N_u}
\frac{e^{std}_{K,k}-e^{used}_{K,k}}{e^{std}_{K,k}} .
\tag{4-12}
```

当 `Kbetter` 超过筛选线且 `Kgain` 为正时，说明 RF 点云在当前量测统计中比标准 CKF 点云更接近 reference。若这两个机制指标没有改善，即使 NEES、coverage 或单次 RMSE 有变化，也不能直接归因于 RF-SUF。

OC 模块采用协方差补偿形式：

```math
\Delta E_k=W_k^{1/2}K_kR_kK_k^T W_k^{1/2},\quad
P^+_{OC,k}=P^+_k+\Delta E_k.
\tag{4-13}
```

其中 `W_k` 是状态维度上的 OC 权重矩阵。Cui 2023 的 GNSS/INS 原设定中，位置和速度方向权重大于 1，姿态和传感器零偏方向权重为 0 \cite{Cui2023ROCRCKF}。但当前 `rho/theta/phi` 场景中，位置方向在单帧量测下已近似直接可观，因此不能直接照搬原始权重。为避免把 OC-alone 收益误写成 RF 收益，本章在 WeakVelOC、IndirectOC、PaperPVOC 和 NonPVOC 实验中均设置 CKF+OC-like 控制。若 CKF+OC-like 能复现同类一致性改善，则该结果只能解释为 OC 或协方差保守化作用。OC 与一致性滤波背景可参考 \cite{Huang2010ObservabilityRules,Huang2009FirstEstimatesJacobian}。

## 4.x.3 Fisher 信息与可观性解释

为解释不同量测通道对状态子空间的约束差异，本文使用 Fisher 信息或 pseudo-CRLB 代理进行可观性解释。单帧线性化 Fisher 信息为：

```math
I_{1,k}=H_k^T R_k^{-1}H_k.
\tag{4-14}
```

对简化的 `[p^T,v^T]^T` 代理状态，多帧累计信息可写为：

```math
I_N=\sum_{k=1}^{N}J_k^TR_k^{-1}J_k,\quad
\mathrm{pCRLB}_{p}=\operatorname{tr}(I_{N,p}^{-1}),\quad
\mathrm{pCRLB}_{v}=\operatorname{tr}(I_{N,v}^{-1}).
\tag{4-15}
```

Fisher 信息和 CRLB 的基础可参考 \cite{Kay1993EstimationTheory}，雷达跟踪量测与评价指标可参考 \cite{BarShalom2002EstimationTrackingNavigation}。`range-azimuth-elevation` 类三维位置量测的雷达目标跟踪场景可参考 \cite{Li2025RangeAzimuthElevationTracking}，`range-rate` / `rhodot` 量测背景可参考 \cite{Duan2005RangeRateTracking}。图 4-1 展示多帧可观性代理曲线，用于说明 `rho/theta/phi` 单帧不直接提供速度信息，但多帧动态传播可间接累积速度约束。

需要强调的是，Fisher rank 或 pseudo-CRLB 只能说明信息结构是否具备直接或间接约束能力，不能单独证明 RFOC 有效。RF09 已经显示，即使多视线 `rhodot` 使速度 Fisher rank 提升到 3，RF-SUF-only 仍没有形成更好的 reference `K`。因此，本章将 Fisher/CRLB 放在信息结构解释的位置，而不是作为 RFOC 性能优势的证明。

## 4.x.4 实验现象与能力边界

第一组实验验证纯 `rho/theta/phi` 量测边界。RF00-RF07 分别引入弱角度几何、近距离快速角度变化、低更新率、S-turn 机动、角度分支边界和非线性误差 sigma 传播等压力因素，但 `Kbetter` 基本在 0.5 附近，`Kgain` 接近 0，stress-window RMSE 也未形成稳定改善。该结果说明，在基础三维位置类量测条件下，单纯增加几何压力或机动强度不足以激活 RF-SUF。

第二组实验验证速度通道假设。RF08 加入单站 `rhodot` 后，速度 Fisher rank 从 0 提升到 1；RF09 加入三个分离站位的 `rhodot` 投影后，速度 Fisher rank 提升到 3。但 RF09 经白化 reference 复核后得到明确负结果：`Kbetter=0.031`、`Kgain=-0.355`。这说明“速度子空间可观”并不是 RFOC 激活的充分条件。

第三组实验定位失败层面。RF09 shape 诊断显示 RF 点云确实产生形状变化，`sigma_gram_diff=0.164`、`pair_symmetry_err=0.157`，但该形状进入 `rho/theta/phi+3rhodot` 量测统计后，`Pzz/Pxz/K` 的 used-vs-std 差异只有约 `1e-4` 量级，且 Kalman gain 反而更远离 reference。上一拍后验传播 reference 会将 RF09 的负结果缓和到 `Kbetter=0.318`、`Kgain=-0.030`，但仍不能让 RF-SUF-only 过筛。图 4-2 和图 4-3 分别展示 RF09 shape screen 的机制诊断和 RMSE 结果。

第四组实验将 SAR 正例与 RF09 负例放到同一条 shape 诊断链中对照。clean SAR `range+Doppler` 正例中，RF-SUF-only 的 `Pzz/Pxz/K` used-vs-std 差异达到 `1e-2` 量级，`Kbetter=0.983`、`Kgain=0.587`；RF09 中同类差异约为 `1e-4`，且 `Kgain` 为负。该对照说明，RF 点云形状变化不是充分条件，关键是量测统计结构能否把该形状转化为更好的 `Pzz/Pxz/K`。

第五组实验在 tracking runner 中构造 `range+Doppler` 放宽场景。RF10 的 `Kbetter=0.566`、`Kgain=0.116`，并且 `Pzz/Pxz/K` used-vs-std 差异提升到 `1e-1` 量级，是当前本章最强机制苗头。图 4-4 和图 4-5 展示 RF10 的机制诊断和 RMSE 结果。不过，RF10 仍未达到 screen 机制线，也没有形成稳定性能收益。随后 RF11 任意 switching、RF10 简单 R 缩放和 RF12 局部窗口裁剪均未稳定通过筛选。尤其 RF12-b 虽然单次 debug 达到 `Kbetter=0.714`、`Kgain=0.157`，但 10MC screen 回落到 `Kbetter=0.429`、`Kgain=0.099`，RMSE 基本不动。图 4-6 到图 4-8 可用于展示 RF10 profile 与 RF12-b 复核结果。

第六组实验进一步关闭了三个低成本解释方向。RF13-A 将任意 station switching 改为地面 matching-area landmark schedule，形成 252 个候选、50 个预加载候选、14 个 active unique landmarks，switch fraction 达到 `0.627`，但 RF-SUF-only 10MC screen 仍为 `Kbetter=0.225`、`Kgain=-0.062`。RF13-B 补入 SAR `range+Hz Doppler` 统计和 landmark uncertainty 等效 `R_eq` 后，`Pzz/Pxz/K` 差异恢复到 `1e-1` 量级，但 RF-SUF-only 仍为 `Kbetter=0.167`、`Kgain=-0.136`。RF14-A 在 RF10 上加入 sliding multi-frame information OC，并设置 `CKF+MultiFrameOC-like` 控制；10MC screen 中 `RF-SUF+MultiFrameOC` 为 `Kbetter=0.487`、`Kgain=0.020`，且相对 CKF 控制没有 RMSE 或一致性归因优势。这说明 RF10 的机制苗头不能通过最小 matching-area schedule、单独补齐 SAR 统计或低成本多帧 OC 权重稳定放大。

综合上述结果，本章当前不能写成“RFOC 在 INS + 雷达 `rho/theta/phi` 跟踪场景中稳定优于 CKF”。更稳妥且有实验证据支撑的结论是：RFOC 的 RF-SUF 收益依赖“后验点云传播形状 + 量测非线性统计结构 + 合适几何/匹配区演化”的共同作用。若量测模型不能把 RF 点云形状稳定转化为更准确的 `Pzz/Pxz/K`，则即使速度 Fisher rank 提高，RFOC 也不会自然产生性能优势。

因此，本章适合表述为 RFOC 能力边界验证：在纯 `rho/theta/phi` 及简单 `rhodot` 扩展条件下，RFOC 不应作为稳定性能优势主线；`range+Doppler` 是更接近激活条件的方向，但固定单站、任意 switching、简单调 R、局部窗口裁剪、最小 matching-area schedule、单独补齐 SAR 统计和低成本多帧 OC 权重仍不足以形成可交付正例。后续如果继续寻找正向场景，应转向更高保真北京 INS/SAR 链条复核，而不是继续重复 RF10/RF12/RF13/RF14-A 的小变体。

## 4.x.5 本章小结

本章围绕 INS 辅助雷达 `rho/theta/phi` 跟踪场景，系统检验了 RFOC 从 SAR/INS `range+Doppler` 正例迁移到三维位置类量测时的适用边界。实验结果表明，RF-SUF 的收益不能只由速度可观性、几何压力、过程/量测噪声缩放、局部窗口选择、匹配区 schedule 或 OC 权重单独解释。RF09 的多视线 `rhodot` 尝试虽然将速度 Fisher rank 提升到 3，但 RF-SUF-only 仍未形成更接近 high-sample reference 的 Kalman gain；RF09 shape 诊断进一步说明，RF 点云确实发生形状变化，但该变化没有被当前量测统计转化为更好的 `Pzz/Pxz/K`。与之相对，SAR `range+Doppler` 正例和 RF10 tracking proxy 均显示，只有当量测统计结构能够显著放大后验点云传播形状时，RF 机制才可能出现正响应。

因此，本章更适合形成能力边界结论，而不是强行宣称 RFOC 在当前 `rho/theta/phi` tracking 场景中稳定优于 CKF。当前证据支持的表述是：RFOC 的有效性依赖“后验点云传播形状、量测非线性统计结构和合适几何/匹配区演化”的共同作用；在纯三维位置量测和简单 `rhodot` 扩展下，RFOC 尚不能作为稳定性能优势主线。RF13-A/B 和 RF14-A 进一步说明，低成本匹配区 proxy、full SAR statistics 补齐和多帧 OC 权重也不足以替代真实北京 INS/SAR 链条。若后续继续寻找正向场景，应转向更高保真北京链条复核，而不是继续裁剪 RF10/RF12、补 RF13 小变体或微调 RF14-A 权重。

## 建议图表落位

完整图注、源路径和篇幅压缩建议见 `rfoc_figure_table_manifest.md`。若正式第 4 章口径成立，建议按下表落位。

| 建议编号 | 图表内容 | 对应证据 |
| --- | --- | --- |
| 图 4-1 | 多帧可观性代理曲线 | `results/observability_proxy/ch03_multiframe_observability_proxy.png` |
| 图 4-2 | RF09 shape screen 机制诊断图 | `experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 4-3 | RF09 shape screen RMSE 图 | `experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_rmse.png` |
| 图 4-4 | RF10 `range+Doppler` screen 机制诊断图 | `experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 4-5 | RF10 `range+Doppler` screen RMSE 图 | `experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_rmse.png` |
| 图 4-6 | RF10 update-level profile 诊断图 | `experiment_history/artifacts/EXP-006/t07_update_profile_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 4-7 | RF12-b screen 机制诊断图 | `experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_diagnostics.png` |
| 图 4-8 | RF12-b screen RMSE 图 | `experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_rmse.png` |
