# rf13b_sar_matching_stats - screen Report

- Created at: `2026-07-06 14:11:34`
- Scenario title: RF13-B full SAR matching-area statistics proxy
- MC runs: `10`
- Stress window: `[0.00, 36.00] s`
- Measurement boundary: SAR matching-area full statistics proxy `SAR range+Hz-Doppler`.
- Landmark schedule proxy: `252` candidates, `50` preloaded, `8` active unique landmarks.
- Landmark switch fraction: `1.000`; visible preloaded count mean/min/max: `50.0 / 50 / 50`.

- SAR statistics: `lambda=0.03 m`, `sigma_R=3 m`, `sigma_fd=20 Hz`, `landmark_std=8 m`.


## Design Before Running

- Design: After RF13-A failed, keep the same ground landmark schedule but replace m/s range-rate with SAR Hz Doppler and landmark-std equivalent measurement covariance.
- Mechanism hypothesis: If Beijing SAR/INS gains require full SAR statistics rather than schedule form alone, adding Hz Doppler and R_eq may recover RF Pzz/Pxz/K response that RF13-A lost.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 7.442 | 3.775 | 0.785 | 0.918 |
| RF-SUF-only-15D | -0.015 | -0.006 | 0.167 | -0.136 | 11.690 | 4.213 | 0.780 | 0.886 |
| RF-SUF+VelOC-like-15D | -0.025 | 0.004 | 0.192 | -0.112 | 7.775 | 2.387 | 0.812 | 0.989 |
| CKF+VelOC-like-15D | -0.007 | -0.019 | 0.000 | 0.000 | 5.355 | 2.333 | 0.838 | 0.983 |
| RF-SUF+WeakVelOC-15D | -0.018 | 0.022 | 0.197 | -0.108 | 9.442 | 2.927 | 0.784 | 0.966 |
| CKF+WeakVelOC-15D | 0.001 | 0.002 | 0.000 | 0.000 | 6.292 | 2.906 | 0.793 | 0.967 |
| RF-SUF+IndirectOC-15D | -0.028 | 0.012 | 0.173 | -0.089 | 9.262 | 2.923 | 0.781 | 0.971 |
| CKF+IndirectOC-15D | 0.001 | 0.014 | 0.000 | 0.000 | 6.056 | 2.752 | 0.798 | 0.976 |
| RF-SUF+PosOC-15D | -0.008 | 0.005 | 0.158 | -0.142 | 5.750 | 3.122 | 0.856 | 0.965 |
| RF-SUF+GeomOC-15D | -0.017 | 0.014 | 0.192 | -0.134 | 4.173 | 2.526 | 0.884 | 0.990 |
| RF-SUF+PaperPVOC-15D | -0.016 | -0.019 | 0.252 | -0.118 | 6.129 | 2.514 | 0.839 | 0.979 |
| CKF+PaperPVOC-15D | 0.006 | -0.022 | 0.000 | 0.000 | 3.712 | 2.329 | 0.899 | 0.988 |
| RF-SUF+NonPVOC-15D | -0.014 | 0.020 | 0.153 | -0.151 | 9.366 | 2.968 | 0.794 | 0.961 |
| CKF+NonPVOC-15D | 0.011 | 0.020 | 0.000 | 0.000 | 6.176 | 2.873 | 0.819 | 0.966 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.679e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 5.273e-01 | 2.520e-01 | 1.238e-01 | 4.640e-02 | 1.520e-01 |
| RF-SUF+VelOC-like-15D | 4.784e-01 | 1.628e-01 | 1.125e-01 | 4.952e-02 | 1.450e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.112e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 4.408e-01 | 1.539e-01 | 1.013e-01 | 2.964e-02 | 1.198e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.353e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 4.843e-01 | 2.043e-01 | 1.188e-01 | 4.325e-02 | 1.526e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.306e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 4.948e-01 | 2.119e-01 | 1.301e-01 | 4.137e-02 | 1.561e-01 |
| RF-SUF+GeomOC-15D | 5.432e-01 | 1.709e-01 | 1.227e-01 | 5.962e-02 | 1.447e-01 |
| RF-SUF+PaperPVOC-15D | 4.518e-01 | 1.645e-01 | 1.227e-01 | 4.333e-02 | 1.452e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.130e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 7.515e-01 | 2.394e-01 | 1.286e-01 | 5.929e-02 | 1.545e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.318e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.167`, `K_gain=-0.136`).
- Performance pass: `fail` (stress pos gain=-0.015, stress vel gain=-0.006, consistency gain=-0.005).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.192`, `K_gain=-0.112`).
- Performance pass: `pass` (stress pos gain=-0.025, stress vel gain=0.004, consistency gain=0.162).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.007, stress vel gain=-0.019, consistency gain=2.087).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.197`, `K_gain=-0.108`).
- Performance pass: `pass` (stress pos gain=-0.018, stress vel gain=0.022, consistency gain=0.701).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.002, consistency gain=1.151).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.173`, `K_gain=-0.089`).
- Performance pass: `pass` (stress pos gain=-0.028, stress vel gain=0.012, consistency gain=0.697).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.014, consistency gain=1.386).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.158`, `K_gain=-0.142`).
- Performance pass: `pass` (stress pos gain=-0.008, stress vel gain=0.005, consistency gain=1.693).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.192`, `K_gain=-0.134`).
- Performance pass: `pass` (stress pos gain=-0.017, stress vel gain=0.014, consistency gain=3.269).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.252`, `K_gain=-0.118`).
- Performance pass: `pass` (stress pos gain=-0.016, stress vel gain=-0.019, consistency gain=1.313).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.006, stress vel gain=-0.022, consistency gain=3.730).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.153`, `K_gain=-0.151`).
- Performance pass: `pass` (stress pos gain=-0.014, stress vel gain=0.020, consistency gain=0.743).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.011, stress vel gain=0.020, consistency gain=1.267).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
- RF13-B is a full SAR statistics necessity check: Hz Doppler and landmark-std equivalent R are enabled, but this is still not the complete Beijing INS/SAR pipeline.
