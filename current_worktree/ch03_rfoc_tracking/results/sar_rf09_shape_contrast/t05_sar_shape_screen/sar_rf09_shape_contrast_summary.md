# SAR 正例 vs RF09 tracking 负例 shape 链条对照

- 生成时间：`2026-07-05 02:28:42`
- 阶段：`t05_sar_shape_screen`
- SAR 正例：clean SAR/INS, `range + Doppler`, CKF vs RF-SUF-only。
- SAR MC：`10`；reference samples：`512`。
- shadow runner：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/code/sar_shape_patch/run_zhu_ins_filter_rocrckf.m`
- 说明：本实验只在当前 worktree 使用 shadow runner 保存 sigma 历史，未修改北京项目源文件。

## SAR Shape / Reference Metrics

注：SAR shadow runner 与离线重建标准点云可能存在平方根因子列方向差异，`sigma Gram diff` 只作为辅助参考；本对照的主证据是 `pair symmetry err`、`Pzz/Pxz/K used-vs-std diff` 和 high-sample reference 的 `K gain`。

| group | algorithm | updates | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff | K better fraction | K gain |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| full | CKF-15D | 600 | 1.782e-01 | 2.250e-16 | 1.427e-10 | 3.086e-17 | 2.839e-08 | 0.060 | -0.000 |
| switch | CKF-15D | 480 | 2.228e-01 | 2.388e-16 | 1.427e-10 | 3.688e-17 | 2.947e-08 | 0.075 | -0.000 |
| full | RF-SUF-only-15D | 600 | 8.779e-03 | 1.469e-07 | 1.432e-02 | 5.093e-03 | 1.885e-02 | 0.983 | 0.587 |
| switch | RF-SUF-only-15D | 480 | 2.247e-03 | 1.488e-07 | 1.591e-02 | 5.175e-03 | 2.269e-02 | 0.985 | 0.594 |

## RF09 Tracking Negative Anchor

| scenario | algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff | K better fraction | K gain |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| RF09 `rho/theta/phi+3rhodot` | RF-SUF-only-15D | 1.644e-01 | 1.573e-01 | 1.549e-04 | 1.486e-04 | 1.985e-04 | 0.031 | -0.355 |

## Interpretation

- SAR 正例中 RF-SUF-only 的 `sigma_gram_diff=0.009`，说明 RF 点云也确实偏离标准 CKF 点云。
- 更关键的是，该偏离在 SAR `range + Doppler` 中带来 `Pzz/Pxz/K` used-vs-std 差异 `1.432e-02 / 5.093e-03 / 1.885e-02`，比 RF09 的 `1e-4` 量级更强。
- SAR 正例的 `K_better_fraction=0.983`、`K_gain=0.587`，而 RF09 tracking 为 `0.031 / -0.355`；这支持“RF 点云形状本身不是充分条件，量测统计结构决定这种形状是否有用”。
- 本结果仍是 T05 诊断，不是最终论文正式 MC 表；下一步应把该对照写入 RF activation findings，并决定是否继续做上一拍后验传播 reference。
