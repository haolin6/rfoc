# EXP-004：RF10 SAR-like range+Doppler only screen

本归档对应 RF10：把 RF08/RF09 的三维角距量测改成更接近 SAR 的 `range + Doppler` 两维量测。

## 内容

- `debug/`：1 次 MC smoke，验证 `range+Doppler` 量测模型和 `cfg.angle_indices` 泛化后的残差链路。
- `screen/`：10 次 MC screen，用于判断 RF10 是否形成稳定机制苗头。
- `angle_indices_regression/`：RF09 回归 smoke，确认共享量测残差改动未破坏 `rho/theta/phi+3rhodot`。
- `run_ch03_rfoc_tracking_smoke_rf10.m`：本次 runner 快照。

## 关键结论

RF10 的 RF-SUF-only 没有达到 screen 通过线，但已经从 RF09 的明确负结果变成机制苗头：

- RF-SUF-only `K_better_fraction=0.566`，`K_gain=0.116`；
- `Pzz/Pxz/K` used-vs-std diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01`；
- stress-window 位置/速度 RMSE 相对 CKF 改善约 `0.4% / 2.8%`；
- RF09 回归 smoke 仍保持 `K_better_fraction=0.033`、`K_gain=-0.444`，说明新量测残差逻辑未破坏旧场景。

RF10 说明：`range+Doppler` 量测统计结构确实能显著放大 RF 点云对 `Pzz/Pxz/K` 的影响，但单一固定雷达的 `range+Doppler` 还不足以通过筛选。下一步应加入 SAR-like 的视线/匹配区切换，而不是退回继续堆 `rhodot` 视线。
