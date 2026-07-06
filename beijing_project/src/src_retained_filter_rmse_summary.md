# src 保留滤波器 RMSE 对比

- 创建时间：2026-05-07 01:34:29
- MC 次数：20
- 场景：`src/main.m` 几何，航向角 `+30 deg`，匹配区网格中心为目标点。
- 离线匹配区：50 个，`greedy_rec` 递推步长 `0.6 s`。
- 图像：`src_retained_filter_rmse_all.png`

![src retained filter RMSE](src_retained_filter_rmse_all.png)

| Filter | status | valid runs | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---|---:|---:|---:|---:|---:|
| IESKF-15D | ok | 20 | 217.969 | 10.307 | 56.2581 | 12.0721 |
| CKF-15D | ok | 20 | 187.544 | 8.13483 | 42.1008 | 8.17563 |
| Huber-CKF-15D | ok | 20 | 187.557 | 8.21331 | 41.4525 | 9.06796 |
| RCKF-RFOC-15D | ok | 20 | 187.303 | 7.95961 | 42.573 | 7.97881 |
| ROCRCKF-scalarR-15D | ok | 20 | 193.501 | 10.5996 | 46.1608 | 9.98112 |
| ROCRCKF-credGate-15D | ok | 20 | 187.208 | 8.42718 | 36.5964 | 10.1089 |
| DualR-IMM-CKF-15D | ok | 20 | 187.574 | 8.24004 | 44.2133 | 9.36191 |
| FixedLag-robust-15D | ok | 20 | 187.387 | 8.15617 | 43.4104 | 8.13035 |
| root alg_ckf_md_new -> gainGate-15D | ok | 20 | 188.532 | 9.0734 | 29.9296 | 9.10871 |
| root alg_fkf -> temporalDCS-15D | ok | 20 | 187.545 | 8.15005 | 42.5949 | 8.72229 |
| root alg_vbfkf -> ROCRCKF-gated-15D | ok | 20 | 187.223 | 8.3692 | 46.9048 | 10.1871 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 20 | 187.387 | 8.30553 | 43.1684 | 9.44199 |
