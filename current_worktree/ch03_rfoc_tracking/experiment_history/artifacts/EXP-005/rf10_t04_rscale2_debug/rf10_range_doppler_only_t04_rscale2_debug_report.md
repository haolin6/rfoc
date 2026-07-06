# rf10_range_doppler_only - t04_rscale2_debug Report

- Created at: `2026-07-05 11:32:00`
- Scenario title: RF10 SAR-like range+Doppler only / R x2
- MC runs: `1`
- Stress window: `[18.00, 52.00] s`
- Measurement boundary: single range+Doppler radar `range+Doppler`.
- Radar outage windows: `[22 29;42 46] s`.

## Design Before Running

- Design: Keep the RF08/RF09 S-turn, outage pressure, nonlinear RF propagation, and radar location, but remove angle measurements so the update is a SAR-like range+Doppler pair rather than rho/theta/phi/rhodot. Phase modifier: scale both range and Doppler noise by 2.
- Mechanism hypothesis: If the SAR positive case is driven by the range+Doppler measurement-statistics structure rather than direct velocity rank alone, stripping angle channels should create stronger Pzz/Pxz/K response than RF08/RF09. This checks whether RF10 needs a softer measurement update to expose RF point-cloud differences.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 1.290 | 1.636 | 1.000 | 1.000 |
| RF-SUF-only-15D | 0.110 | 0.136 | 0.443 | -0.254 | 1.210 | 1.373 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 0.073 | 0.175 | 0.672 | 0.088 | 1.107 | 1.217 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 0.001 | 0.074 | 0.000 | 0.000 | 1.029 | 1.416 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 0.107 | 0.168 | 0.393 | -0.414 | 1.194 | 1.378 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | 0.013 | 0.041 | 0.000 | 0.000 | 1.174 | 1.567 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 0.145 | 0.170 | 0.443 | -0.570 | 1.138 | 1.309 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | 0.058 | 0.053 | 0.000 | 0.000 | 1.073 | 1.445 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 0.015 | 0.058 | 0.738 | 0.157 | 0.967 | 1.277 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | -0.066 | -0.016 | 0.426 | -0.717 | 1.104 | 1.489 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | -0.050 | 0.148 | 0.623 | -0.040 | 1.198 | 1.400 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | -0.182 | 0.013 | 0.000 | 0.000 | 1.203 | 1.573 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 0.077 | 0.143 | 0.426 | -1.185 | 1.289 | 1.539 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | -0.046 | -0.000 | 0.000 | 0.000 | 1.308 | 1.740 | 1.000 | 1.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 2.267e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.910e-01 | 1.885e-01 | 2.219e-01 | 2.534e-01 | 2.519e-01 |
| RF-SUF+VelOC-like-15D | 7.824e-02 | 5.501e-02 | 1.193e-01 | 5.305e-02 | 1.553e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 8.725e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.072e-01 | 1.003e-01 | 1.832e-01 | 2.380e-01 | 3.062e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.194e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.234e-01 | 1.208e-01 | 2.150e-01 | 2.761e-01 | 3.858e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.422e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 8.261e-02 | 7.839e-02 | 1.555e-01 | 1.140e-01 | 1.964e-01 |
| RF-SUF+GeomOC-15D | 9.642e-02 | 9.394e-02 | 1.741e-01 | 3.193e-01 | 6.245e-01 |
| RF-SUF+PaperPVOC-15D | 1.189e-01 | 9.031e-02 | 1.152e-01 | 7.394e-02 | 1.727e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.463e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.517e-01 | 1.487e-01 | 2.225e-01 | 3.236e-01 | 6.258e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.742e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.443`, `K_gain=-0.254`).
- Performance pass: `pass` (stress pos gain=0.110, stress vel gain=0.136, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `pass` (`K_better_fraction=0.672`, `K_gain=0.088`).
- Performance pass: `pass` (stress pos gain=0.073, stress vel gain=0.175, consistency gain=0.000).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.074, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.393`, `K_gain=-0.414`).
- Performance pass: `pass` (stress pos gain=0.107, stress vel gain=0.168, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.013, stress vel gain=0.041, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.443`, `K_gain=-0.570`).
- Performance pass: `pass` (stress pos gain=0.145, stress vel gain=0.170, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.058, stress vel gain=0.053, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `pass` (`K_better_fraction=0.738`, `K_gain=0.157`).
- Performance pass: `pass` (stress pos gain=0.015, stress vel gain=0.058, consistency gain=0.000).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.426`, `K_gain=-0.717`).
- Performance pass: `fail` (stress pos gain=-0.066, stress vel gain=-0.016, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.623`, `K_gain=-0.040`).
- Performance pass: `pass` (stress pos gain=-0.050, stress vel gain=0.148, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.182, stress vel gain=0.013, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.426`, `K_gain=-1.185`).
- Performance pass: `pass` (stress pos gain=0.077, stress vel gain=0.143, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.046, stress vel gain=-0.000, consistency gain=0.104).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
