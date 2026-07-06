# SAR 正例 vs RF09 tracking 负例 shape 链条对照

- 生成时间：`2026-07-05 02:27:43`
- 阶段：`t05_sar_shape_debug`
- SAR 正例：clean SAR/INS, `range + Doppler`, CKF vs RF-SUF-only。
- SAR MC：`1`；reference samples：`256`。
- shadow runner：`/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/code/sar_shape_patch/run_zhu_ins_filter_rocrckf.m`
- 说明：本实验只在当前 worktree 使用 shadow runner 保存 sigma 历史，未修改北京项目源文件。

## SAR Shape / Reference Metrics

| group | algorithm | updates | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff | K better fraction | K gain |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| full | CKF-15D | 60 | 1.356e+00 | 1.884e-16 | 1.427e-10 | 1.302e-16 | 2.907e-08 | 0.033 | -0.000 |
| switch | CKF-15D | 48 | 1.695e+00 | 1.983e-16 | 1.427e-10 | 1.616e-16 | 3.033e-08 | 0.042 | -0.000 |
| full | RF-SUF-only-15D | 60 | 4.306e-03 | 7.507e-14 | 1.308e-02 | 5.234e-03 | 2.035e-02 | 1.000 | 0.439 |
| switch | RF-SUF-only-15D | 48 | 7.151e-04 | 7.420e-14 | 1.618e-02 | 5.871e-03 | 2.479e-02 | 1.000 | 0.431 |

## RF09 Tracking Negative Anchor

| scenario | algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff | K better fraction | K gain |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| RF09 `rho/theta/phi+3rhodot` | RF-SUF-only-15D | 1.644e-01 | 1.573e-01 | 1.549e-04 | 1.486e-04 | 1.985e-04 | 0.031 | -0.355 |

## Interpretation

- SAR 正例中 RF-SUF-only 的 `sigma_gram_diff=0.004`，说明 RF 点云也确实偏离标准 CKF 点云。
- 更关键的是，该偏离在 SAR `range + Doppler` 中带来 `Pzz/Pxz/K` used-vs-std 差异 `1.308e-02 / 5.234e-03 / 2.035e-02`，比 RF09 的 `1e-4` 量级更强。
- SAR 正例的 `K_better_fraction=1.000`、`K_gain=0.439`，而 RF09 tracking 为 `0.031 / -0.355`；这支持“RF 点云形状本身不是充分条件，量测统计结构决定这种形状是否有用”。
- 本结果仍是 T05 诊断，不是最终论文正式 MC 表；下一步应把该对照写入 RF activation findings，并决定是否继续做上一拍后验传播 reference。
