# EXP-003：RF09 T05 postprop reference 诊断

本归档对应 `T05-postprop-reference`。

## 内容

- `t05_postprop_ref_debug/`：1 次 MC smoke，验证 postprop reference 诊断链路。
- `t05_postprop_ref_screen/`：10 次 MC screen，用于判断 reference 口径是否改变 RF09 机制结论。
- `run_ch03_rfoc_tracking_smoke_postprop.m`：本次 runner 快照。
- `t05_postprop_reference_design.md`：实验设计文档。

## 关键结论

RF-SUF-only 在 Gaussian reference 下仍为 `K_better_fraction=0.031`、`K_gain=-0.355`；换成上一拍后验传播 reference 后变为 `K_better_fraction=0.318`、`K_gain=-0.030`，ESS fraction 为 `0.651`。

postprop reference 使 RF09 负结果变缓，但没有让 RF-SUF-only 越过机制筛选线 `0.60 / 0.02`。因此，Gaussian `P_pred` reference 不是 RF09 失败的主要解释；当前 `rho/theta/phi+3rhodot` 量测统计仍没有把 RF 点云变成更好的 `K`。
