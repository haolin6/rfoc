# 第 4 章 INS + 雷达三维位置量测下的 RFOC 适用边界验证

## 4.1 场景建模与迁移验证问题

本章研究 INS 辅助雷达跟踪场景下 RFOC 的适用边界。系统采用 15 维 INS 误差状态：

$$
\delta x_k =
\begin{bmatrix}
\delta p_k^T & \delta v_k^T & \delta \theta_k^T &
\delta b_{g,k}^T & \delta b_{a,k}^T
\end{bmatrix}^T ,
\tag{4-1}
$$

其中，$\delta p_k$、$\delta v_k$、$\delta \theta_k$、$\delta b_{g,k}$ 和 $\delta b_{a,k}$ 分别表示位置误差、速度误差、姿态误差、陀螺零偏误差和加速度计零偏误差。基础雷达量测为距离、方位角和俯仰角：

$$
z_k =
\begin{bmatrix}
\rho_k & \theta_k & \phi_k
\end{bmatrix}^T + n_k,\quad
n_k \sim \mathcal{N}(0,R_k),
\tag{4-2}
$$

其中：

$$
\rho_k=\|p_k-r_k\|,\quad
\theta_k=\operatorname{atan2}(p_{y,k}-r_{y,k},p_{x,k}-r_{x,k}),
\tag{4-3}
$$

$$
\phi_k =
\operatorname{atan2}
\left(
p_{z,k}-r_{z,k},
\sqrt{(p_{x,k}-r_{x,k})^2+(p_{y,k}-r_{y,k})^2}
\right).
\tag{4-4}
$$

式 (4-2) 到式 (4-4) 的量测主要直接约束目标相对位置，并不直接给出速度、姿态和惯性器件误差。相比之下，北京 SAR/INS 正例中的 `range+Doppler` 量测包含径向速度信息：

$$
z^{rd}_k =
\begin{bmatrix}
\rho_k & \dot{\rho}_k
\end{bmatrix}^T+n^{rd}_k,\quad
\dot{\rho}_k =
\frac{(p_k-r_k)^T(v_k-v_{r,k})}{\|p_k-r_k\|}.
\tag{4-5}
$$

已有 ROCRCKF/RF-SUF 文献表明，后验 sigma 点继承和无重采样传播可以在 GNSS/INS 等非线性组合导航问题中保留额外的点云结构信息 \cite{Cui2023ROCRCKF,Cui2019SigmaPointUpdate,Cui2021HighDegreeRFSUF}。但是，式 (4-2) 的 $\rho/\theta/\phi$ 三维位置量测与式 (4-5) 的 `range+Doppler` 量测并不等价。因此，不能将 SAR/INS 正例中的 RFOC 收益直接外推到当前雷达跟踪场景，必须重新验证 RF 点云是否能在新的量测统计中形成收益。

## 4.2 RF-SUF 与 OC 的诊断指标

标准 CKF 在每一拍预测协方差上重新生成 cubature 点：

$$
X^{-}_{\mathrm{CKF},k,i}
=\hat{x}^{-}_k+S^{-}_k\xi_i,\quad
S^{-}_k(S^{-}_k)^T=P^{-}_k .
\tag{4-6}
$$

RF-SUF 则保留上一拍后验点云并经动力学传播：

$$
X^{-}_{\mathrm{RF},k,i}
=f\left(X^{+}_{\mathrm{RF},k-1,i}\right).
\tag{4-7}
$$

两类点云可以具有接近的预测均值和协方差，但其点云方向结构不同。为判断这种结构差异是否被量测模型利用，本文对任意一组预测点云计算：

$$
Z_{k,i}=h(X^-_{k,i}),\quad
\bar{z}_k=\sum_i w_i Z_{k,i},
\tag{4-8}
$$

$$
P_{zz,k}=\sum_i w_i(Z_{k,i}-\bar{z}_k)(Z_{k,i}-\bar{z}_k)^T,\quad
P_{xz,k}=\sum_i w_i(X^-_{k,i}-\hat{x}^{-}_k)(Z_{k,i}-\bar{z}_k)^T,
\tag{4-9}
$$

$$
K_k=P_{xz,k}(P_{zz,k}+R_k)^{-1}.
\tag{4-10}
$$

CKF 和 sigma-point 类滤波的基础可参考 \cite{Arasaratnam2009CubatureKalmanFilters,Julier2004UnscentedFiltering}。本章不只观察 RMSE，而是以 high-sample reference 为准，比较 RF 点云和标准 CKF 点云得到的 Kalman gain 是否更接近 reference：

$$
e^{used}_{K,k}=
\frac{\|K^{used}_k-K^{ref}_k\|_F}{\|K^{ref}_k\|_F},\quad
e^{std}_{K,k}=
\frac{\|K^{std}_k-K^{ref}_k\|_F}{\|K^{ref}_k\|_F}.
\tag{4-11}
$$

进一步定义：

$$
\mathrm{Kbetter}=
\frac{1}{N_u}\sum_{k=1}^{N_u}
\mathbf{1}(e^{used}_{K,k}<e^{std}_{K,k}),\quad
\mathrm{Kgain}=
\frac{1}{N_u}\sum_{k=1}^{N_u}
\frac{e^{std}_{K,k}-e^{used}_{K,k}}{e^{std}_{K,k}} .
\tag{4-12}
$$

当 `Kbetter` 超过筛选线且 `Kgain` 为正时，说明 RF 点云在当前量测统计中比标准 CKF 点云更接近 reference。若这两个机制指标没有改善，即使 NEES、coverage 或单次 RMSE 有变化，也不能直接归因于 RF-SUF。

OC 模块采用协方差补偿形式：

$$
\Delta E_k=W_k^{1/2}K_kR_kK_k^T W_k^{1/2},\quad
P^+_{OC,k}=P^+_k+\Delta E_k.
\tag{4-13}
$$

其中 $W_k$ 是状态维度上的 OC 权重矩阵。Cui 2023 的 GNSS/INS 原设定中，位置和速度方向权重大于 1，姿态和传感器零偏方向权重为 0 \cite{Cui2023ROCRCKF}。但当前 $\rho/\theta/\phi$ 场景中，位置方向在单帧量测下已近似直接可观，因此不能直接照搬原始权重。为避免把 OC-alone 收益误写成 RF 收益，本章在 WeakVelOC、IndirectOC、PaperPVOC 和 NonPVOC 实验中均设置 CKF+OC-like 控制。若 CKF+OC-like 能复现同类一致性改善，则该结果只能解释为 OC 或协方差保守化作用。OC 与一致性滤波背景可参考 \cite{Huang2010ObservabilityRules,Huang2009FirstEstimatesJacobian}。

## 4.3 Fisher 信息与可观性解释

为解释不同量测通道对状态子空间的约束差异，本文使用 Fisher 信息或 pseudo-CRLB 代理进行可观性解释。单帧线性化 Fisher 信息为：

$$
I_{1,k}=H_k^T R_k^{-1}H_k.
\tag{4-14}
$$

对简化的 $[p^T,v^T]^T$ 代理状态，多帧累计信息可写为：

$$
I_N=\sum_{k=1}^{N}J_k^TR_k^{-1}J_k,\quad
\mathrm{pCRLB}_{p}=\operatorname{tr}(I_{N,p}^{-1}),\quad
\mathrm{pCRLB}_{v}=\operatorname{tr}(I_{N,v}^{-1}).
\tag{4-15}
$$

Fisher 信息和 CRLB 的基础可参考 \cite{Kay1993EstimationTheory}，雷达跟踪量测与评价指标可参考 \cite{BarShalom2002EstimationTrackingNavigation}。`range-azimuth-elevation` 类三维位置量测的雷达目标跟踪场景可参考 \cite{Li2025RangeAzimuthElevationTracking}，`range-rate` / `rhodot` 量测背景可参考 \cite{Duan2005RangeRateTracking}。

图 4-1 展示多帧可观性代理曲线，用于说明 $\rho/\theta/\phi$ 单帧不直接提供速度信息，但多帧动态传播可间接累积速度约束。需要强调的是，Fisher rank 或 pseudo-CRLB 只能说明信息结构是否具备直接或间接约束能力，不能单独证明 RFOC 有效。RF09 已经显示，即使多视线 `rhodot` 使速度 Fisher rank 提升到 3，RF-SUF-only 仍没有形成更好的 reference $K$。因此，本章将 Fisher/CRLB 放在信息结构解释的位置，而不是作为 RFOC 性能优势的证明。

![图 4-1 雷达 rho/theta/phi 量测下的多帧 Fisher/pseudo-CRLB 可观性代理结果](../../assets/figures/ch04_rfoc/ch04_rfoc_multiframe_observability_proxy.png)

图 4-1 雷达 $\rho/\theta/\phi$ 量测下的多帧 Fisher/pseudo-CRLB 可观性代理结果。

## 4.4 实验组织与任务完成状态

本章实验不预设 RFOC 一定有效，而是按“量测通道、几何变化、动力学耦合、噪声尺度、reference 诊断和 OC 子空间”逐项隔离。表 4-1 给出本章 RFOC 能力边界探索的任务完成状态。这里的“完成”不等于找到正向性能场景，而是表示对应任务是否已能支撑当前能力边界结论。

| 任务 | 当前状态 | 可写入论文的作用 | 不应外推的说法 |
| --- | --- | --- | --- |
| T00 正负锚点和变量差异 | 完成 | 提供 SAR 正例、tracking 负例和量测替换消融的变量对照 | 不把 SAR 正例直接迁移成 tracking 正例 |
| T01 量测通道能力边界 | 完成 | 支撑“速度 rank 满秩不是充分条件，`range+Doppler` 更接近 RF 激活条件” | 不写“有 Doppler 就一定有效” |
| T02 几何变化与匹配区切换边界 | 边界关闭 | 支撑“任意 switching、最小 matching-area schedule 和局部窗口裁剪不足以构造正例” | 不把 RF11 或 RF13-A 视作真实 SAR 正例 |
| T03 动力学耦合与多帧可观性边界 | 部分完成 / 边界关闭 | 支撑 Fisher/pseudo-CRLB 只作信息结构解释 | 不写“多帧 rank 提升证明 RFOC 生效” |
| T04 Q/R 噪声尺度与一致性边界 | 部分完成 / 边界关闭 | 支撑“当前失败不是简单 R 标量缩放可以修复” | 不写“Q/R 全部完整排查完毕” |
| T05 RF 实现与 reference 诊断 | 完成 | 支撑“负结果不是 reference 口径或点云没动造成的简单假阴性” | 不把 Gaussian reference 单一口径当唯一依据 |
| T06 OC 子空间与权重设计边界 | 完成到当前边界 | 支撑“OC 可解释为一致性修正，需隔离 CKF+OC-like；RF14-A 低成本多帧 OC 未通过” | 不把 OC-alone 或 RF14-A debug 苗头归因给 RF-SUF |
| T07 候选有效场景组合与正式验证 | 边界关闭 | 支撑“没有候选进入 50MC formal，不继续同类调参” | 不把 RF12-b debug、RF13-A/B 或 RF14-A 写成正式正例 |
| T08 最终算法逻辑与论文表述收口 | 部分完成 | 已形成能力边界正文、公式、引用和图表落版材料 | 最终模板整合和图件复制仍未完成 |

表 4-1 RFOC 能力边界任务完成审计压缩表。

## 4.5 实验结果与能力边界

第一组实验验证纯 $\rho/\theta/\phi$ 量测边界。RF00-RF07 分别引入弱角度几何、近距离快速角度变化、低更新率、S-turn 机动、角度分支边界和非线性误差 sigma 传播等压力因素，但 `Kbetter` 基本在 0.5 附近，`Kgain` 接近 0，stress-window RMSE 也未形成稳定改善。该结果说明，在基础三维位置类量测条件下，单纯增加几何压力或机动强度不足以激活 RF-SUF。

第二组实验验证速度通道假设。RF08 加入单站 `rhodot` 后，速度 Fisher rank 从 0 提升到 1；RF09 加入三个分离站位的 `rhodot` 投影后，速度 Fisher rank 提升到 3。但 RF09 经白化 reference 复核后得到明确负结果：`Kbetter=0.031`、`Kgain=-0.355`。这说明“速度子空间可观”并不是 RFOC 激活的充分条件。

第三组实验定位失败层面。RF09 shape 诊断显示 RF 点云确实产生形状变化，`sigma_gram_diff=0.164`、`pair_symmetry_err=0.157`，但该形状进入 $\rho/\theta/\phi+3rhodot$ 量测统计后，`Pzz/Pxz/K` 的 used-vs-std 差异只有约 `1e-4` 量级，且 Kalman gain 反而更远离 reference。上一拍后验传播 reference 会将 RF09 的负结果缓和到 `Kbetter=0.318`、`Kgain=-0.030`，但仍不能让 RF-SUF-only 过筛。图 4-2 展示 RF09 shape screen 的机制诊断结果。

![图 4-2 RF09 多视线 rhodot 场景下 RF-SUF 与 CKF 的 reference 机制诊断](../../assets/figures/ch04_rfoc/ch04_rfoc_rf09_shape_diagnostics.png)

图 4-2 RF09 多视线 `rhodot` 场景下 RF-SUF 与 CKF 的 reference 机制诊断。

第四组实验将 SAR 正例与 RF09 负例放到同一条 shape 诊断链中对照。clean SAR `range+Doppler` 正例中，RF-SUF-only 的 `Pzz/Pxz/K` used-vs-std 差异达到 `1e-2` 量级，`Kbetter=0.983`、`Kgain=0.587`；RF09 中同类差异约为 `1e-4`，且 `Kgain` 为负。该对照说明，RF 点云形状变化不是充分条件，关键是量测统计结构能否把该形状转化为更好的 `Pzz/Pxz/K`。

第五组实验在 tracking runner 中构造 `range+Doppler` 放宽场景。RF10 的 `Kbetter=0.566`、`Kgain=0.116`，并且 `Pzz/Pxz/K` used-vs-std 差异提升到 `1e-1` 量级，是当前本章最强机制苗头。图 4-4 展示 RF10 的机制诊断结果。不过，RF10 仍未达到 screen 机制线，也没有形成稳定性能收益。随后 RF11 任意 switching、RF10 简单 R 缩放和 RF12 局部窗口裁剪均未稳定通过筛选。尤其 RF12-b 虽然单次 debug 达到 `Kbetter=0.714`、`Kgain=0.157`，但 10MC screen 回落到 `Kbetter=0.429`、`Kgain=0.099`，RMSE 基本不动。图 4-7 展示 RF12-b 复核结果。

第六组实验进一步关闭了三个低成本解释方向。RF13-A 将任意 station switching 改为地面 matching-area landmark schedule，形成 252 个候选、50 个预加载候选、14 个 active unique landmarks，switch fraction 达到 `0.627`，但 RF-SUF-only 10MC screen 仍为 `Kbetter=0.225`、`Kgain=-0.062`。RF13-B 在此基础上补入 SAR `range+Hz Doppler` 统计和 landmark uncertainty 等效 `R_eq`，使 `Pzz/Pxz/K` 差异恢复到 `1e-1` 量级，但 RF-SUF-only 仍为 `Kbetter=0.167`、`Kgain=-0.136`，说明量测统计响应幅度本身仍不是充分条件。RF14-A 又在 RF10 上加入 sliding multi-frame information OC，并设置 `CKF+MultiFrameOC-like` 控制；10MC screen 中 `RF-SUF+MultiFrameOC` 为 `Kbetter=0.487`、`Kgain=0.020`，且相对 CKF 控制没有 RMSE 或一致性归因优势。因此，RF10 的机制苗头不能通过最小 matching-area schedule、单独补齐 SAR 统计或低成本多帧 OC 权重稳定放大。

![图 4-4 RF10 range+Doppler 放宽场景下 RF-SUF 与 CKF 的 reference 机制诊断](../../assets/figures/ch04_rfoc/ch04_rfoc_rf10_rd_diagnostics.png)

图 4-4 RF10 `range+Doppler` 放宽场景下 RF-SUF 与 CKF 的 reference 机制诊断。

![图 4-7 RF12-b tight-positive-kernel 复核场景下的机制诊断](../../assets/figures/ch04_rfoc/ch04_rfoc_rf12b_diagnostics.png)

图 4-7 RF12-b tight-positive-kernel 复核场景下的机制诊断。

表 4-2 和表 4-3 分别压缩量测通道边界与 RF 点云统计响应 / 归因边界。

| 场景 | 量测/几何变化 | 关键机制指标 | 性能现象 | 边界判断 |
| --- | --- | --- | --- | --- |
| 基础 $\rho/\theta/\phi$ | 单雷达三维位置量测 | RF-SUF-only 约 `Kbetter≈0.49`，`Kgain≈0` | RMSE 与 CKF 基本重合 | 纯位置类量测未激活 RF-SUF |
| RF08 | $\rho/\theta/\phi+rhodot$，单站径向速度 | `Kbetter=0.484`，`Kgain≈0` | 无稳定 RMSE 收益 | 单一速度投影不足 |
| RF09 whitened | $\rho/\theta/\phi+3rhodot$，多视线速度投影 | `Kbetter=0.031`，`Kgain=-0.355` | stress-window RMSE 与 CKF 基本重合 | 速度 Fisher rank 满秩仍不是充分条件 |
| SAR 正例 | clean SAR `range+Doppler` | `Kbetter=0.983`，`Kgain=0.587`，`Pzz/Pxz/K` diff 为 `1.432e-02 / 5.093e-03 / 1.885e-02` | 可观察到 RF-SUF 正响应 | `range+Doppler` 可利用 RF 点云形状 |
| RF10 | tracking runner 单站 `range+Doppler` | `Kbetter=0.566`，`Kgain=0.116`，`Pzz/Pxz/K` diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01` | stress-window 位置/速度 RMSE 小幅改善约 `0.4% / 2.8%` | 最强机制苗头，但仍未过 screen 线 |

表 4-2 量测通道能力边界对照表。

| 场景 | 点云形状现象 | 量测统计响应 | Reference 机制结果 | 论文解释 |
| --- | --- | --- | --- | --- |
| RF09 tracking 负例 | `sigma_gram_diff=0.164`，`pair_symmetry_err=0.157` | `Pzz/Pxz/K` diff 为 `1.55e-4 / 1.49e-4 / 1.98e-4` | `Kbetter=0.031`，`Kgain=-0.355` | RF 点云确实变化，但 $\rho/\theta/\phi+3rhodot$ 没有把形状转成更好 $K$ |
| SAR `range+Doppler` 正例 | 后验传播点云与标准 CKF 点云形成可用差异 | `Pzz/Pxz/K` diff 为 `1.432e-02 / 5.093e-03 / 1.885e-02` | `Kbetter=0.983`，`Kgain=0.587` | `range+Doppler` 能把 RF 点云形状转成正机制响应 |
| RF10 tracking proxy | `range+Doppler` 明显放大量测统计差异 | `Pzz/Pxz/K` diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01` | `Kbetter=0.566`，`Kgain=0.116` | 说明机制方向正确，但固定单站和当前几何仍不足以交付正例 |
| RF12-b screen | 局部正响应不可稳定复制 | 10MC 后机制响应回落 | `Kbetter=0.429`，`Kgain=0.099`，RMSE 基本不动 | 裁剪局部窗口不能替代真实适用场景 |
| RF13-B full SAR statistics | `sar_rd + R_eq` 恢复统计响应幅度 | `Pzz/Pxz/K` diff 为 `1.238e-01 / 4.640e-02 / 1.520e-01` | `Kbetter=0.167`，`Kgain=-0.136` | 统计响应幅度不等于正向 reference 改善 |
| RF14-A MultiFrameOC | 多帧信息 OC 可产生协方差补偿 | RF 版本相对 CKF control 无优势 | `Kbetter=0.487`，`Kgain=0.020` | 低成本 OC 权重不能把 RF10 苗头转成 RF 可归因收益 |

表 4-3 RF 点云统计响应与归因边界对照表。

综合上述结果，本章当前不能写成“RFOC 在 INS + 雷达 $\rho/\theta/\phi$ 跟踪场景中稳定优于 CKF”。更稳妥且有实验证据支撑的结论是：RFOC 的 RF-SUF 收益依赖“后验点云传播形状 + 量测非线性统计结构 + 合适几何/匹配区演化”的共同作用。若量测模型不能把 RF 点云形状稳定转化为更准确的 `Pzz/Pxz/K`，则即使速度 Fisher rank 提高，RFOC 也不会自然产生性能优势。

表 4-4 给出本章最终能力边界结论。

| 条件 | 已观察实验现象 | 允许写入论文的结论 | 禁止写法 |
| --- | --- | --- | --- |
| 纯 $\rho/\theta/\phi$ 三维位置量测 | RF00-RF07 中 `Kbetter` 约在 0.5 附近，`Kgain` 接近 0 | 当前三维位置类量测下 RF-SUF 没有形成稳定 reference 优势 | RFOC 在所有雷达跟踪中无效 |
| 单站或多视线 `rhodot` | RF08/RF09 提高速度信息，但 RF09 whitened 为明确负结果 | 速度可观性增强不是 RF-SUF 激活充分条件 | 速度 Fisher rank 满秩即可激活 RFOC |
| `range+Doppler` | SAR 正例强正响应，RF10 出现机制苗头 | `range+Doppler` 更接近 RF 激活条件，但还需要合适几何/匹配区演化 | 只要有 `range+Doppler` 就稳定优于 CKF |
| 任意 switching 或局部窗口裁剪 | RF11 变弱，RF12-b 10MC screen 失败 | 简单几何切换或挑选窗口不足以构成适用场景 | RF12-b debug 单次过线可作为正式正例 |
| Matching-area schedule / full SAR statistics | RF13-A schedule 连通但 `Kbetter=0.225`，RF13-B 恢复 `Pzz/Pxz/K` 幅度但 `K_gain` 为负 | 匹配区形式、切换比例和 SAR 统计幅度均不是充分条件 | 把 RF13-A/B 写成北京 SAR 正例 |
| OC-like 一致性补偿 | CKF+OC-like 可复现若干一致性变化 | OC 收益必须和 RF-SUF 收益隔离解释 | 把 OC-alone 收益写成 RF 点云继承收益 |
| Multi-frame information OC | RF14-A debug 有苗头但 10MC screen 未通过，且 RF 版本不优于 CKF+MultiFrameOC-like | 低成本多帧 OC 权重不能形成 RF 可归因收益 | 把 RF14-A debug 单次苗头写成新 OC 正例 |
| 后续正向探索 | 当前证据指向高保真北京 INS/SAR 链条复核 | 若继续实验，应重建 candidate selection、完整误差结构和 reference 诊断 | 继续重复 RF10/RF12 局部裁剪、RF13 小变体或 RF14-A 权重微调 |

表 4-4 最终能力边界结论表。

因此，本章适合表述为 RFOC 能力边界验证：在纯 $\rho/\theta/\phi$ 及简单 `rhodot` 扩展条件下，RFOC 不应作为稳定性能优势主线；`range+Doppler` 是更接近激活条件的方向，但固定单站、任意 switching、简单调 R、局部窗口裁剪、最小 matching-area schedule、单独补齐 SAR 统计和低成本多帧 OC 权重仍不足以形成可交付正例。后续如果继续寻找正向场景，应转向更高保真北京 INS/SAR 链条复核，而不是继续重复 RF10/RF12/RF13/RF14-A 的小变体。

## 4.6 本章小结

本章围绕 INS 辅助雷达 $\rho/\theta/\phi$ 跟踪场景，系统检验了 RFOC 从 SAR/INS `range+Doppler` 正例迁移到三维位置类量测时的适用边界。实验结果表明，RF-SUF 的收益不能只由速度可观性、几何压力、过程/量测噪声缩放、局部窗口选择、匹配区 schedule 或 OC 权重单独解释。RF09 的多视线 `rhodot` 尝试虽然将速度 Fisher rank 提升到 3，但 RF-SUF-only 仍未形成更接近 high-sample reference 的 Kalman gain；RF09 shape 诊断进一步说明，RF 点云确实发生形状变化，但该变化没有被当前量测统计转化为更好的 `Pzz/Pxz/K`。与之相对，SAR `range+Doppler` 正例和 RF10 tracking proxy 均显示，只有当量测统计结构能够显著放大后验点云传播形状时，RF 机制才可能出现正响应。

因此，本章更适合形成能力边界结论，而不是强行宣称 RFOC 在当前 $\rho/\theta/\phi$ tracking 场景中稳定优于 CKF。当前证据支持的表述是：RFOC 的有效性依赖“后验点云传播形状、量测非线性统计结构和合适几何/匹配区演化”的共同作用；在纯三维位置量测和简单 `rhodot` 扩展下，RFOC 尚不能作为稳定性能优势主线。RF13-A/B 和 RF14-A 进一步说明，低成本匹配区 proxy、full SAR statistics 补齐和多帧 OC 权重也不足以替代真实北京 INS/SAR 链条。若后续继续寻找正向场景，应转向更高保真北京链条复核，而不是继续裁剪 RF10/RF12、补 RF13 小变体或微调 RF14-A 权重。

## 4.7 落版遗留项

1. 将本文档复制或迁移到最终 Word/LaTeX 模板。
2. 将图 4-1、图 4-2、图 4-4、图 4-7 的源图复制到最终论文 figures 目录，并将 Markdown 图片路径替换为模板路径。
3. 如正文篇幅允许，再考虑加入图 4-3、图 4-5、图 4-6、图 4-8；否则保留为附录或答辩备份图。
4. 用参考文献系统把 `\cite{...}` 转成最终参考文献编号。
5. 全文统一公式、图、表编号后，再复查是否误写“RFOC 稳定优于 CKF”“速度 rank 满秩即可激活 RFOC”“RF12-b debug 是正式正例”“RF13-A/B 是 SAR 正例”或“RF14-A debug 苗头是新 OC 正例”。
