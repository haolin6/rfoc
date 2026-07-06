# rf09_multi_rhodot_projection - t05_postprop_ref_screen Report

- Created at: `2026-07-05 02:58:56`
- Scenario title: RF09 multi-view rhodot projection
- MC runs: `10`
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
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.754 | 2.794 | 0.965 | 0.966 |
| RF-SUF-only-15D | 0.000 | 0.001 | 0.031 | -0.355 | 2.753 | 2.791 | 0.965 | 0.967 |
| RF-SUF+VelOC-like-15D | -0.128 | -0.338 | 0.031 | -0.198 | 2.510 | 1.310 | 0.971 | 0.996 |
| CKF+VelOC-like-15D | -0.128 | -0.338 | 0.000 | 0.000 | 2.509 | 1.310 | 0.971 | 0.996 |
| RF-SUF+WeakVelOC-15D | -0.003 | -0.026 | 0.031 | -0.285 | 2.619 | 2.219 | 0.973 | 0.982 |
| CKF+WeakVelOC-15D | -0.003 | -0.026 | 0.000 | 0.000 | 2.618 | 2.219 | 0.973 | 0.982 |
| RF-SUF+IndirectOC-15D | 0.000 | -0.011 | 0.031 | -0.338 | 2.649 | 2.336 | 0.973 | 0.981 |
| CKF+IndirectOC-15D | 0.000 | -0.012 | 0.000 | 0.000 | 2.649 | 2.338 | 0.973 | 0.980 |
| RF-SUF+PosOC-15D | -0.137 | -0.017 | 0.034 | -0.486 | 1.559 | 2.489 | 0.997 | 0.979 |
| RF-SUF+GeomOC-15D | -0.098 | -0.033 | 0.031 | -0.324 | 1.653 | 2.014 | 0.996 | 0.990 |
| RF-SUF+PaperPVOC-15D | -0.283 | -0.205 | 0.031 | -0.358 | 1.406 | 1.520 | 0.997 | 0.996 |
| CKF+PaperPVOC-15D | -0.284 | -0.206 | 0.000 | 0.000 | 1.406 | 1.520 | 0.997 | 0.996 |
| RF-SUF+NonPVOC-15D | -0.031 | -0.309 | 0.031 | -0.463 | 2.544 | 2.174 | 0.974 | 0.977 |
| CKF+NonPVOC-15D | -0.031 | -0.308 | 0.000 | 0.000 | 2.543 | 2.175 | 0.974 | 0.976 |

## Postprop Reference Metrics

| Algorithm | postref K better fraction | postref K gain | postref Pzz used/std err | postref Pxz used/std err | postref K used/std err | ESS fraction |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 7.655e-04 / 7.655e-04 | 7.182e-04 / 7.182e-04 | 1.492e-03 / 1.492e-03 | 0.652 |
| RF-SUF-only-15D | 0.318 | -0.030 | 8.565e-04 / 7.991e-04 | 7.783e-04 / 7.321e-04 | 1.598e-03 / 1.551e-03 | 0.651 |
| RF-SUF+VelOC-like-15D | 0.451 | -0.007 | 1.206e-03 / 1.207e-03 | 1.360e-03 / 1.344e-03 | 1.714e-03 / 1.702e-03 | 0.567 |
| CKF+VelOC-like-15D | 0.000 | 0.000 | 1.081e-03 / 1.081e-03 | 1.192e-03 / 1.192e-03 | 1.623e-03 / 1.623e-03 | 0.566 |
| RF-SUF+WeakVelOC-15D | 0.423 | -0.009 | 7.932e-04 / 7.821e-04 | 7.710e-04 / 7.527e-04 | 1.518e-03 / 1.504e-03 | 0.633 |
| CKF+WeakVelOC-15D | 0.000 | 0.000 | 8.051e-04 / 8.051e-04 | 7.562e-04 / 7.562e-04 | 1.549e-03 / 1.549e-03 | 0.634 |
| RF-SUF+IndirectOC-15D | 0.328 | -0.021 | 8.379e-04 / 7.936e-04 | 7.903e-04 / 7.625e-04 | 1.581e-03 / 1.548e-03 | 0.637 |
| CKF+IndirectOC-15D | 0.000 | 0.000 | 8.198e-04 / 8.198e-04 | 7.569e-04 / 7.569e-04 | 1.564e-03 / 1.564e-03 | 0.636 |
| RF-SUF+PosOC-15D | 0.320 | -0.029 | 1.076e-03 / 1.004e-03 | 9.466e-04 / 9.258e-04 | 2.173e-03 / 2.111e-03 | 0.583 |
| RF-SUF+GeomOC-15D | 0.493 | -0.010 | 1.116e-03 / 1.114e-03 | 1.177e-03 / 1.166e-03 | 1.835e-03 / 1.817e-03 | 0.578 |
| RF-SUF+PaperPVOC-15D | 0.485 | -0.005 | 1.578e-03 / 1.577e-03 | 1.655e-03 / 1.651e-03 | 2.657e-03 / 2.643e-03 | 0.533 |
| CKF+PaperPVOC-15D | 0.000 | 0.000 | 1.577e-03 / 1.577e-03 | 1.604e-03 / 1.604e-03 | 2.585e-03 / 2.585e-03 | 0.531 |
| RF-SUF+NonPVOC-15D | 0.392 | -0.015 | 1.066e-03 / 1.029e-03 | 9.925e-04 / 9.722e-04 | 1.908e-03 / 1.879e-03 | 0.604 |
| CKF+NonPVOC-15D | 0.000 | 0.000 | 9.936e-04 / 9.936e-04 | 9.753e-04 / 9.753e-04 | 1.791e-03 / 1.791e-03 | 0.602 |

This diagnostic is not used by the filter update; it checks whether a propagated previous-posterior reference changes the RF mechanism judgement.

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 6.760e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.644e-01 | 1.573e-01 | 1.549e-04 | 1.486e-04 | 1.985e-04 |
| RF-SUF+VelOC-like-15D | 1.084e-01 | 1.013e-01 | 7.529e-05 | 1.047e-04 | 1.221e-04 |
| CKF+VelOC-like-15D | 0.000e+00 | 5.011e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.345e-01 | 1.274e-01 | 1.046e-04 | 1.162e-04 | 1.657e-04 |
| CKF+WeakVelOC-15D | 0.000e+00 | 5.880e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.419e-01 | 1.348e-01 | 1.365e-04 | 1.335e-04 | 1.916e-04 |
| CKF+IndirectOC-15D | 0.000e+00 | 6.347e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.542e-01 | 1.470e-01 | 2.113e-04 | 1.349e-04 | 2.932e-04 |
| RF-SUF+GeomOC-15D | 1.220e-01 | 1.148e-01 | 7.860e-05 | 1.087e-04 | 1.927e-04 |
| RF-SUF+PaperPVOC-15D | 1.122e-01 | 1.049e-01 | 8.392e-05 | 8.073e-05 | 2.398e-04 |
| CKF+PaperPVOC-15D | 0.000e+00 | 5.716e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.918e-01 | 1.847e-01 | 1.687e-04 | 1.800e-04 | 2.566e-04 |
| CKF+NonPVOC-15D | 0.000e+00 | 6.578e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.031`, `K_gain=-0.355`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.001, consistency gain=-0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.031`, `K_gain=-0.198`).
- Performance pass: `fail` (stress pos gain=-0.128, stress vel gain=-0.338, consistency gain=-0.007).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.128, stress vel gain=-0.338, consistency gain=-0.006).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.031`, `K_gain=-0.285`).
- Performance pass: `fail` (stress pos gain=-0.003, stress vel gain=-0.026, consistency gain=-0.008).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.003, stress vel gain=-0.026, consistency gain=-0.008).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.031`, `K_gain=-0.338`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=-0.011, consistency gain=-0.008).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=-0.012, consistency gain=-0.008).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.034`, `K_gain=-0.486`).
- Performance pass: `fail` (stress pos gain=-0.137, stress vel gain=-0.017, consistency gain=-0.013).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.031`, `K_gain=-0.324`).
- Performance pass: `fail` (stress pos gain=-0.098, stress vel gain=-0.033, consistency gain=-0.023).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.031`, `K_gain=-0.358`).
- Performance pass: `fail` (stress pos gain=-0.283, stress vel gain=-0.205, consistency gain=-0.029).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.284, stress vel gain=-0.206, consistency gain=-0.029).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.031`, `K_gain=-0.463`).
- Performance pass: `fail` (stress pos gain=-0.031, stress vel gain=-0.309, consistency gain=-0.009).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.031, stress vel gain=-0.308, consistency gain=-0.009).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
