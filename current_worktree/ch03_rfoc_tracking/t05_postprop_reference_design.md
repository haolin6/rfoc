# T05-postprop-reference 实验设计

更新时间：2026-07-05

## 1. 实验目的

本实验用于判断当前 RF09 负结果是否由 reference 诊断口径造成。

现有 T05 使用 Gaussian `P_pred` high-sample reference。它回答的是：在同一个预测协方差 `P_pred` 下，RF 点云和 CKF 标准点云谁更接近 Gaussian 分布的高采样量测积分。

但 RFOC 的原始动机并不一定是逼近 Gaussian `P_pred`，而可能是保留上一拍后验更新后形成的非标准点云形状。因此需要增加一个“上一拍后验点云传播 reference”，回答：

> 如果 reference 也从上一拍后验样本传播而来，RF09 是否仍然比 CKF 标准点云更差？

## 2. 核心假设

### H1：reference 口径造成假阴性

如果 Gaussian `P_pred` reference 不适合评价 RF，那么换成上一拍后验传播 reference 后，RF-SUF-only 的 `postref_K_better_fraction` 和 `postref_K_gain` 应明显提高，至少不应继续稳定为负。

### H0：RF09 机制确实断裂

如果 RF09 的问题在于 `rho/theta/phi+3rhodot` 量测统计无法利用 RF 点云形状，那么换 reference 后 RF-SUF-only 仍不会通过机制筛选。

## 3. 设计原则

1. 不改变滤波算法本身，只新增诊断 reference。
2. 保留当前 Gaussian reference 指标，新增 postprop reference 指标，二者并排输出。
3. 先跑 1 次 MC smoke 验证诊断链路，再跑 10 次 MC screen。
4. 仍优先看 RF-SUF-only；OC 变体只作为归因辅助。

## 4. 建议实现

在 `run_ch03_rfoc_tracking_smoke.m` 中为每个 filter 维护一个高采样参考点云 `RefPost`：

1. 初始化：从 `P0` 生成反对称 Gaussian 样本，并做样本协方差白化。
2. 预测：每一步用同一个误差传播模型将 `RefPost` 传播到当前时刻，并加入或匹配过程噪声到 `P_pred`。
3. 量测诊断：在更新前，用该 `RefPred` 计算 reference `Pzz/Pxz/K`，并比较 `SigmaPred` 与标准 CKF 点云。
4. 后验更新：用当前量测似然对 `RefPred` 做重要性重采样，得到下一拍 `RefPost`；为了隔离高阶形状而不是一阶/二阶矩差异，应把重采样后的点云协方差匹配到滤波器实际后验 `P`。

新增指标建议：

- `postref_pzz_used_err`
- `postref_pzz_std_err`
- `postref_pxz_used_err`
- `postref_pxz_std_err`
- `postref_k_used_err`
- `postref_k_std_err`
- `postref_k_better_fraction`
- `postref_k_gain`
- `postref_eff_sample_size`

## 5. 判定标准

筛选通过：

- RF-SUF-only 的 `postref_K_better_fraction >= 0.60`；
- 且 `postref_K_gain >= 0.02`；
- 且 stress-window RMSE 不明显恶化。

负结果确认：

- RF-SUF-only 的 `postref_K_better_fraction < 0.55` 或 `postref_K_gain <= 0`；
- 且 Gaussian reference 与 postprop reference 都指向 RF09 无机制收益。

## 6. 迭代与回撤

最多两轮：

1. 第 1 轮：只实现 postprop reference 诊断，跑 RF09 1 MC smoke 和 10 MC screen。
2. 第 2 轮：如果重采样退化严重，再调整 reference 样本数或只在 stress window 做局部诊断。

如果两轮后 RF09 仍为负，则停止继续怀疑 reference 定义，把下一步转到更接近 SAR `range+Doppler` 的第 3 章量测场景设计，或收束为 RFOC 在当前量测边界下不成立。

## 7. 预期产物

- 新阶段结果目录：`results/rf09_multi_rhodot_projection/t05_postprop_ref_debug/`
- 新阶段结果目录：`results/rf09_multi_rhodot_projection/t05_postprop_ref_screen/`
- 新编号实验归档：`experiment_history/artifacts/EXP-003/`
- `experiment_history/experiment_log.md` 中新增 EXP-003 中文记录。
- `rf_activation_findings.md` 中新增一行 `RF09-T05-postprop`。
