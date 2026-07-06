# EXP-002：SAR 正例 vs RF09 负例 shape 链条对照

本归档保存 2026-07-05 运行的 T05 正负对照诊断。

## 归档内容

- `t05_sar_shape_screen/`：10 次 MC、512 reference samples 的 SAR `range + Doppler` 正例 shape 对照结果。
- `run_ch03_sar_rf09_shape_contrast.m`：本轮诊断 runner。
- `run_zhu_ins_filter_rocrckf_shadow.m`：从北京项目复制到当前 worktree 的 shadow runner，仅新增 `SigmaPred_history` / `SigmaDynResidual_history` 记录；北京项目源文件未修改。

## 核心结论

SAR 正例中，`RF-SUF-only` 的 `Pzz/Pxz/K` used-vs-std 差异为 `1.432e-02 / 5.093e-03 / 1.885e-02`，`K_better_fraction=0.983`、`K_gain=0.587`。RF09 tracking 负例中，同类 `Pzz/Pxz/K` 差异只有 `1.55e-4 / 1.49e-4 / 1.98e-4`，`K_better_fraction=0.031`、`K_gain=-0.355`。

这说明 RF 点云形状本身不是充分条件；关键是该点云形状能否被量测非线性统计转化为更接近 high-sample reference 的 `Pzz/Pxz/K`。当前证据支持 SAR `range + Doppler` 的统计结构能放大并利用 RF 点云，而 RF09 `rho/theta/phi+3rhodot` 不能。
