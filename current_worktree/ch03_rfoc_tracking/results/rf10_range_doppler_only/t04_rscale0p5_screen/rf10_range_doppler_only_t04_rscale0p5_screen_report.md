# rf10_range_doppler_only - t04_rscale0p5_screen Report

- Created at: `2026-07-05 11:33:58`
- Scenario title: RF10 SAR-like range+Doppler only / R x0.5
- MC runs: `10`
- Stress window: `[18.00, 52.00] s`
- Measurement boundary: single range+Doppler radar `range+Doppler`.
- Radar outage windows: `[22 29;42 46] s`.

## Design Before Running

- Design: Keep the RF08/RF09 S-turn, outage pressure, nonlinear RF propagation, and radar location, but remove angle measurements so the update is a SAR-like range+Doppler pair rather than rho/theta/phi/rhodot. Phase modifier: scale both range and Doppler noise by 0.5.
- Mechanism hypothesis: If the SAR positive case is driven by the range+Doppler measurement-statistics structure rather than direct velocity rank alone, stripping angle channels should create stronger Pzz/Pxz/K response than RF08/RF09. This checks whether RF10 was limited by measurement noise being too loose.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 34.313 | 10.119 | 0.582 | 0.677 |
| RF-SUF-only-15D | 0.004 | 0.026 | 0.543 | 0.100 | 29.854 | 8.870 | 0.652 | 0.656 |
| RF-SUF+VelOC-like-15D | -0.159 | -0.075 | 0.413 | -0.126 | 28.073 | 5.672 | 0.740 | 0.780 |
| CKF+VelOC-like-15D | -0.071 | -0.043 | 0.000 | 0.000 | 12.389 | 4.701 | 0.826 | 0.866 |
| RF-SUF+WeakVelOC-15D | -0.057 | -0.019 | 0.456 | -0.064 | 21.881 | 6.227 | 0.714 | 0.771 |
| CKF+WeakVelOC-15D | -0.023 | -0.015 | 0.000 | 0.000 | 16.372 | 6.212 | 0.708 | 0.769 |
| RF-SUF+IndirectOC-15D | -0.042 | -0.006 | 0.472 | -0.042 | 20.220 | 6.369 | 0.713 | 0.756 |
| CKF+IndirectOC-15D | -0.065 | -0.042 | 0.000 | 0.000 | 21.471 | 6.594 | 0.713 | 0.753 |
| RF-SUF+PosOC-15D | -0.113 | -0.056 | 0.407 | -0.205 | 15.032 | 5.905 | 0.756 | 0.773 |
| RF-SUF+GeomOC-15D | 0.005 | 0.020 | 0.459 | -0.068 | 6.852 | 4.802 | 0.789 | 0.819 |
| RF-SUF+PaperPVOC-15D | -0.050 | -0.020 | 0.508 | -0.010 | 11.407 | 5.787 | 0.730 | 0.744 |
| CKF+PaperPVOC-15D | -0.019 | -0.012 | 0.000 | 0.000 | 9.879 | 5.113 | 0.789 | 0.815 |
| RF-SUF+NonPVOC-15D | -0.041 | -0.045 | 0.456 | -0.172 | 27.272 | 7.350 | 0.696 | 0.728 |
| CKF+NonPVOC-15D | -0.147 | -0.135 | 0.000 | 0.000 | 26.223 | 8.556 | 0.658 | 0.743 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 3.873e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 7.528e-01 | 2.320e-01 | 2.340e-01 | 1.358e-01 | 2.816e-01 |
| RF-SUF+VelOC-like-15D | 1.237e-01 | 1.153e-01 | 2.373e-01 | 1.653e-01 | 3.526e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.877e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 2.007e-01 | 1.554e-01 | 2.322e-01 | 1.683e-01 | 3.277e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 2.128e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.654e+00 | 1.829e-01 | 2.188e-01 | 1.756e-01 | 3.439e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 2.484e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.337e-01 | 1.286e-01 | 2.123e-01 | 1.867e-01 | 3.508e-01 |
| RF-SUF+GeomOC-15D | 8.003e-01 | 1.316e-01 | 2.007e-01 | 1.488e-01 | 3.065e-01 |
| RF-SUF+PaperPVOC-15D | 1.964e-01 | 1.892e-01 | 2.048e-01 | 1.454e-01 | 3.152e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 2.909e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 2.199e-01 | 1.904e-01 | 2.373e-01 | 1.834e-01 | 3.791e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.830e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.543`, `K_gain=0.100`).
- Performance pass: `pass` (stress pos gain=0.004, stress vel gain=0.026, consistency gain=4.458).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.413`, `K_gain=-0.126`).
- Performance pass: `pass` (stress pos gain=-0.159, stress vel gain=-0.075, consistency gain=6.240).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.071, stress vel gain=-0.043, consistency gain=21.924).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.456`, `K_gain=-0.064`).
- Performance pass: `pass` (stress pos gain=-0.057, stress vel gain=-0.019, consistency gain=12.431).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.023, stress vel gain=-0.015, consistency gain=17.940).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.472`, `K_gain=-0.042`).
- Performance pass: `pass` (stress pos gain=-0.042, stress vel gain=-0.006, consistency gain=14.093).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.065, stress vel gain=-0.042, consistency gain=12.841).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.407`, `K_gain=-0.205`).
- Performance pass: `pass` (stress pos gain=-0.113, stress vel gain=-0.056, consistency gain=19.280).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.459`, `K_gain=-0.068`).
- Performance pass: `pass` (stress pos gain=0.005, stress vel gain=0.020, consistency gain=27.461).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.508`, `K_gain=-0.010`).
- Performance pass: `pass` (stress pos gain=-0.050, stress vel gain=-0.020, consistency gain=22.906).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.019, stress vel gain=-0.012, consistency gain=24.434).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.456`, `K_gain=-0.172`).
- Performance pass: `pass` (stress pos gain=-0.041, stress vel gain=-0.045, consistency gain=7.040).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.147, stress vel gain=-0.135, consistency gain=8.090).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
