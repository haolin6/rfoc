# src Retained 15D Filter Smoke

- Created: 2026-05-07 01:21:56
- Scenario source: `src/main.m` geometry
- Heading sigma: +30 deg
- Grid center: target position
- Offline matching-area propagation dt: 0.6 s
- Loaded matching areas: 50

| Filter | mode | status | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos error/m | final vel error/(m/s) |
|---|---|---|---:|---:|---:|---:|
| IESKF-15D | `ieskf` | ok | 152.787 | 9.94322 | 51.4857 | 11.9595 |
| CKF-15D | `ckf` | ok | 163.898 | 8.00877 | 36.6218 | 8.367 |
| Huber-CKF-15D | `huber_ckf` | ok | 163.892 | 8.08262 | 35.6232 | 9.30371 |
| RCKF-RFOC-15D | `rckf` | ok | 163.927 | 7.90543 | 39.918 | 8.17124 |
| ROCRCKF-scalarR-15D | `rocrckf_tuned` | ok | 168.941 | 7.92717 | 41.5584 | 10.3263 |
| ROCRCKF-credGate-15D | `rocrckf_credibility_gated` | ok | 163.843 | 8.14824 | 30.6413 | 10.3209 |
| DualR-IMM-CKF-15D | `ckf_dual_r_imm` | ok | 164.053 | 8.13575 | 37.7721 | 9.39288 |
| FixedLag-robust-15D | `fixedlag_robust` | ok | 163.764 | 8.02355 | 37.3489 | 8.32011 |
| root alg_ckf_md_new -> gainGate-15D | `ckf_gain_gate` | ok | 164.682 | 8.81431 | 29.3785 | 9.18916 |
| root alg_fkf -> temporalDCS-15D | `ckf_temporal_dcs` | ok | 163.899 | 8.01823 | 36.8222 | 8.80622 |
| root alg_vbfkf -> ROCRCKF-gated-15D | `rocrckf_tuned_gated` | ok | 164.019 | 8.06946 | 41.4237 | 10.3193 |
| root alg_vbpr_srckf_lite -> DCS+Geom-15D | `ckf_dcs_geom_info` | ok | 163.786 | 8.23043 | 37.2637 | 9.58101 |
