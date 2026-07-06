# rf09_multi_rhodot_projection - t05_postprop_ref_debug Report

- Created at: `2026-07-05 02:41:59`
- Scenario title: RF09 multi-view rhodot projection
- MC runs: `1`
- Stress window: `[18.00, 52.00] s`
- Measurement boundary: primary radar plus multi-view rhodot stations `rho/theta/phi+3rhodot`.
- Radar outage windows: `[22 29;42 46] s`.

## Design Before Running

- Design: Keep the RF08 S-turn and outage pressure, but replace the single radial-velocity channel with three rhodot projections from separated virtual stations while keeping one primary rho/theta/phi radar.
- Mechanism hypothesis: If RF activation requires a stronger velocity measurement subspace, multi-view rhodot should lift the velocity Fisher rank beyond the RF08 single-projection case and may create a measurable RF reference advantage.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 1.841 | 2.492 | 0.950 | 0.955 |
| RF-SUF-only-15D | 0.000 | -0.001 | 0.033 | -0.444 | 1.841 | 2.491 | 0.950 | 0.955 |
| RF-SUF+VelOC-like-15D | -0.212 | -0.147 | 0.033 | -0.244 | 1.743 | 1.137 | 0.963 | 0.987 |
| CKF+VelOC-like-15D | -0.212 | -0.146 | 0.000 | 0.000 | 1.743 | 1.137 | 0.963 | 0.987 |
| RF-SUF+WeakVelOC-15D | 0.102 | 0.197 | 0.033 | -0.358 | 1.689 | 1.662 | 0.953 | 0.960 |
| CKF+WeakVelOC-15D | 0.102 | 0.197 | 0.000 | 0.000 | 1.690 | 1.663 | 0.953 | 0.960 |
| RF-SUF+IndirectOC-15D | 0.046 | 0.034 | 0.033 | -0.431 | 1.747 | 1.936 | 0.953 | 0.960 |
| CKF+IndirectOC-15D | 0.046 | 0.034 | 0.000 | 0.000 | 1.747 | 1.937 | 0.953 | 0.960 |
| RF-SUF+PosOC-15D | -0.403 | 0.036 | 0.033 | -0.605 | 1.172 | 1.925 | 1.000 | 0.955 |
| RF-SUF+GeomOC-15D | -0.475 | 0.316 | 0.033 | -0.403 | 1.532 | 1.355 | 1.000 | 0.964 |
| RF-SUF+PaperPVOC-15D | -0.642 | 0.070 | 0.033 | -0.409 | 1.104 | 1.138 | 1.000 | 0.986 |
| CKF+PaperPVOC-15D | -0.643 | 0.069 | 0.000 | 0.000 | 1.105 | 1.138 | 1.000 | 0.986 |
| RF-SUF+NonPVOC-15D | 0.047 | 0.192 | 0.033 | -0.539 | 1.784 | 1.662 | 0.947 | 0.960 |
| CKF+NonPVOC-15D | 0.046 | 0.192 | 0.000 | 0.000 | 1.785 | 1.664 | 0.947 | 0.960 |

## Postprop Reference Metrics

| Algorithm | postref K better fraction | postref K gain | postref Pzz used/std err | postref Pxz used/std err | postref K used/std err | ESS fraction |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 7.169e-04 / 7.169e-04 | 5.282e-04 / 5.282e-04 | 1.226e-03 / 1.226e-03 | 0.672 |
| RF-SUF-only-15D | 0.295 | -0.085 | 9.229e-04 / 8.090e-04 | 6.830e-04 / 6.175e-04 | 1.287e-03 / 1.186e-03 | 0.669 |
| RF-SUF+VelOC-like-15D | 0.410 | -0.007 | 1.477e-03 / 1.494e-03 | 1.468e-03 / 1.438e-03 | 1.754e-03 / 1.741e-03 | 0.588 |
| CKF+VelOC-like-15D | 0.000 | 0.000 | 1.101e-03 / 1.101e-03 | 1.183e-03 / 1.183e-03 | 1.503e-03 / 1.503e-03 | 0.600 |
| RF-SUF+WeakVelOC-15D | 0.213 | -0.038 | 9.761e-04 / 9.131e-04 | 8.126e-04 / 7.975e-04 | 1.510e-03 / 1.456e-03 | 0.659 |
| CKF+WeakVelOC-15D | 0.000 | 0.000 | 7.954e-04 / 7.954e-04 | 6.447e-04 / 6.447e-04 | 1.320e-03 / 1.320e-03 | 0.654 |
| RF-SUF+IndirectOC-15D | 0.230 | -0.057 | 9.122e-04 / 9.055e-04 | 6.909e-04 / 6.592e-04 | 1.495e-03 / 1.415e-03 | 0.660 |
| CKF+IndirectOC-15D | 0.000 | 0.000 | 8.855e-04 / 8.855e-04 | 6.902e-04 / 6.902e-04 | 1.677e-03 / 1.677e-03 | 0.656 |
| RF-SUF+PosOC-15D | 0.246 | -0.043 | 1.269e-03 / 1.130e-03 | 9.418e-04 / 9.134e-04 | 2.195e-03 / 2.105e-03 | 0.615 |
| RF-SUF+GeomOC-15D | 0.508 | -0.009 | 1.146e-03 / 1.167e-03 | 1.131e-03 / 1.117e-03 | 1.805e-03 / 1.788e-03 | 0.601 |
| RF-SUF+PaperPVOC-15D | 0.459 | 0.003 | 1.634e-03 / 1.629e-03 | 1.553e-03 / 1.534e-03 | 2.716e-03 / 2.726e-03 | 0.554 |
| CKF+PaperPVOC-15D | 0.000 | 0.000 | 1.512e-03 / 1.512e-03 | 1.677e-03 / 1.677e-03 | 2.347e-03 / 2.347e-03 | 0.552 |
| RF-SUF+NonPVOC-15D | 0.377 | -0.026 | 9.756e-04 / 9.592e-04 | 9.550e-04 / 9.533e-04 | 2.163e-03 / 2.108e-03 | 0.629 |
| CKF+NonPVOC-15D | 0.000 | 0.000 | 1.031e-03 / 1.031e-03 | 8.300e-04 / 8.300e-04 | 1.575e-03 / 1.575e-03 | 0.619 |

This diagnostic is not used by the filter update; it checks whether a propagated previous-posterior reference changes the RF mechanism judgement.

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 6.825e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.660e-01 | 1.640e-01 | 1.729e-04 | 1.659e-04 | 2.209e-04 |
| RF-SUF+VelOC-like-15D | 1.077e-01 | 1.056e-01 | 8.352e-05 | 1.236e-04 | 1.329e-04 |
| CKF+VelOC-like-15D | 0.000e+00 | 5.169e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.350e-01 | 1.329e-01 | 1.208e-04 | 1.254e-04 | 1.850e-04 |
| CKF+WeakVelOC-15D | 0.000e+00 | 5.797e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.423e-01 | 1.402e-01 | 1.486e-04 | 1.426e-04 | 2.170e-04 |
| CKF+IndirectOC-15D | 0.000e+00 | 6.620e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.539e-01 | 1.518e-01 | 2.114e-04 | 1.382e-04 | 3.254e-04 |
| RF-SUF+GeomOC-15D | 1.240e-01 | 1.218e-01 | 7.730e-05 | 1.136e-04 | 2.128e-04 |
| RF-SUF+PaperPVOC-15D | 1.153e-01 | 1.116e-01 | 8.207e-05 | 9.247e-05 | 2.453e-04 |
| CKF+PaperPVOC-15D | 0.000e+00 | 5.993e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.944e-01 | 1.924e-01 | 1.801e-04 | 2.045e-04 | 2.714e-04 |
| CKF+NonPVOC-15D | 0.000e+00 | 6.846e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.033`, `K_gain=-0.444`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=-0.001, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.033`, `K_gain=-0.244`).
- Performance pass: `fail` (stress pos gain=-0.212, stress vel gain=-0.147, consistency gain=-0.012).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.212, stress vel gain=-0.146, consistency gain=-0.012).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.033`, `K_gain=-0.358`).
- Performance pass: `pass` (stress pos gain=0.102, stress vel gain=0.197, consistency gain=-0.002).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.102, stress vel gain=0.197, consistency gain=-0.002).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.033`, `K_gain=-0.431`).
- Performance pass: `pass` (stress pos gain=0.046, stress vel gain=0.034, consistency gain=-0.003).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.046, stress vel gain=0.034, consistency gain=-0.002).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.033`, `K_gain=-0.605`).
- Performance pass: `pass` (stress pos gain=-0.403, stress vel gain=0.036, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.033`, `K_gain=-0.403`).
- Performance pass: `pass` (stress pos gain=-0.475, stress vel gain=0.316, consistency gain=-0.009).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.033`, `K_gain=-0.409`).
- Performance pass: `pass` (stress pos gain=-0.642, stress vel gain=0.070, consistency gain=-0.031).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.643, stress vel gain=0.069, consistency gain=-0.031).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.033`, `K_gain=-0.539`).
- Performance pass: `pass` (stress pos gain=0.047, stress vel gain=0.192, consistency gain=-0.003).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.046, stress vel gain=0.192, consistency gain=-0.003).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
