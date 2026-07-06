# rf12_local_positive_window - debug Report

- Created at: `2026-07-05 11:52:35`
- Scenario title: RF12 local positive range+Doppler window
- MC runs: `1`
- Stress window: `[0.00, 13.00] s`
- Measurement boundary: single range+Doppler radar `range+Doppler`.

## Design Before Running

- Design: Start from the RF10 trajectory state at t=4.8 s and keep the same S-turn acceleration phase, so the shortened run emphasizes the RF10 9.6-14.4 s positive K-gain approach geometry while avoiding the later 20.8-30.4 s negative-response segment.
- Mechanism hypothesis: If RF10 is limited by a mixture of positive and negative update geometries, isolating the positive approach window should push RF-SUF-only K_better_fraction beyond the 0.60 screen line.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.002 | 3.209 | 1.000 | 1.000 |
| RF-SUF-only-15D | -0.005 | 0.002 | 0.438 | 0.416 | 3.106 | 3.234 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | -0.025 | -0.025 | 0.375 | 0.242 | 2.925 | 3.001 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | -0.024 | -0.034 | 0.000 | 0.000 | 2.889 | 3.018 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | -0.016 | -0.009 | 0.250 | -0.020 | 3.081 | 3.137 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | -0.006 | -0.008 | 0.000 | 0.000 | 2.953 | 3.111 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | -0.010 | -0.006 | 0.562 | 0.443 | 3.111 | 3.168 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | -0.007 | -0.009 | 0.000 | 0.000 | 2.972 | 3.124 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | -0.016 | -0.029 | 0.500 | 0.187 | 2.865 | 3.102 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | -0.007 | -0.014 | 0.562 | 0.221 | 2.790 | 3.036 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | -0.035 | -0.054 | 0.375 | -0.051 | 3.148 | 3.389 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | -0.039 | -0.057 | 0.000 | 0.000 | 3.064 | 3.364 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 0.004 | 0.014 | 0.188 | 0.106 | 3.053 | 3.103 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 0.007 | 0.006 | 0.000 | 0.000 | 2.969 | 3.132 | 1.000 | 1.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 3.570e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 9.754e-02 | 7.406e-02 | 5.476e-02 | 1.634e-02 | 2.534e-01 |
| RF-SUF+VelOC-like-15D | 7.272e-02 | 3.301e-02 | 2.645e-02 | 1.070e-02 | 1.824e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.478e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 6.430e-02 | 1.385e-02 | 9.004e-03 | 3.820e-03 | 9.476e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.591e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 7.883e-02 | 6.445e-02 | 8.507e-02 | 2.380e-02 | 2.525e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 2.011e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 5.700e-02 | 2.187e-02 | 1.816e-02 | 8.540e-03 | 1.036e-01 |
| RF-SUF+GeomOC-15D | 1.671e+01 | 2.559e-02 | 1.836e-02 | 9.336e-03 | 1.266e-01 |
| RF-SUF+PaperPVOC-15D | 8.618e-02 | 1.884e-02 | 1.520e-02 | 8.835e-03 | 5.548e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.945e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 4.805e-02 | 1.986e-02 | 8.921e-03 | 3.086e-03 | 8.526e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.388e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.438`, `K_gain=0.416`).
- Performance pass: `pass` (stress pos gain=-0.005, stress vel gain=0.002, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.375`, `K_gain=0.242`).
- Performance pass: `pass` (stress pos gain=-0.025, stress vel gain=-0.025, consistency gain=0.208).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.024, stress vel gain=-0.034, consistency gain=0.191).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.250`, `K_gain=-0.020`).
- Performance pass: `pass` (stress pos gain=-0.016, stress vel gain=-0.009, consistency gain=0.072).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.006, stress vel gain=-0.008, consistency gain=0.099).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.562`, `K_gain=0.443`).
- Performance pass: `pass` (stress pos gain=-0.010, stress vel gain=-0.006, consistency gain=0.041).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.007, stress vel gain=-0.009, consistency gain=0.085).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.500`, `K_gain=0.187`).
- Performance pass: `pass` (stress pos gain=-0.016, stress vel gain=-0.029, consistency gain=0.107).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.562`, `K_gain=0.221`).
- Performance pass: `pass` (stress pos gain=-0.007, stress vel gain=-0.014, consistency gain=0.174).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.375`, `K_gain=-0.051`).
- Performance pass: `fail` (stress pos gain=-0.035, stress vel gain=-0.054, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.039, stress vel gain=-0.057, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.188`, `K_gain=0.106`).
- Performance pass: `pass` (stress pos gain=0.004, stress vel gain=0.014, consistency gain=0.106).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.007, stress vel gain=0.006, consistency gain=0.077).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
