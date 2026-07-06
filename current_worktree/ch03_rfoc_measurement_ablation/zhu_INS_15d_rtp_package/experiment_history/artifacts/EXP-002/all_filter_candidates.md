# 全部候选滤波器与15维移植关系

本表保留了原根目录六维滤波器的来源文件，并说明它们在 15 维 INS/SAR 误差状态中的等价机制。多个六维算法若落到同一 15 维机制，会共享一次蒙特卡洛运行结果。

| 候选名 | 来源 | 15维执行机制 | 源文件 | 移植说明 |
|---|---:|---|---|---|
| IESKF-15D | native15d | ieskf_base | zhu_INS/src/run_zhu_ins_filter.m | Native 15D iterated ESKF baseline. |
| CKF-15D | native15d | ckf_base | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D cubature Kalman baseline. |
| Huber-CKF-15D | native15d | huber_ckf | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D channel-wise Huber robust CKF. |
| RCKF-RFOC-15D | native15d | rckf_rfoc | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D resampling-free and observability-constrained CKF. |
| ROCRCKF-matrixR-15D | native15d | rocrckf_matrixr | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D ROCRCKF with matrix inverse-Wishart R learning. |
| ROCRCKF-scalarR-15D | native15d | rocrckf_scalarr | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D ROCRCKF scalar R-ratio version. |
| ROCRCKF-credGate-15D | native15d | rocrckf_credgate | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D ROCRCKF with channel and window credibility gates. |
| DualR-IMM-CKF-15D | native15d | dualr_imm_ckf | zhu_INS/src/run_zhu_ins_filter_rocrckf.m | Native 15D dual-R IMM CKF. |
| FixedLag-robust-15D | native15d | fixedlag_robust | zhu_INS/src/fixedlag_robust_sar_smoother.m | Native 15D fixed-lag robust SAR smoother feedback. |
| root alg_srckf -> CKF-15D | ported6d | ckf_base | filters/alg_srckf.m | Six-dimensional SRCKF rewritten as the 15D CKF measurement update. |
| root alg_ckf_md_new -> gainGate-15D | ported6d | ckf_gain_gate | filters/alg_ckf_md_new.m | Mahalanobis-distance detector rewritten as 15D NIS/window gain gating. |
| root alg_fkf -> temporalDCS-15D | ported6d | ckf_temporal_dcs | filters/alg_fkf.m | Fractional-measurement idea rewritten as temporal residual down-weighting in 15D. |
| root alg_adaptive_fkf -> temporalDCS-15D | ported6d | ckf_temporal_dcs | filters/alg_adaptive_fkf.m | Adaptive branch count rewritten as the same 15D temporal DCS attenuation mechanism. |
| root alg_tail_measurement_fkf -> temporalDCS-15D | ported6d | ckf_temporal_dcs | filters/alg_tail_measurement_fkf.m | Tail-triggered update rewritten as 15D temporal DCS measurement attenuation. |
| root alg_vbfkf -> ROCRCKF-gated-15D | ported6d | rocrckf_tuned_gated | filters/alg_vbfkf.m | VB-FKF R adaptation rewritten as scalar VB-R with a 15D update gate. |
| root alg_vbsrckf -> ROCRCKF-matrixR-15D | ported6d | rocrckf_eq23 | filters/alg_vbsrckf.m | VB-SRCKF rewritten as 15D VB-R CKF with covariance split. |
| root alg_vbsrckf_fixed -> ROCRCKF-scalarR-15D | ported6d | rocrckf_scalarr | filters/alg_vbsrckf_fixed.m | Fixed VB-SRCKF IW-mean idea rewritten as 15D scalar R-ratio learning. |
| root alg_dual_vbsrckf -> DualR-IMM-15D | ported6d | dualr_imm_ckf | filters/alg_dual_vbsrckf.m | Dual slow/fast R structure rewritten as the 15D dual-R IMM CKF. |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ported6d | ckf_dcs_geom_info | filters/alg_vbpr_srckf_lite.m | Joint P/R light prototype rewritten as residual and geometry proxy scaling. |
| root alg_vbpr_srckf_nees -> gainGate-15D | ported6d | ckf_gain_gate | filters/alg_vbpr_srckf_nees.m | Truth-NEES diagnostic prototype rewritten with observable NIS gate in 15D. |
| root alg_vbpr_srckf_proxy -> gainGate-15D | ported6d | ckf_gain_gate | filters/alg_vbpr_srckf_proxy.m | Posterior-correction proxy rewritten as 15D gain shrink gating. |
| root alg_vbpr_srckf_proxy_v2 -> DCS+Geom-15D | ported6d | ckf_dcs_geom_info | filters/alg_vbpr_srckf_proxy_v2.m | Innovation-excess and sensitivity split rewritten as 15D DCS plus geometry scaling. |
| root alg_vbpr_srckf_proxy_v3 -> DCS+Geom-15D | ported6d | ckf_dcs_geom_info | filters/alg_vbpr_srckf_proxy_v3.m | Posterior energy proxy rewritten as the same 15D observable proxy family. |
| root alg_vbpr_srckf_proxy_v4 -> DCS+Geom-15D | ported6d | ckf_dcs_geom_info | filters/alg_vbpr_srckf_proxy_v4.m | Q-side VB prototype rewritten as bounded 15D residual and geometry scaling. |
| root alg_vbpr_srckf_proxy_v5 -> ROCRCKF-gated-15D | ported6d | rocrckf_tuned_gated | filters/alg_vbpr_srckf_proxy_v5.m | R-first then Q-later rule rewritten as gated scalar VB-R in 15D. |
| root alg_vspgaf -> ROCRCKF-gated-15D | ported6d | rocrckf_tuned_gated | filters/alg_vspgaf.m | VS-PGAF R adaptation rewritten as 15D scalar VB-R with fractional-style gating. |
| root alg_proxy_rq_cm -> DCS+Geom-15D | ported6d | ckf_dcs_geom_info | filters/alg_proxy_rq_cm.m | R/Q covariance-matching proxy rewritten as 15D residual plus geometry scaling. |

## 全部候选结果

### clean

| 候选名 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 失败次数 |
|---|---:|---:|---:|---:|---:|---:|
| IESKF-15D | ok | 382.169 | 14.3009 | NA | NA | 0 |
| CKF-15D | ok | 413.263 | 9.02051 | NA | NA | 0 |
| Huber-CKF-15D | ok | 413.316 | 9.11181 | NA | NA | 0 |
| RCKF-RFOC-15D | ok | 411.775 | 8.24621 | NA | NA | 0 |
| ROCRCKF-matrixR-15D | ok | 426.198 | 16.841 | NA | NA | 0 |
| ROCRCKF-scalarR-15D | ok | 417.802 | 12.3373 | NA | NA | 0 |
| ROCRCKF-credGate-15D | ok | 411.044 | 9.79324 | NA | NA | 0 |
| DualR-IMM-CKF-15D | ok | 413.207 | 9.07386 | NA | NA | 0 |
| FixedLag-robust-15D | ok | 413.238 | 9.04277 | NA | NA | 0 |
| CKF-15D | ok | 413.263 | 9.02051 | NA | NA | 0 |
| root alg_ckf_md_new -> gainGate-15D | ok | 416.489 | 11.0454 | NA | NA | 0 |
| root alg_fkf -> temporalDCS-15D | ok | 413.275 | 9.03759 | NA | NA | 0 |
| root alg_fkf -> temporalDCS-15D | ok | 413.275 | 9.03759 | NA | NA | 0 |
| root alg_fkf -> temporalDCS-15D | ok | 413.275 | 9.03759 | NA | NA | 0 |
| root alg_vbfkf -> ROCRCKF-gated-15D | ok | 410.826 | 9.52532 | NA | NA | 0 |
| root alg_vbsrckf -> ROCRCKF-matrixR-15D | ok | 424.893 | 16.1108 | NA | NA | 0 |
| ROCRCKF-scalarR-15D | ok | 417.802 | 12.3373 | NA | NA | 0 |
| DualR-IMM-CKF-15D | ok | 413.207 | 9.07386 | NA | NA | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 412.856 | 9.1229 | NA | NA | 0 |
| root alg_ckf_md_new -> gainGate-15D | ok | 416.489 | 11.0454 | NA | NA | 0 |
| root alg_ckf_md_new -> gainGate-15D | ok | 416.489 | 11.0454 | NA | NA | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 412.856 | 9.1229 | NA | NA | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 412.856 | 9.1229 | NA | NA | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 412.856 | 9.1229 | NA | NA | 0 |
| root alg_vbfkf -> ROCRCKF-gated-15D | ok | 410.826 | 9.52532 | NA | NA | 0 |
| root alg_vbfkf -> ROCRCKF-gated-15D | ok | 410.826 | 9.52532 | NA | NA | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 412.856 | 9.1229 | NA | NA | 0 |

### outlier_only

| 候选名 | 状态 | 全程位置RMSE(m) | 全程速度RMSE(m/s) | 粗差位置RMSE(m) | 粗差速度RMSE(m/s) | 失败次数 |
|---|---:|---:|---:|---:|---:|---:|
| IESKF-15D | ok | 382.591 | 14.3499 | 116.271 | 13.6043 | 0 |
| CKF-15D | ok | 413.435 | 9.21309 | 54.6178 | 9.64483 | 0 |
| Huber-CKF-15D | ok | 413.525 | 9.3278 | 55.4004 | 9.79717 | 0 |
| RCKF-RFOC-15D | ok | 411.962 | 8.4472 | 54.5911 | 8.47483 | 0 |
| ROCRCKF-matrixR-15D | ok | 426.705 | 16.8243 | 104.85 | 18.2153 | 0 |
| ROCRCKF-scalarR-15D | ok | 417.945 | 12.3494 | 52.4087 | 10.9931 | 0 |
| ROCRCKF-credGate-15D | ok | 411.485 | 10.1889 | 57.5896 | 10.3472 | 0 |
| DualR-IMM-CKF-15D | ok | 413.554 | 9.50656 | 56.3093 | 9.85745 | 0 |
| FixedLag-robust-15D | ok | 413.408 | 9.2337 | 54.6017 | 9.66413 | 0 |
| CKF-15D | ok | 413.435 | 9.21309 | 54.6178 | 9.64483 | 0 |
| root alg_ckf_md_new -> gainGate-15D | ok | 416.91 | 11.1886 | 80.0843 | 11.6044 | 0 |
| root alg_fkf -> temporalDCS-15D | ok | 413.456 | 9.23803 | 54.7719 | 9.67143 | 0 |
| root alg_fkf -> temporalDCS-15D | ok | 413.456 | 9.23803 | 54.7719 | 9.67143 | 0 |
| root alg_fkf -> temporalDCS-15D | ok | 413.456 | 9.23803 | 54.7719 | 9.67143 | 0 |
| root alg_vbfkf -> ROCRCKF-gated-15D | ok | 411.071 | 9.75395 | 54.0578 | 9.93618 | 0 |
| root alg_vbsrckf -> ROCRCKF-matrixR-15D | ok | 425.447 | 16.0747 | 106.966 | 17.0652 | 0 |
| ROCRCKF-scalarR-15D | ok | 417.945 | 12.3494 | 52.4087 | 10.9931 | 0 |
| DualR-IMM-CKF-15D | ok | 413.554 | 9.50656 | 56.3093 | 9.85745 | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 413.038 | 9.30236 | 54.6155 | 9.75367 | 0 |
| root alg_ckf_md_new -> gainGate-15D | ok | 416.91 | 11.1886 | 80.0843 | 11.6044 | 0 |
| root alg_ckf_md_new -> gainGate-15D | ok | 416.91 | 11.1886 | 80.0843 | 11.6044 | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 413.038 | 9.30236 | 54.6155 | 9.75367 | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 413.038 | 9.30236 | 54.6155 | 9.75367 | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 413.038 | 9.30236 | 54.6155 | 9.75367 | 0 |
| root alg_vbfkf -> ROCRCKF-gated-15D | ok | 411.071 | 9.75395 | 54.0578 | 9.93618 | 0 |
| root alg_vbfkf -> ROCRCKF-gated-15D | ok | 411.071 | 9.75395 | 54.0578 | 9.93618 | 0 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | ok | 413.038 | 9.30236 | 54.6155 | 9.75367 | 0 |

