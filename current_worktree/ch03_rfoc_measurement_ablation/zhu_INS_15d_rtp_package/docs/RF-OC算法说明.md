# RF-OC 算法说明

![CKF 与 RF-SUF / RF-OC 算法流程对比](assets/rfoc_ckf_flow_compare.png)

![RF-SUF / RF-OC 单帧点云流转与两次白化着色](assets/rfoc_point_cloud_flow_v2.png)

本文档介绍的是无 VB 版 RF-OC 算法。这里的 RF-OC 指：

- RF-SUF：Resampling-Free Sigma-point Update/无重采样 sigma 点继承。
- OC：Observability-Constrained compensation/按状态子空间施加的可观性补偿。
- 无 VB：不使用变分贝叶斯量测噪声估计，不学习量测噪声协方差 \(\mathbf{R}\)，不估计粗差概率；量测噪声协方差保持固定。

当前实验关注无粗差场景下 SAR/INS 场景下的 `range + Doppler` 量测，比较对象是普通 `CKF-15D`、`RF-SUF-only-15D`、`RF-SUF+VelOC-15D` 和 `RF-SUF+GeomOC-15D`。

## 1. 状态与量测模型

### 1.1 统一符号约定

除代码字段名、文件路径和实验表格中的算法名称外，本文统一使用下列论文式符号：

| 符号 | 含义 |
|---|---|
| \(\mathbf{x}_{k}\) | 第 \(k\) 时刻 15 维误差状态 |
| \(\hat{\mathbf{x}}_{k\mid k}\) | 量测更新后的误差状态估计 |
| \(\mathbf{P}_{k-1\mid k-1}\) | 上一时刻后验协方差 |
| \(\mathbf{P}_{k\mid k-1}\) | 当前时刻预测协方差 |
| \(\mathbf{P}_{k\mid k}\) | 当前时刻后验协方差 |
| \(\boldsymbol{\Phi}_{k}\) | 误差状态转移矩阵 |
| \(\mathbf{Q}_{d,k}\) | 离散过程噪声协方差 |
| \(\boldsymbol{\Xi}_{k\mid k-1}\) | 当前预测 sigma 点集 |
| \(\boldsymbol{\Xi}_{k\mid k}\) | 当前后验 sigma 点集 |
| \(\boldsymbol{\Xi}_{\mathrm{dyn},k}\) | RF 后验重构使用的动态传播残差点云 |
| \(\mathbf{R}_{\mathrm{geom},k}\) | 地标位置不确定性传播得到的几何量测协方差 |
| \(\mathbf{R}_{\mathrm{meas}}\) | range + Doppler 名义测量噪声协方差 |
| \(\mathbf{R}_{\mathrm{used},k}\) | 实际用于更新的总量测噪声协方差 |
| \(\mathbf{K}_{k}\) | Kalman 增益 |
| \(\Delta\mathbf{E}_{k}\) | OC 后验协方差补偿项 |
| \(\mathbf{W}_{\mathrm{OC},k}\) | OC 子空间权重矩阵 |
| \(\mathbf{w}_{\mathrm{OC},k}\) | OC 子空间权重向量 |

### 1.2 15 维误差状态

滤波器使用 15 维 INS 误差状态：

$$
\mathbf{x}_{k}
=
\begin{bmatrix}
\delta \mathbf{p}^{\mathrm{T}} &
\delta \mathbf{v}^{\mathrm{T}} &
\delta \boldsymbol{\theta}^{\mathrm{T}} &
\delta \mathbf{b}_{g}^{\mathrm{T}} &
\delta \mathbf{b}_{a}^{\mathrm{T}}
\end{bmatrix}^{\mathrm{T}}
$$

其中：

| 维度 | 状态含义 |
|---:|---|
| 1-3 | 位置误差 \(\delta\mathbf{p}\) |
| 4-6 | 速度误差 \(\delta\mathbf{v}\) |
| 7-9 | 姿态误差 \(\delta\boldsymbol{\theta}\) |
| 10-12 | 陀螺零偏误差 \(\delta\mathbf{b}_{g}\) |
| 13-15 | 加计零偏误差 \(\delta\mathbf{b}_{a}\) |

名义 INS 状态由 IMU 机械编排推进，滤波器估计的是上述误差状态。每次量测更新后，误差状态会反馈到名义位置、速度、姿态和零偏上。

### 1.3 SAR range + Doppler 量测

对选中的匹配区/地标 \(\mathbf{l}_j\)，定义如下量测几何关系：

$$
\begin{aligned}
\mathbf{r}_j &= \mathbf{l}_j-\mathbf{p},\\
\rho_j &= \left\|\mathbf{r}_j\right\|,\\
\mathbf{u}_j &= \frac{\mathbf{r}_j}{\rho_j},\\
f_{d,j} &= \frac{2}{\lambda}\mathbf{v}^{\mathrm{T}}\mathbf{u}_j .
\end{aligned}
$$

量测向量为：

$$
\mathbf{z}_j =
\begin{bmatrix}
\rho_j & f_{d,j}
\end{bmatrix}^{\mathrm{T}} .
$$

SAR 量测雅可比为：

$$
\begin{aligned}
\mathbf{H}_{R,p} &=
-\mathbf{u}_j^{\mathrm{T}},\\
\mathbf{H}_{f_d,p} &=
\frac{2}{\lambda \rho_j}
\left[
\left(\mathbf{v}^{\mathrm{T}}\mathbf{u}_j\right)\mathbf{u}_j^{\mathrm{T}}
- \mathbf{v}^{\mathrm{T}}
\right],\\
\mathbf{H}_{f_d,v} &=
\frac{2}{\lambda}\mathbf{u}_j^{\mathrm{T}} .
\end{aligned}
$$

因此：

$$
\mathbf{H} =
\begin{bmatrix}
\mathbf{H}_{R,p} & \mathbf{0}_{1\times3} & \mathbf{0}_{1\times9}\\
\mathbf{H}_{f_d,p} & \mathbf{H}_{f_d,v} & \mathbf{0}_{1\times9}
\end{bmatrix}.
$$

这意味着 range 对视线方向的位置误差最直接敏感，Doppler 对径向速度 \(\mathbf{v}^{\mathrm{T}}\mathbf{u}_j\) 最直接敏感。需要注意的是，单帧 Doppler 并不等价于完整三维速度全可观；完整速度可观性还依赖航迹机动、视线几何、地标分布和多帧量测累积。

## 2. 普通 CKF 的流程

普通 CKF 的核心特点是：每一步都从当前协方差重新生成一组对称 cubature 点。

### 2.1 时间预测

误差状态转移为：

$$
\mathbf{P}_{k\mid k-1}
=
\boldsymbol{\Phi}_{k}\mathbf{P}_{k-1\mid k-1}\boldsymbol{\Phi}_{k}^{\mathrm{T}}
+\mathbf{Q}_{d,k}.
$$

其中 \(\boldsymbol{\Phi}_{k}\) 是 15 维误差状态转移矩阵，\(\mathbf{Q}_{d,k}\) 是离散过程噪声协方差。普通 CKF 会直接从预测协方差 \(\mathbf{P}_{k\mid k-1}\) 重新生成预测 sigma 点：

$$
\boldsymbol{\Xi}_{k\mid k-1}^{\mathrm{CKF}}
=
\mathcal{C}\!\left(\mathbf{P}_{k\mid k-1}\right),
$$

其中 \(\mathcal{C}(\cdot)\) 表示由协方差生成零均值 cubature 点的算子。

### 2.2 量测预测与更新

将预测 sigma 点映射到 SAR 量测空间，得到量测均值、量测协方差和状态-量测交叉协方差：

$$
\begin{aligned}
\hat{\mathbf{z}}_{k\mid k-1}
&= \frac{1}{2n}\sum_{i=1}^{2n} h\!\left(\boldsymbol{\xi}^{(i)}_{k\mid k-1}\right),\\
\mathbf{P}_{zz,k}
&= \frac{1}{2n}\sum_{i=1}^{2n}
\left(\mathbf{z}^{(i)}_{k}-\hat{\mathbf{z}}_{k\mid k-1}\right)
\left(\mathbf{z}^{(i)}_{k}-\hat{\mathbf{z}}_{k\mid k-1}\right)^{\mathrm{T}},\\
\mathbf{P}_{xz,k}
&= \frac{1}{2n}\sum_{i=1}^{2n}
\boldsymbol{\xi}^{(i)}_{k\mid k-1}
\left(\mathbf{z}^{(i)}_{k}-\hat{\mathbf{z}}_{k\mid k-1}\right)^{\mathrm{T}} .
\end{aligned}
$$

量测协方差使用固定噪声：

$$
\begin{aligned}
\mathbf{S}_{k}
&= \mathbf{P}_{zz,k}+\mathbf{R}_{\mathrm{geom},k}+\mathbf{R}_{\mathrm{meas}},\\
\mathbf{K}_{k}
&= \mathbf{P}_{xz,k}\mathbf{S}_{k}^{-1},\\
\hat{\mathbf{x}}_{k\mid k}
&= \mathbf{K}_{k}
\left(\mathbf{z}_{k}-\hat{\mathbf{z}}_{k\mid k-1}\right),\\
\mathbf{P}_{k\mid k}
&= \mathbf{P}_{k\mid k-1}-\mathbf{K}_{k}\mathbf{S}_{k}\mathbf{K}_{k}^{\mathrm{T}} .
\end{aligned}
$$

在无 VB的算法中，\(\mathbf{R}_{\mathrm{meas}}\) 不随残差自适应变化，也没有粗差概率、通道重权或逆 Wishart 学习。

### 2.3 后验重采样

普通 CKF 更新后，再从后验协方差 \(\mathbf{P}_{k\mid k}\) 重新生成后验 sigma 点：

$$
\boldsymbol{\Xi}_{k\mid k}^{\mathrm{CKF}}
=
\mathcal{C}\!\left(\mathbf{P}_{k\mid k}\right).
$$

也就是说，普通 CKF 的 sigma 点云只保留均值和协方差，不保留上一帧点云经过动力学传播后的形状信息。

## 3. RF-OC 的算法流程

无 VB RF-OC 与普通 CKF 使用相同的名义 INS 机械编排、相同的 SAR 量测模型、相同的固定量测噪声协方差。差异集中在 sigma 点的预测/后验重构，以及后验重构时的 OC 补偿。

### 3.1 初始化

从初始协方差 \(\mathbf{P}_{0}\) 生成居中的后验 sigma 点：

$$
\boldsymbol{\Xi}_{0\mid 0}
=
\mathcal{C}\!\left(\mathbf{P}_{0}\right).
$$

初始名义状态由场景生成器给出，后续每个 IMU 步长推进名义位置、速度和姿态。

### 3.2 INS 名义状态推进

每个 IMU 时刻先用加速度计和陀螺量测推进名义状态：

$$
\left(
\mathbf{q}_{k-1},
\mathbf{v}_{k-1},
\mathbf{p}_{k-1},
\mathbf{b}_{g,k-1},
\mathbf{b}_{a,k-1}
\right)
\xrightarrow{\mathrm{INS}}
\left(
\mathbf{q}_{k}^{-},
\mathbf{v}_{k}^{-},
\mathbf{p}_{k}^{-},
\mathbf{b}_{g,k}^{-},
\mathbf{b}_{a,k}^{-}
\right).
$$

这一部分 RF-OC 与 CKF 相同。

### 3.3 误差状态协方差预测

根据当前名义姿态、比力和 IMU 噪声，计算：

$$
\mathbf{P}_{k\mid k-1}
=
\boldsymbol{\Phi}_{k}\mathbf{P}_{k-1\mid k-1}\boldsymbol{\Phi}_{k}^{\mathrm{T}}
+\mathbf{Q}_{d,k}.
$$

这一点也与普通 CKF 相同。RF-OC 并不改变误差状态转移方程本身。

### 3.4 RF-SUF 预测点云继承

普通 CKF 会直接从 \(\mathbf{P}_{k\mid k-1}\) 重新采样；RF-SUF 则先把上一帧后验点云 \(\boldsymbol{\Xi}_{k-1\mid k-1}\) 用动力学线性传播：

$$
\begin{aligned}
\bar{\boldsymbol{\Xi}}_{k}^{-}
&=
\boldsymbol{\Phi}_{k}\,
\operatorname{center}\!\left(\boldsymbol{\Xi}_{k-1\mid k-1}\right),\\
\mathbf{P}_{\mathrm{res},k}
&=
\operatorname{cov}\!\left(\bar{\boldsymbol{\Xi}}_{k}^{-}\right).
\end{aligned}
$$

p是矩阵怎么求的

缺为什么这么做，逻辑链条

随后用一个线性变换把传播后的点云着色到目标预测协方差 \(\mathbf{P}_{k\mid k-1}\)：
$$
\begin{aligned}
\mathbf{T}_{k}^{-}
&=
\mathbf{P}_{k\mid k-1}^{1/2}
\mathbf{P}_{\mathrm{res},k}^{-1/2},\\
\boldsymbol{\Xi}_{k\mid k-1}^{\mathrm{RF}}
&=
\mathbf{T}_{k}^{-}\bar{\boldsymbol{\Xi}}_{k}^{-},\\
\boldsymbol{\Xi}_{\mathrm{dyn},k}
&=
\bar{\boldsymbol{\Xi}}_{k}^{-}.
\end{aligned}
$$

这里的关键是：

- \(\boldsymbol{\Xi}_{k\mid k-1}^{\mathrm{RF}}\) 用于当前量测预测，协方差对齐到 \(\mathbf{P}_{k\mid k-1}\)。
- \(\boldsymbol{\Xi}_{\mathrm{dyn},k}\) 保留未加过程噪声着色前的动态传播残差，用于后验点云重构。
- 如果传播点云退化或数值异常，算法才退回到普通 CKF 重采样。

因此 RF-SUF 的基本思想是：不要每一帧都把 sigma 点云完全打散重采样，而是尽量继承上一帧点云经过动力学传播后的结构，再用矩阵变换补足目标协方差。

### 3.5 SAR 量测预测

对每个预测 sigma 点，将其叠加到名义位置和速度上，经过 SAR `range + Doppler` 模型：

$$
\mathbf{z}_{k}^{(i)}
=
h\!\left(
\mathbf{p}_{k}^{-}+\delta\mathbf{p}_{k}^{(i)},
\mathbf{v}_{k}^{-}+\delta\mathbf{v}_{k}^{(i)}
\right).
$$

由此得到：

$$
\hat{\mathbf{z}}_{k\mid k-1},\quad
\mathbf{P}_{zz,k},\quad
\mathbf{P}_{xz,k}.
$$

这一更新形式与普通 CKF 一致，差别只在于预测 sigma 点 \(\boldsymbol{\Xi}_{k\mid k-1}\) 的来源：普通 CKF 来自 \(\mathbf{P}_{k\mid k-1}\) 的重新采样，RF-SUF 来自点云继承和协方差着色。

### 3.6 固定 R 的量测更新

无 VB 版本使用固定量测协方差：

$$
\begin{aligned}
\mathbf{R}_{\mathrm{used},k}
&=
\mathbf{R}_{\mathrm{geom},k}+\mathbf{R}_{\mathrm{meas}},\\
\mathbf{S}_{k}
&=
\mathbf{P}_{zz,k}+\mathbf{R}_{\mathrm{used},k},\\
\mathbf{K}_{k}
&=
\mathbf{P}_{xz,k}\mathbf{S}_{k}^{-1},\\
\hat{\mathbf{x}}_{k\mid k}
&=
\mathbf{K}_{k}
\left(\mathbf{z}_{k}-\hat{\mathbf{z}}_{k\mid k-1}\right),\\
\mathbf{P}_{k\mid k}
&=
\mathbf{P}_{k\mid k-1}
-\mathbf{K}_{k}\mathbf{S}_{k}\mathbf{K}_{k}^{\mathrm{T}} .
\end{aligned}
$$

这里 \(\mathbf{R}_{\mathrm{geom},k}\) 是地标位置不确定性通过量测模型传播得到的几何项，\(\mathbf{R}_{\mathrm{meas}}\) 是 range 和 Doppler 的名义测量噪声。

### 3.7 名义状态反馈

用后验误差估计 \(\hat{\mathbf{x}}_{k\mid k}\) 修正名义 INS 状态：

$$
\begin{aligned}
\mathbf{p}_{k}^{+} &=
\mathbf{p}_{k}^{-}+\delta\mathbf{p}_{k},\\
\mathbf{v}_{k}^{+} &=
\mathbf{v}_{k}^{-}+\delta\mathbf{v}_{k},\\
\mathbf{q}_{k}^{+} &=
\delta\mathbf{q}\!\left(\delta\boldsymbol{\theta}_{k}\right)\otimes \mathbf{q}_{k}^{-},\\
\mathbf{b}_{g,k}^{+} &=
\mathbf{b}_{g,k}^{-}+\delta\mathbf{b}_{g,k},\\
\mathbf{b}_{a,k}^{+} &=
\mathbf{b}_{a,k}^{-}+\delta\mathbf{b}_{a,k}.
\end{aligned}
$$

误差状态随后回到零均值表示。

### 3.8 OC 后验点云重构

为啥要这样？缺逻辑

RF-SUF-only 会直接以 \(\mathbf{P}_{k\mid k}\) 为后验目标协方差重构点云。RF-OC 在后验重构时加入一个子空间补偿项：
$$
\begin{aligned}
\Delta\mathbf{E}_{k}
&=
\mathbf{W}_{\mathrm{OC},k}^{1/2}
\left(
\mathbf{K}_{k}\mathbf{R}_{\mathrm{used},k}\mathbf{K}_{k}^{\mathrm{T}}
\right)
\mathbf{W}_{\mathrm{OC},k}^{1/2},\\
\mathbf{A}_{k}^{+}
&=
\mathbf{P}_{k\mid k}+\Delta\mathbf{E}_{k},\\
\mathbf{A}_{k}^{-}
&=
\mathbf{P}_{k\mid k-1}-\mathbf{Q}_{d,k}^{\mathrm{equiv}},\\
\mathbf{T}_{k}^{+}
&=
\left(\mathbf{A}_{k}^{+}\right)^{1/2}
\left(\mathbf{A}_{k}^{-}\right)^{-1/2},\\
\boldsymbol{\Xi}_{k\mid k}^{\mathrm{RF-OC}}
&=
\mathbf{T}_{k}^{+}
\operatorname{center}\!\left(\boldsymbol{\Xi}_{\mathrm{dyn},k}\right).
\end{aligned}
$$

注：这里的 \(\mathbf{A}_{k}^{-}\) 采用论文式协方差拆分，表示上一帧后验不确定性经动力学传播后的理论协方差，而不是完整预测协方差。若从纯点云自洽角度，也可以用 \(\operatorname{cov}\!\left(\boldsymbol{\Xi}_{\mathrm{dyn},k}\right)\) 作为白化参考；二者的差别在于前者锚定滤波器理论协方差递推，后者锚定当前动态点云的样本协方差。当前消融验证中，两者得到的全程 RMSE 和逐时刻 RMSE 完全一致，因此本文默认保留论文式 \(\mathbf{P}_{k\mid k-1}-\mathbf{Q}_{d,k}^{\mathrm{equiv}}\)。

#### 3.8.1 \(\mathbf{A}_{k}^{+}\) 对下一帧协方差预测的作用

后验点云重构完成后，下一帧不再从标准 \(\mathbf{P}_{k\mid k}\) 重新生成点云，而是让重构后的 \(\boldsymbol{\Xi}_{k\mid k}^{\mathrm{RF-OC}}\) 进入下一时刻的动力学传播。由于该点云的目标协方差为

$$
\operatorname{cov}\!\left(\boldsymbol{\Xi}_{k\mid k}^{\mathrm{RF-OC}}\right)
=
\mathbf{P}_{k\mid k}+\Delta\mathbf{E}_{k},
$$

也就是 \(\mathbf{A}_{k}^{+}\)，因此 \(\mathbf{A}_{k}^{+}\) 会通过重构后的后验点云影响下一时刻预测协方差。若系统近似线性，可理解为

$$
\mathbf{P}_{k+1\mid k}
\approx
\boldsymbol{\Phi}_{k+1}
\mathbf{A}_{k}^{+}
\boldsymbol{\Phi}_{k+1}^{\mathrm{T}}
+
\mathbf{Q}_{d,k+1}.
$$

更一般地，下一帧预测协方差由重构后验点云经过动力学传播后的样本协方差加过程噪声得到：

$$
\mathbf{P}_{k+1\mid k}
=
\operatorname{cov}\!\left(
\boldsymbol{\Phi}_{k+1}
\operatorname{center}
\left(
\boldsymbol{\Xi}_{k\mid k}^{\mathrm{RF-OC}}
\right)
\right)
+
\mathbf{Q}_{d,k+1}.
$$

因此，\(\mathbf{A}_{k}^{+}\) 不是一个只用于画出后验点云的临时量；它决定了后验点云的协方差尺度，并通过下一帧点云传播进入 RF-SUF 的预测协方差、量测预测和交叉协方差计算。

其中：

$$
\mathbf{W}_{\mathrm{OC},k}
=
\operatorname{diag}\!\left(\mathbf{w}_{\mathrm{OC},k}\right).
$$

这里的 \(w_{\mathrm{OC},i,k}=1\) 不是“第 \(i\) 个状态完全可观”的意思，而是“在该状态维度上完整保留 \(\mathbf{K}_{k}\mathbf{R}_{\mathrm{used},k}\mathbf{K}_{k}^{\mathrm{T}}\) 映射过来的补偿项”；\(w_{\mathrm{OC},i,k}=0\) 表示该维度不接收这项补偿；介于 0 和 1 之间则表示部分接收补偿。

本文验证两种 OC 权重。

#### 3.8.2 固定速度子空间 OC



写上原文，CR下界评价一下可观性。

固定速度子空间 OC，也就是 `RF-SUF+VelOC-15D`，设置为：

$$
\mathbf{w}_{\mathrm{OC}}
=
\begin{bmatrix}
0&0&0&1&1&1&0&\cdots&0
\end{bmatrix}^{\mathrm{T}},
\qquad
\mathbf{W}_{\mathrm{OC}}
=
\operatorname{diag}\!\left(\mathbf{w}_{\mathrm{OC}}\right).
$$

这表示：

- 位置误差维度不加 OC 补偿。
- 速度误差三维加完整 \(\mathbf{K}_{k}\mathbf{R}_{\mathrm{used},k}\mathbf{K}_{k}^{\mathrm{T}}\) 补偿。
- 姿态、陀螺零偏、加计零偏不加 OC 补偿。

采用速度子空间 OC 的依据是：SAR Doppler 量测对径向速度具有直接敏感性，速度误差子空间比姿态误差和 IMU 零偏状态具有更直接的量测通道。因此，本文将 OC 补偿重点施加于速度误差状态，以抑制 RF-SUF 后验点云重构过程中对速度子空间的不合理压缩或畸变。这个设置不应被解释为三维速度状态在单帧 SAR 量测下完全可观。

#### 3.8.3 几何自适应 OC

几何自适应 OC，也就是 `RF-SUF+GeomOC-15D`，不预先固定速度三维为 1，而是每个 SAR 更新帧根据当前量测雅可比和实际使用的量测噪声协方差生成 \(\mathbf{w}_{\mathrm{OC},k}\)。定义即时信息强度矩阵：

$$
\mathbf{J}_{k}
=
\mathbf{H}_{k}^{\mathrm{T}}
\mathbf{R}_{\mathrm{used},k}^{-1}
\mathbf{H}_{k}.
$$

取其对角元素作为每个状态维度对当前量测的局部敏感性指标：

$$
\boldsymbol{\lambda}_{k}
=
\operatorname{diag}\!\left(\mathbf{J}_{k}\right).
$$

位置块和速度块分别归一化。令

$$
\mathcal{P}=\{1,2,3\},
\qquad
\mathcal{V}=\{4,5,6\}.
$$

对任意状态块 \(\mathcal{B}\)，定义：

$$
\eta_i(\boldsymbol{\lambda}_{k},\mathcal{B})
=
\begin{cases}
\dfrac{\max(\lambda_{i,k},0)}
{\max\limits_{j\in\mathcal{B}}\max(\lambda_{j,k},0)},
& \max\limits_{j\in\mathcal{B}}\max(\lambda_{j,k},0)>0,\\[1.0em]
0,
& \max\limits_{j\in\mathcal{B}}\max(\lambda_{j,k},0)=0.
\end{cases}
$$

当前实现取位置块和速度块的最大补偿系数均为 1：

$$
w_{\mathrm{OC},i,k}^{\mathrm{Geom}}
=
\begin{cases}
\eta_i(\boldsymbol{\lambda}_{k},\mathcal{P}),
& i\in\mathcal{P},\\
\eta_i(\boldsymbol{\lambda}_{k},\mathcal{V}),
& i\in\mathcal{V},\\
0,
& i=7,\ldots,15.
\end{cases}
$$

也就是说，GeomOC 会同时允许位置和速度维度接收 OC 补偿，但补偿强度由当前 SAR range + Doppler 几何决定；姿态和 IMU 零偏仍不直接接收 OC 补偿。

这里采用“位置块、速度块分别归一化”，是为了避免位置量纲和速度量纲的雅可比尺度相互压制。它是一个基于单帧量测雅可比的几何敏感性近似，不等价于严格的多帧可观测性秩分析。

### 3.9 诊断与回退监控

实现中记录：

- `rf_predict_fallback_history`：RF 预测是否退回普通 CKF 重采样。
- `rf_predict_resampled_history`：该帧是否发生普通重采样。
- `rf_post_cov_relerr_history`：RF 后验重构点云协方差与目标协方差的相对误差。

这些诊断用于确认算法是否真的运行在无重采样链条上，而不是大量退回普通 CKF。

## 4. 与普通 CKF 的关键区别

| 模块 | 普通 CKF | 无 VB RF-OC |
|---|---|---|
| 预测 sigma 点来源 | 每步从 \(\mathbf{P}_{k\mid k-1}\) 重新生成对称 cubature 点 | 继承上一帧后验点云，经 \(\boldsymbol{\Phi}_{k}\) 传播后再着色到 \(\mathbf{P}_{k\mid k-1}\) |
| 后验 sigma 点来源 | 每步从 \(\mathbf{P}_{k\mid k}\) 重新生成 | 用 \(\boldsymbol{\Xi}_{\mathrm{dyn},k}\) 重构，并匹配 \(\mathbf{P}_{k\mid k}+\Delta\mathbf{E}_{k}\) |
| 下一帧协方差预测 | 使用 \(\mathbf{P}_{k\mid k}\) 做 \(\boldsymbol{\Phi}\mathbf{P}\boldsymbol{\Phi}^{\mathrm{T}}+\mathbf{Q}\) | 使用重构后的后验点云传播，近似等价于 \(\boldsymbol{\Phi}\mathbf{A}_{k}^{+}\boldsymbol{\Phi}^{\mathrm{T}}+\mathbf{Q}\) |
| 是否保留历史点云形状 | 否，只保留协方差 | 是，尽量保留动力学传播后的点云结构 |
| 量测噪声 | 固定 \(\mathbf{R}_{\mathrm{geom},k}+\mathbf{R}_{\mathrm{meas}}\) | 同样固定；无 VB 时不学习 \(\mathbf{R}\) |
| OC 补偿 | 无 | 后验点云目标协方差加入子空间 \(\mathbf{K}_{k}\mathbf{R}_{\mathrm{used},k}\mathbf{K}_{k}^{\mathrm{T}}\) 补偿 |
| 当前 OC 权重 | 无 | 可选固定 VelOC 或几何自适应 GeomOC |
| fallback | 不涉及 | 数值退化时回到普通 CKF 重采样 |

可以把普通 CKF 理解为“每步根据协方差重新摆放标准 sigma 点”；RF-SUF/RF-OC 则是“尽量沿着上一帧点云的动力学演化继续走，只用矩阵变换校正协方差”。这就是当前算法中“去重采样/无重采样”的核心含义。

## 5. 设计思考

### 5.1 为什么要做 RF-SUF

普通 CKF 每一帧重采样会丢掉点云经过非线性动力学和量测更新后形成的几何结构。对于 SAR/INS 这类高维、非线性、且量测几何会随匹配区切换变化的场景，只保留协方差可能会让后续交叉协方差估计过于机械。

RF-SUF 试图保留“上一帧后验点云经过当前动力学传播后的相对形状”，再将其协方差校准到滤波器需要的 \(\mathbf{P}_{k\mid k-1}\)。这样做的期望收益是：在相同一阶协方差下，点云对非线性量测映射的采样更接近真实传播历史。

### 5.2 为什么 RF-only 会出现位置收益但速度变差

前面的诊断实验显示，在当前 SAR range + Doppler 且存在匹配区切换的场景中，RF-SUF-only 的位置 RMSE 优于 CKF，但速度 RMSE 反而更差。较合理的解释是：

- range 通道对位置几何更强，RF 点云继承有利于保持位置相关交叉协方差，所以位置收益明显。
- Doppler 只直接约束径向速度投影，不直接观测完整三维速度。
- 匹配区切换会改变视线方向和几何条件，速度相关的交叉协方差更容易受点云重构影响而出现不合理压缩或畸变。

因此，RF-only 不能被简单理解成“全状态一定优于 CKF”。它在当前位置通道有收益，但速度通道需要额外约束。因此需要OC。

### 5.3 为什么先设计固定速度子空间 OC

固定 VelOC 不是把所有状态都补偿，也不是沿用 position/velocity 全权重，而是只对速度三维设置权重：

$$
w_{\mathrm{OC},i}
=
\begin{cases}
1, & i=4,5,6,\\
0, & \text{otherwise}.
\end{cases}
$$

原因是 Doppler 对径向速度有直接量测通道，速度子空间比姿态和零偏更适合接收 \(\mathbf{K}_{k}\mathbf{R}_{\mathrm{used},k}\mathbf{K}_{k}^{\mathrm{T}}\) 补偿；同时，前序诊断显示 RF-only 的主要问题正是速度通道劣化。位置通道已经从 RF-SUF 中得到收益，若再对位置全量加 OC，可能破坏其已有优势。

这个设置是面向当前 SAR range + Doppler、匹配区切换场景的工程选择，不是通用结论。若改成固定雷达、无匹配区切换、GNSS 位置速度量测或其他量测形式，OC 权重需要重新验证。

### 5.4 为什么进一步设计几何自适应 OC

固定 VelOC 的优点是简单、稳定，且直接针对 RF-only 的速度劣化问题；缺点是它没有利用当前 SAR 视线方向、range/Doppler 雅可比和量测噪声共同决定的几何变化。尤其在存在匹配区切换时，不同帧的量测方向差异很大，固定速度三维为 1 可能过于粗糙。

GeomOC 的思路是：先用 \(\mathbf{H}_{k}^{\mathrm{T}}\mathbf{R}_{\mathrm{used},k}^{-1}\mathbf{H}_{k}\) 判断当前量测对位置块和速度块各维度的局部敏感性，再按该敏感性分配 OC 补偿。这样做的目标不是证明某个维度严格可观，而是在后验点云重构时，让 OC 补偿更贴近当前 SAR 几何。

本轮实验显示，当前这版块归一化 GeomOC 能让位置 RMSE 比固定 VelOC 再略有改善，但速度 RMSE 不如固定 VelOC。因此它更像是一个“几何化的候选方向”，还不是最终优于 VelOC 的方案。后续的可能改进方向是拆分位置和速度的最大补偿系数，例如令位置块补偿上限小于速度块补偿上限，避免位置补偿稀释速度补偿。

## 6. 实验环境设置

本节列出理解实验设置。

| 项目 | 设置 |
|---|---|
| 实验归档 | `EXP-018` |
| 实验脚本 | `experiments/run_sar_rf_oc_weight_validation.m` |
| 场景 | clean SAR/INS，无粗差 |
| 蒙特卡洛次数 | 20 |
| 总时长 | 36 s |
| IMU 步长 | 0.01 s |
| SAR 更新间隔 | 0.6 s |
| SAR 更新数 | 60 |
| 量测形式 | range + Doppler |
| range 噪声标准差 | 3 m |
| Doppler 噪声标准差 | 20 Hz |
| 波长 `lambda` | 0.03 m |
| 地标数量 | 2000 |
| 地标网格 | 40 x 50 |
| 网格间距 | 1500 m |
| 地标位置标准差 | 8 m |
| 雷达最大作用距离 | 40000 m |
| 雷达视角 | 45 deg |
| 波束宽度 | 30 deg |
| 初始位置误差标准差 | 1500 m |
| 初始速度误差标准差 | 1.5 m/s |
| 初始姿态误差标准差 | 1 deg |
| 初始高度 | 15000 m |
| 俯冲角 | -45 deg |
| 匹配区序列 | 每个 MC run 内对四种算法固定一致 |
| 平均匹配区切换数 | 48 / 60 SAR 更新 |
| 匹配区切换比例 | 0.800 |

对比算法如下：

| 算法 | 设置 |
|---|---|
| `CKF-15D` | 普通 CKF，每步重采样 sigma 点 |
| `RF-SUF-only-15D` | 开启无重采样点云继承，关闭 VB，关闭 OC |
| `RF-SUF+VelOC-15D` | 开启无重采样点云继承，关闭 VB，开启速度子空间 OC |
| `RF-SUF+GeomOC-15D` | 开启无重采样点云继承，关闭 VB，每帧按 SAR 雅可比生成位置/速度几何自适应 OC |

四种算法使用同一批场景、同一批 SAR 量测噪声、同一批匹配区序列。RF 相关算法的 `radar_nominal_scale = 1.0`、`geom_scale = 1.0`、`nominal_scale = 1.0`，因此本实验没有通过放大量测噪声来获得收益。

## 7. 蒙特卡洛实验结果

结果来自 `experiment_history/artifacts/EXP-018/sar_rf_oc_weight_validation.md`。

全程时序 RMSE 曲线如下：

![全程时序 RMSE](../results/latest/sar_rf_oc_weight_validation_full_rmse.png)

### 7.1 全程 RMSE

| 算法 | 状态 | 位置 RMSE (m) | 速度 RMSE (m/s) |
|---|---:|---:|---:|
| CKF-15D | ok | 413.263254 | 9.020507 |
| RF-SUF-only-15D | ok | 395.962864 | 9.729236 |
| RF-SUF+VelOC-15D | ok | 394.657318 | 8.031278 |
| RF-SUF+GeomOC-15D | ok | 393.645673 | 8.493771 |

全程指标显示：

- RF-SUF-only 相比 CKF，位置更好，但速度更差。
- RF-SUF+VelOC 相比 RF-SUF-only，位置进一步小幅改善，速度明显改善。
- RF-SUF+VelOC 相比 CKF，位置和速度均有优势。
- RF-SUF+GeomOC 相比 VelOC，位置进一步小幅改善，但速度不如 VelOC。

改善率：

| 对比 | 位置 RMSE 改善 | 速度 RMSE 改善 |
|---|---:|---:|
| RF-SUF+VelOC vs RF-SUF-only | 0.330% | 17.452% |
| RF-SUF+GeomOC vs RF-SUF-only | 0.585% | 12.698% |
| RF-SUF+GeomOC vs RF-SUF+VelOC | 0.256% | -5.759% |
| RF-SUF+VelOC vs CKF | 4.502% | 10.966% |
| RF-SUF+GeomOC vs CKF | 4.747% | 5.839% |

### 7.2 SAR 更新帧速度分解

| 算法 | 位置 RMSE (m) | 全速度 RMSE (m/s) | 径向速度 RMSE (m/s) | 横向速度 RMSE (m/s) |
|---|---:|---:|---:|---:|
| CKF-15D | 278.723401 | 8.694349 | 2.738051 | 8.251956 |
| RF-SUF-only-15D | 252.219847 | 9.381805 | 3.262782 | 8.796165 |
| RF-SUF+VelOC-15D | 250.293724 | 7.620105 | 2.411532 | 7.228451 |
| RF-SUF+GeomOC-15D | 248.715285 | 8.097893 | 2.621931 | 7.661681 |

这个结果说明，速度子空间 OC 不只改善全速度 RMSE，也同时改善了径向速度和横向速度指标。径向速度改善与 Doppler 的直接敏感性一致；横向速度改善更可能来自多帧几何和速度协方差结构的间接改善。GeomOC 在 SAR 更新帧的位置 RMSE 最低，但径向速度和横向速度都不如 VelOC，说明当前几何权重把一部分补偿分配给位置后，速度通道的补偿强度被削弱。

### 7.3 匹配区切换帧

| 算法 | 位置 RMSE (m) | 全速度 RMSE (m/s) | 径向速度 RMSE (m/s) | 横向速度 RMSE (m/s) |
|---|---:|---:|---:|---:|
| CKF-15D | 237.682950 | 8.651773 | 2.717329 | 8.213970 |
| RF-SUF-only-15D | 197.071137 | 9.350980 | 3.224311 | 8.777509 |
| RF-SUF+VelOC-15D | 194.690051 | 7.708845 | 2.462447 | 7.304974 |
| RF-SUF+GeomOC-15D | 192.118112 | 8.205946 | 2.667164 | 7.760398 |

在匹配区切换帧上，RF-SUF-only 的位置优势更明显，但速度劣化也依然存在。加入 VelOC 后，切换帧速度 RMSE 相对 RF-only 改善 17.561%，同时位置 RMSE 继续改善 1.208%。GeomOC 在切换帧位置 RMSE 比 VelOC 再改善 1.321%，但速度 RMSE 比 VelOC 变差 6.448%。这说明几何自适应确实影响了匹配区切换帧的位置重构，但当前权重形式还没有比固定 VelOC 更好地保护速度子空间。

### 7.4 Kalman gain 分块均值

| 算法 | K_pos_range | K_vel_range | K_pos_doppler | K_vel_doppler | K_vel_doppler std |
|---|---:|---:|---:|---:|---:|
| CKF-15D | 1.21652 | 0.040121 | 0.102681 | 0.0176163 | 0.0192359 |
| RF-SUF-only-15D | 0.978736 | 0.0353918 | 0.067720 | 0.0177444 | 0.0200359 |
| RF-SUF+VelOC-15D | 1.06542 | 0.0431343 | 0.0750641 | 0.0213921 | 0.0186992 |
| RF-SUF+GeomOC-15D | 1.14058 | 0.044122 | 0.0813869 | 0.0177742 | 0.0183927 |

VelOC 后，`K_vel_doppler` 均值从 `0.0177444` 提升到 `0.0213921`，同时标准差略低于 RF-only。这说明速度子空间 OC 不只是事后改变指标，而是改变了后续点云重构与交叉协方差，使 Doppler 对速度通道的有效更新更稳定。GeomOC 的 `K_pos_range` 和 `K_pos_doppler` 高于 VelOC，但 `K_vel_doppler` 回落到 `0.0177742`，这与“GeomOC 位置略优、速度弱于 VelOC”的结果一致。

### 7.5 RF/OC 诊断

| 算法 | 平均 fallback 帧 | fallback 比例 | 平均重采样帧 | 后验协方差相对误差 max |
|---|---:|---:|---:|---:|
| CKF-15D | 0 | 0 | 3600 | 2.92316e-15 |
| RF-SUF-only-15D | 0 | 0 | 0 | 0.00722688 |
| RF-SUF+VelOC-15D | 0 | 0 | 0 | 0.00471775 |
| RF-SUF+GeomOC-15D | 0 | 0 | 0 | 0.0124616 |

RF-SUF-only、RF-SUF+VelOC 和 RF-SUF+GeomOC 的平均 fallback 帧都是 0，平均普通重采样帧也是 0，说明本次结果确实来自无重采样链条，而不是大量退回普通 CKF。GeomOC 的后验协方差相对误差最大值高于 VelOC，但仍处于较小量级，没有触发运行失败。

## 8. 结论

在当前 clean SAR/INS、range + Doppler、存在匹配区切换的蒙特卡洛实验中，无 VB 版 RF-OC 的结论可以概括为：

1. RF-SUF-only 相比普通 CKF 能降低位置 RMSE，但会恶化速度 RMSE，说明无重采样点云继承并不是全状态无条件收益。
2. 固定速度子空间 OC 针对 RF-SUF-only 的主要短板起作用：全程速度 RMSE 从 `9.729236 m/s` 降到 `8.031278 m/s`，相对 RF-only 改善 `17.452%`。
3. RF-SUF+VelOC 同时保持了 RF-SUF 的位置优势：全程位置 RMSE 从 CKF 的 `413.263254 m` 降到 `394.657318 m`，相对 CKF 改善 `4.502%`。
4. 几何自适应 OC 的位置 RMSE 最低：全程位置 RMSE 为 `393.645673 m`，相对 CKF 改善 `4.747%`，相对 VelOC 再改善 `0.256%`。
5. 当前块归一化 GeomOC 的速度不如固定 VelOC：速度 RMSE 为 `8.493771 m/s`，虽然仍优于 CKF 和 RF-only，但相对 VelOC 变差 `5.759%`。
6. RF fallback 诊断为 0，说明实验结果不是普通 CKF 重采样伪装出来的，而是当前 RF-SUF/RF-OC 链条的真实效果。
7. 当前 OC 权重设置是针对 SAR Doppler 速度通道和匹配区切换场景的工程设计，不应泛化为“速度完全可观”或“所有场景都应该速度权重为 1”。

因此，当前可保留的算法结论是：在该 SAR range + Doppler 场景下，无 VB 的 `RF-SUF+VelOC-15D` 是更均衡的版本，既保留位置收益，又最有效修复 RF-only 的速度劣化；`RF-SUF+GeomOC-15D` 证明了几何自适应 OC 可以进一步改善位置，但当前块归一化权重会损失一部分速度收益。后续若继续优化 GeomOC，建议将位置和速度的 OC 上限拆开，例如使用更小的位置补偿上限和更高的速度补偿上限，而不是位置、速度都归一化到 1。

## 9. 相关文件

- 算法主实现：`src/run_zhu_ins_filter_rocrckf.m`
- SAR 量测模型：`src/compute_sar_measurement_model.m`
- 实验脚本：`experiments/run_sar_rf_oc_weight_validation.m`
- 最新结果摘要：`results/latest/sar_rf_oc_weight_validation.md`
- 全程时序 RMSE 图：`results/latest/sar_rf_oc_weight_validation_full_rmse.png`
- 归档结果：`experiment_history/artifacts/EXP-018/sar_rf_oc_weight_validation.md`
