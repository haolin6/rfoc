# 15维 CKF-RFOC 协方差交叉融合算法

## 1. 算法目的

SRC 场景中, SAR/INS 滤波器使用同一条惯导传播链和同一组 SAR range / Doppler 量测。CKF 是基线方法, RCKF-RFOC 在当前 50 个离线预选匹配区条件下会改变协方差传播和后验点云结构, clean 场景下 whole RMSE 略好, 但在某些粗差窗口里位置表现并不稳定。

本文考虑一种更严格的融合方式: 同时运行 CKF 和 RCKF-RFOC 两个完整 15 维滤波器, 然后用协方差交叉在 15 维状态空间内融合二者输出。它的目标不是单独增强某一个量测通道, 而是在两个滤波器估计误差互相关未知时, 给出一个保守的一致融合估计。

当前算法只保留这一版:

```text
Full15D-CI-CKF-RFOC
```

## 2. 状态向量

15 维误差状态写作:

$$
x_k =
\begin{bmatrix}
\delta p_k^T &
\delta v_k^T &
\delta \theta_k^T &
b_{g,k}^T &
b_{a,k}^T
\end{bmatrix}^T \in \mathbb R^{15}
$$

其中 \(\delta p_k\) 为位置误差, \(\delta v_k\) 为速度误差, \(\delta\theta_k\) 为姿态误差, \(b_{g,k}\) 和 \(b_{a,k}\) 分别为陀螺和加计零偏。

两个局部滤波器在同一场景、同一 IMU 输入、同一 SAR 量测上并行运行:

$$
(\hat x_{C,k},P_{C,k})=\mathcal F_{CKF}(z_{1:k},u_{1:k})
$$

$$
(\hat x_{R,k},P_{R,k})=\mathcal F_{RFOC}(z_{1:k},u_{1:k})
$$

\(\hat x_{C,k},P_{C,k}\) 是 CKF 的完整 15 维估计, \(\hat x_{R,k},P_{R,k}\) 是 RCKF-RFOC 的完整 15 维估计。

## 3. 为什么使用协方差交叉

如果两个估计误差相互独立, 可以使用普通信息融合:

$$
P_F^{-1}=P_C^{-1}+P_R^{-1}
$$

$$
\hat x_F=P_F(P_C^{-1}\hat x_C+P_R^{-1}\hat x_R)
$$

但本场景中 CKF 和 RCKF-RFOC 共享同一组 SAR/INS 数据, 所以二者估计误差通常相关:

$$
P_{CR}=E[(x-\hat x_C)(x-\hat x_R)^T]\ne 0
$$

若仍按独立估计相加, 同一份量测信息会被重复计算, 融合协方差会过小, 也就是过度自信。协方差交叉不需要知道 \(P_{CR}\), 适合这种互相关未知的 track-to-track fusion 问题。

## 4. 15维协方差交叉公式

对每个时刻 \(k\), 定义权重 \(\omega\in[0,1]\)。信息矩阵做凸组合:

$$
Y_k(\omega)
=
\omega P_{C,k}^{-1}
+(1-\omega)P_{R,k}^{-1}
$$

融合协方差:

$$
P_{CI,k}(\omega)=Y_k(\omega)^{-1}
$$

融合均值:

$$
\hat x_{CI,k}(\omega)
=
P_{CI,k}(\omega)
\left[
\omega P_{C,k}^{-1}\hat x_{C,k}
+(1-\omega)P_{R,k}^{-1}\hat x_{R,k}
\right]
$$

这个形式也可以由加权二次目标得到:

$$
J(x)
=
\omega (x-\hat x_C)^TP_C^{-1}(x-\hat x_C)
+(1-\omega)(x-\hat x_R)^TP_R^{-1}(x-\hat x_R)
$$

对 \(x\) 求导并令导数为零:

$$
\frac{\partial J}{\partial x}
=
2\omega P_C^{-1}(x-\hat x_C)
+2(1-\omega)P_R^{-1}(x-\hat x_R)
=0
$$

得到:

$$
\left[
\omega P_C^{-1}
+(1-\omega)P_R^{-1}
\right]x
=
\omega P_C^{-1}\hat x_C
+(1-\omega)P_R^{-1}\hat x_R
$$

因此:

$$
x=\hat x_{CI}
=
P_{CI}
\left[
\omega P_C^{-1}\hat x_C
+(1-\omega)P_R^{-1}\hat x_R
\right]
$$

只要 \(P_C\succ0\) 且 \(P_R\succ0\), \(Y(\omega)\) 也是正定矩阵, 因而 \(P_{CI}\) 正定。

## 5. 权重选择

权重通过最小化融合协方差的总方差选择:

$$
\omega_k^*
=
\arg\min_{\omega\in[0,1]}
\operatorname{trace}(P_{CI,k}(\omega))
$$

实际计算时使用固定网格:

$$
\Omega=\{0,0.02,0.04,\ldots,1.00\}
$$

于是:

$$
\omega_k^*
=
\arg\min_{\omega\in\Omega}
\operatorname{trace}(P_{CI,k}(\omega))
$$

最终输出:

$$
\hat x_{out,k}=\hat x_{CI,k}(\omega_k^*)
$$

$$
P_{out,k}=P_{CI,k}(\omega_k^*)
$$

需要注意的是, 这个权重准则看的是滤波器自己给出的协方差, 不直接看真实 RMSE。如果 CKF 的 15 维协方差 trace 更小, CI 会偏向 CKF, 即使 RCKF-RFOC 在某些 RMSE 指标上略好。

## 6. 位置和速度输出

本算法是完整 15 维协方差交叉, 因此位置和速度都来自同一个融合后的 15 维状态:

$$
\hat p_{out,k}=E_p\hat x_{out,k}
$$

$$
\hat v_{out,k}=E_v\hat x_{out,k}
$$

其中:

$$
E_p=
\begin{bmatrix}
I_3 & 0_{3\times12}
\end{bmatrix}
$$

$$
E_v=
\begin{bmatrix}
0_{3\times3} & I_3 & 0_{3\times9}
\end{bmatrix}
$$

所以当前版本没有单独的速度旁路:

```text
不是位置做 CI, 速度取 CKF。
不是位置做 CI, 速度取 RFOC。
而是 15 维状态整体做 CI, 再从融合状态中取位置和速度。
```

这也是它比位置子空间 CI 更完整的地方。相应地, 它也更容易被 15 维协方差尺度主导, 不一定能保留 RCKF-RFOC 在局部 RMSE 上的优势。

## 7. 算法流程

输入:

```text
SAR/INS 数据序列
初始状态 x0 和协方差 P0
CKF 滤波器
RCKF-RFOC 滤波器
CI 权重网格 Omega
```

输出:

```text
融合后的 15 维状态估计 x_out,k
融合后的 15 维协方差 P_out,k
位置序列 p_out,k
速度序列 v_out,k
```

流程:

1. 用相同的初值初始化 CKF 和 RCKF-RFOC。
2. 在每个时刻 \(k\), 两个局部滤波器分别完成时间更新和 SAR 量测更新。
3. 得到 CKF 输出 \((\hat x_{C,k},P_{C,k})\)。
4. 得到 RCKF-RFOC 输出 \((\hat x_{R,k},P_{R,k})\)。
5. 对每个 \(\omega\in\Omega\), 计算 \(P_{CI,k}(\omega)\) 和 \(\hat x_{CI,k}(\omega)\)。
6. 选择使 \(\operatorname{trace}(P_{CI,k})\) 最小的 \(\omega_k^*\)。
7. 输出 \(\hat x_{out,k}\) 和 \(P_{out,k}\)。
8. 从 \(\hat x_{out,k}\) 中提取位置和速度。

伪代码:

```text
Initialize CKF and RCKF-RFOC with x0, P0

for k = 1:N
    x_C, P_C = CKF_step(k)
    x_R, P_R = RFOC_step(k)

    best_score = +inf

    for omega in Omega
        Y = omega inv(P_C) + (1 - omega) inv(P_R)
        P = inv(Y)
        x = P [omega inv(P_C) x_C + (1 - omega) inv(P_R) x_R]
        score = trace(P)

        if score < best_score
            best_score = score
            x_best = x
            P_best = P
            omega_best = omega
        end
    end

    x_out,k = x_best
    P_out,k = P_best
    p_out,k = E_p x_out,k
    v_out,k = E_v x_out,k
end
```

## 8. 实验结果

实验在同一条 SRC 轨迹上进行, 使用 50 个离线预选匹配区。对比方法为 CKF、Huber-CKF、RCKF-RFOC 和 Full15D-CI-CKF-RFOC。

三组量测条件分别表示:

- clean: 不人为加入粗差。
- 三倍标准差方差突增: 粗差窗口内量测噪声标准差放大到 3 倍, 不加入固定偏移。
- 均值偏移: 粗差窗口内加入固定 range / Doppler 偏移 \([50;333]\)。

| 量测条件 | 方法 | whole pos | whole vel | final pos | final vel |
| --- | --- | ---: | ---: | ---: | ---: |
| clean | CKF | 187.544 | 8.13483 | 42.1008 | 8.17563 |
| clean | Huber-CKF | 187.557 | 8.21331 | 41.4525 | 9.06796 |
| clean | RCKF-RFOC | 187.303 | 7.95961 | 42.5730 | 7.97881 |
| clean | Full15D-CI | 187.506 | 8.13317 | 42.1008 | 8.17563 |
| 三倍标准差方差突增 | CKF | 187.824 | 8.12027 | 42.1312 | 8.16432 |
| 三倍标准差方差突增 | Huber-CKF | 187.777 | 8.24657 | 41.2060 | 9.08363 |
| 三倍标准差方差突增 | RCKF-RFOC | 187.649 | 7.94735 | 42.0418 | 7.94444 |
| 三倍标准差方差突增 | Full15D-CI | 187.786 | 8.11860 | 42.1312 | 8.16432 |
| 均值偏移 | CKF | 248.441 | 15.4492 | 41.5896 | 9.05558 |
| 均值偏移 | Huber-CKF | 223.124 | 15.4958 | 49.8930 | 10.2254 |
| 均值偏移 | RCKF-RFOC | 227.454 | 15.3657 | 38.3389 | 10.2552 |
| 均值偏移 | Full15D-CI | 248.412 | 15.4483 | 41.5896 | 9.05558 |

全程 RMSE 图:

![clean](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_full15ci_ckf_rfoc_clean_mc20.png)

![三倍标准差方差突增](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_full15ci_ckf_rfoc_variance_sigma3_mc20.png)

![均值偏移](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_full15ci_ckf_rfoc_mean_shift_r50_d333_mc20.png)

## 9. 结果判断

Full15D-CI 的理论边界最完整, 因为它融合的是同一个 15 维状态向量和完整 15 维协方差。但在当前实验中, 它没有形成稳定收益。

clean 场景下, RCKF-RFOC 的 whole position 和 whole velocity 略好于 CKF, 但 Full15D-CI 只获得很小改善。

三倍标准差方差突增场景下, Full15D-CI 的 final position 和窗口段 position 基本等同 CKF, 没有吸收 Huber 的位置收益, 也没有保留 RCKF-RFOC 的速度优势。

均值偏移场景下, Full15D-CI 几乎退化为 CKF, 明显不如 Huber-CKF 的 whole position, 也不如 RCKF-RFOC 的 final position。

因此当前结论是:

```text
Full15D-CI-CKF-RFOC 是理论上更完整的协方差交叉对照算法,
但在当前 SRC 50 匹配区实验中没有稳定 RMSE 收益。
```

它适合作为论文中的严谨对照或排除项, 不适合作为当前性能主线。
