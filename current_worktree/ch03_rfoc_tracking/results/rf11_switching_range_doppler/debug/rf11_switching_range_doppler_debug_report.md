# rf11_switching_range_doppler - debug Report

- Created at: `2026-07-05 11:29:25`
- Scenario title: RF11 SAR-like switching range+Doppler
- MC runs: `1`
- Stress window: `[18.00, 52.00] s`
- Measurement boundary: switching range+Doppler reference centers `range+Doppler`.
- Radar outage windows: `[22 29;42 46] s`.

## Design Before Running

- Design: Keep the RF10 range+Doppler measurement and RF08/RF09 motion pressure, but switch the effective range-Doppler reference station across several separated matching-area centers at radar updates.
- Mechanism hypothesis: If RF10 is limited by one fixed line of sight, SAR-like matching-area switching should make the range+Doppler measurement statistics respond more strongly to propagated RF point-cloud shape.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.189 | 2.458 | 1.000 | 0.920 |
| RF-SUF-only-15D | -0.004 | 0.003 | 0.164 | 0.039 | 2.183 | 2.451 | 1.000 | 0.920 |
| RF-SUF+VelOC-like-15D | -0.296 | -0.092 | 0.148 | 0.095 | 2.174 | 1.462 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | -0.277 | -0.094 | 0.000 | 0.000 | 2.161 | 1.467 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | -0.082 | -0.005 | 0.148 | 0.077 | 2.178 | 2.123 | 1.000 | 0.954 |
| CKF+WeakVelOC-15D | -0.065 | -0.013 | 0.000 | 0.000 | 2.181 | 2.144 | 1.000 | 0.953 |
| RF-SUF+IndirectOC-15D | -0.066 | 0.004 | 0.148 | 0.006 | 2.195 | 2.144 | 1.000 | 0.954 |
| CKF+IndirectOC-15D | -0.060 | 0.005 | 0.000 | 0.000 | 2.186 | 2.144 | 1.000 | 0.958 |
| RF-SUF+PosOC-15D | -0.507 | -0.078 | 0.197 | -0.019 | 1.594 | 2.447 | 1.000 | 0.979 |
| RF-SUF+GeomOC-15D | -0.238 | -0.105 | 0.148 | -0.000 | 1.843 | 2.443 | 1.000 | 0.973 |
| RF-SUF+PaperPVOC-15D | -0.571 | -0.101 | 0.148 | 0.077 | 1.446 | 1.436 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | -0.566 | -0.101 | 0.000 | 0.000 | 1.445 | 1.437 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | -0.023 | -0.086 | 0.148 | 0.048 | 2.236 | 2.291 | 1.000 | 0.955 |
| CKF+NonPVOC-15D | -0.011 | -0.090 | 0.000 | 0.000 | 2.228 | 2.301 | 1.000 | 0.954 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 7.668e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.830e-01 | 1.715e-01 | 5.424e-04 | 4.990e-04 | 3.711e-03 |
| RF-SUF+VelOC-like-15D | 1.283e-01 | 1.239e-01 | 4.779e-04 | 4.028e-04 | 4.247e-03 |
| CKF+VelOC-like-15D | 0.000e+00 | 6.617e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.597e-01 | 1.567e-01 | 6.872e-04 | 5.988e-04 | 5.639e-03 |
| CKF+WeakVelOC-15D | 0.000e+00 | 7.376e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.475e-01 | 1.344e-01 | 4.077e-04 | 5.069e-04 | 2.442e-03 |
| CKF+IndirectOC-15D | 0.000e+00 | 7.150e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.512e-01 | 1.415e-01 | 4.109e-04 | 6.922e-04 | 3.430e-03 |
| RF-SUF+GeomOC-15D | 1.521e-01 | 1.444e-01 | 3.998e-04 | 4.623e-04 | 3.133e-03 |
| RF-SUF+PaperPVOC-15D | 1.242e-01 | 1.188e-01 | 7.662e-04 | 7.175e-04 | 6.249e-03 |
| CKF+PaperPVOC-15D | 0.000e+00 | 6.249e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.703e-01 | 1.638e-01 | 3.724e-04 | 4.497e-04 | 3.781e-03 |
| CKF+NonPVOC-15D | 0.000e+00 | 7.223e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.164`, `K_gain=0.039`).
- Performance pass: `pass` (stress pos gain=-0.004, stress vel gain=0.003, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.148`, `K_gain=0.095`).
- Performance pass: `fail` (stress pos gain=-0.296, stress vel gain=-0.092, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.277, stress vel gain=-0.094, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.148`, `K_gain=0.077`).
- Performance pass: `pass` (stress pos gain=-0.082, stress vel gain=-0.005, consistency gain=0.026).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.065, stress vel gain=-0.013, consistency gain=0.027).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.148`, `K_gain=0.006`).
- Performance pass: `pass` (stress pos gain=-0.066, stress vel gain=0.004, consistency gain=0.026).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.060, stress vel gain=0.005, consistency gain=0.022).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.197`, `K_gain=-0.019`).
- Performance pass: `pass` (stress pos gain=-0.507, stress vel gain=-0.078, consistency gain=0.001).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.148`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.238, stress vel gain=-0.105, consistency gain=0.007).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.148`, `K_gain=0.077`).
- Performance pass: `fail` (stress pos gain=-0.571, stress vel gain=-0.101, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.566, stress vel gain=-0.101, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.148`, `K_gain=0.048`).
- Performance pass: `pass` (stress pos gain=-0.023, stress vel gain=-0.086, consistency gain=0.047).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.011, stress vel gain=-0.090, consistency gain=0.039).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
