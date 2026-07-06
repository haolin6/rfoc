# 15维滤波器武器库全程 RMSE 对照

本页基于 `results/latest/filter_screening_15d_results.mat`，没有重新跑蒙特卡洛，只是把已经完成的 20 次结果按“武器库”视角重新整理和作图。

图的 x 轴保留全程；y 轴上限有意压低，用来区分收敛后的算法差异。因此 0-6 s 左右的初始化大峰值会被截断，但全程 RMSE 数值仍在表格中保留。

## 图

每个场景有两张图：`all` 是所有武器库算法放在同一张图里；`grouped` 把算法分成两组，便于逐条辨认。

- [arsenal_rmse_clean_all.png](../results/latest/arsenal_rmse_clean_all.png)
- [arsenal_rmse_clean_grouped.png](../results/latest/arsenal_rmse_clean_grouped.png)
- [arsenal_rmse_outlier_only_all.png](../results/latest/arsenal_rmse_outlier_only_all.png)
- [arsenal_rmse_outlier_only_grouped.png](../results/latest/arsenal_rmse_outlier_only_grouped.png)

## 主图中绘制的算法

| 图例标签 | 执行机制 | 对应候选/根目录算法 | 为什么值得放进武器库 |
|---|---|---|---|
| IESKF | `ieskf_base` | IESKF-15D | 位置全程 RMSE 很低，适合作为位置优先参照；速度和粗差窗口较弱。 |
| CKF/SRCKF | `ckf_base` | CKF-15D<br>root alg_srckf -> CKF-15D | 基础 CKF/SRCKF 参照，是判断其他鲁棒机制是否真的有收益的锚点。 |
| Huber-CKF | `huber_ckf` | Huber-CKF-15D | 通道级 Huber 膨胀，结构简单，适合温和粗差备选。 |
| RCKF-RFOC | `rckf_rfoc` | RCKF-RFOC-15D | 本次综合分数最好，速度和粗差窗口速度表现稳。 |
| ROCRCKF-scalarR | `rocrckf_scalarr` | ROCRCKF-scalarR-15D<br>root alg_vbsrckf_fixed -> ROCRCKF-scalarR-15D | 粗差窗口位置最好，是 ROCRCKF 家族必须保留的主力。 |
| ROCRCKF-credGate | `rocrckf_credgate` | ROCRCKF-credGate-15D | 全程位置表现很强，前次经验也显示它有潜力；这次只是粗差窗口不占优。 |
| DualR-IMM | `dualr_imm_ckf` | DualR-IMM-CKF-15D<br>root alg_dual_vbsrckf -> DualR-IMM-15D | 双 R 模型切换，代表另一类慢/快噪声解释路径。 |
| FixedLag | `fixedlag_robust` | FixedLag-robust-15D | 固定滞后反馈机制，和单帧鲁棒滤波不同，适合保留作结构性备选。 |
| gainGate | `ckf_gain_gate` | root alg_ckf_md_new -> gainGate-15D<br>root alg_vbpr_srckf_nees -> gainGate-15D<br>root alg_vbpr_srckf_proxy -> gainGate-15D | 马氏/NIS 门控机制，当前粗差位置弱，但适合做触发式保护对照。 |
| temporalDCS | `ckf_temporal_dcs` | root alg_fkf -> temporalDCS-15D<br>root alg_adaptive_fkf -> temporalDCS-15D<br>root alg_tail_measurement_fkf -> temporalDCS-15D | 对应 FKF/tail FKF 的15维移植，整体接近 CKF，代价小。 |
| ROCRCKF-gated | `rocrckf_tuned_gated` | root alg_vbfkf -> ROCRCKF-gated-15D<br>root alg_vbpr_srckf_proxy_v5 -> ROCRCKF-gated-15D<br>root alg_vspgaf -> ROCRCKF-gated-15D | 门控 scalar VB-R 家族，位置表现好，代表 VS-PGAF/VB-FKF 类思路。 |
| DCS+Geom | `ckf_dcs_geom_info` | root alg_vbpr_srckf_lite -> DCS+Geom-15D<br>root alg_vbpr_srckf_proxy_v2 -> DCS+Geom-15D<br>root alg_vbpr_srckf_proxy_v3 -> DCS+Geom-15D<br>root alg_vbpr_srckf_proxy_v4 -> DCS+Geom-15D<br>root alg_proxy_rq_cm -> DCS+Geom-15D | 残差时序 + 几何信息代理，代表 P/R 代理调节类移植。 |

## 指标表

| 图例标签 | 综合分数 | clean位置 | clean速度 | 粗差场景全程位置 | 粗差场景全程速度 | 粗差窗口位置 | 粗差窗口速度 |
|---|---:|---:|---:|---:|---:|---:|---:|
| IESKF | 1.5428 | 382.169 | 14.301 | 382.591 | 14.350 | 116.271 | 13.604 |
| CKF/SRCKF | 1.0878 | 413.263 | 9.021 | 413.435 | 9.213 | 54.618 | 9.645 |
| Huber-CKF | 1.0974 | 413.316 | 9.112 | 413.525 | 9.328 | 55.400 | 9.797 |
| RCKF-RFOC | 1.0326 | 411.775 | 8.246 | 411.962 | 8.447 | 54.591 | 8.475 |
| ROCRCKF-scalarR | 1.2401 | 417.802 | 12.337 | 417.945 | 12.349 | 52.409 | 10.993 |
| ROCRCKF-credGate | 1.1441 | 411.044 | 9.793 | 411.485 | 10.189 | 57.590 | 10.347 |
| DualR-IMM | 1.1042 | 413.207 | 9.074 | 413.554 | 9.507 | 56.309 | 9.857 |
| FixedLag | 1.0890 | 413.238 | 9.043 | 413.408 | 9.234 | 54.602 | 9.664 |
| gainGate | 1.2901 | 416.489 | 11.045 | 416.910 | 11.189 | 80.084 | 11.604 |
| temporalDCS | 1.0897 | 413.275 | 9.038 | 413.456 | 9.238 | 54.772 | 9.671 |
| ROCRCKF-gated | 1.1105 | 410.826 | 9.525 | 411.071 | 9.754 | 54.058 | 9.936 |
| DCS+Geom | 1.0934 | 412.856 | 9.123 | 413.038 | 9.302 | 54.615 | 9.754 |

## 没画进主图的算法

| 算法 | 执行机制 | 原因 |
|---|---|---|
| ROCRCKF-matrixR-15D | `rocrckf_matrixr` | 这次 matrix-R / eq23 族速度和粗差窗口明显拖后腿：粗差位置 104.850 m，粗差速度 18.215 m/s，放进图会压缩其他曲线的可读性。 |
| root alg_vbsrckf -> ROCRCKF-matrixR-15D | `rocrckf_eq23` | 这次 matrix-R / eq23 族速度和粗差窗口明显拖后腿：粗差位置 106.966 m，粗差速度 17.065 m/s，放进图会压缩其他曲线的可读性。 |

## 检查结论

- `ROCRCKF-credGate-15D` 不应简单淘汰：它的 clean/outlier 全程位置 RMSE 都很靠前，只是在粗差窗口位置和速度上不如 `scalarR` / `RCKF-RFOC`。
- `root alg_vbfkf -> ROCRCKF-gated-15D` 也值得保留：它对应 `alg_vbfkf`、`alg_vbpr_srckf_proxy_v5`、`alg_vspgaf` 这一类门控 VB-R 思路，位置指标好，速度略有代价。
- `DualR-IMM-CKF-15D`、`Huber-CKF-15D`、`gainGate-15D` 的优势没有前两类突出，但代表不同鲁棒触发方式，最终场景未定时适合作为备选武器。
- `IESKF-15D` 位置全程 RMSE 很低，但速度和粗差窗口明显弱，建议只作为位置优先场景的参照，不作为默认鲁棒主力。
