# EXP-006：RF10 update-level / geometry-level 贡献分析

本归档记录 RF10 的逐 update profile 诊断。该实验不改变滤波逻辑，只把已有 `diag_out` 中的 reference、shape、Fisher 指标按时间聚合输出，用于判断 RF10 的正响应来自哪些时段和几何条件。

## 归档内容

- `t07_update_profile_debug/`：1 次 MC profile debug。
- `t07_update_profile_screen/`：10 次 MC profile screen。
- `run_ch03_rfoc_tracking_smoke_t07_profile.m`：本轮 runner 快照。

每个结果目录新增：

- `ch03_rfoc_tracking_update_profile.csv`
- `ch03_rfoc_tracking_update_profile.md`

## 关键结果

RF10 10 次 MC profile screen 保持原 RF10 全局指标：

- RF-SUF-only `K_better_fraction=0.566`、`K_gain=0.116`；
- stress-window 位置/速度 RMSE 相对 CKF 小幅改善 `0.4% / 2.8%`；
- `Pzz/Pxz/K` used-vs-std diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01`。

但逐 update profile 显示，正响应不是均匀分布：

- top K-gain updates 主要集中在 `9.6-14.4 s` 的接近段，`range≈1814-2410 m`、`rhodot≈-136 到 -107 m/s`；
- 第二次 outage 后 `46.4 s` 也出现强正响应，`K_better_fraction=1.000`、per-update `K_gain=0.599`；
- bottom K-gain updates 集中在 `20.8-30.4 s`，其中 `29.6-30.4 s` 位于第一次 outage 后恢复段，per-update `K_gain≈-0.68 到 -0.70`；
- 分组均值显示 stress window 和 outage recovery 并非整体正向：stress-window mean per-update `K_gain=0.008`，outage recovery 为 `0.032`。

## 结论

RF10 的机制苗头来自局部几何 / 时段组合，而不是来自整个 stress window、整个 outage recovery 或单纯 `range+Doppler` 全局结构。下一步如果继续找正向场景，应围绕 `9.6-14.4 s` 的接近段和 `46.4 s` 的恢复点设计局部窗口实验；同时避开 `20.8-30.4 s` 的负响应几何，或分析该几何为什么让 RF 点云相对 reference 变差。

这说明 RF10 的能力边界进一步收窄为：`range+Doppler` 是必要的机制入口之一，但只有特定 range/rhodot 演化段会让 RF 点云继承变成更好的 `K` 统计。
