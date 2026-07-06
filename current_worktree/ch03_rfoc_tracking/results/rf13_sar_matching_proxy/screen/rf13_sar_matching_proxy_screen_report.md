# rf13_sar_matching_proxy - screen Report

- Created at: `2026-07-06 13:53:18`
- Scenario title: RF13 SAR matching-area landmark schedule proxy
- MC runs: `10`
- Stress window: `[0.00, 36.00] s`
- Measurement boundary: SAR matching-area landmark schedule proxy `range+Doppler`.
- Landmark schedule proxy: `252` candidates, `50` preloaded, `14` active unique landmarks.
- Landmark switch fraction: `0.627`; visible preloaded count mean/min/max: `50.0 / 50 / 50`.


## Design Before Running

- Design: Replace RF10 fixed range+Doppler with a ground landmark schedule: generate trajectory-near candidate matching areas, preload the most informative subset, and select one active landmark per radar update by range+Doppler information gain.
- Mechanism hypothesis: If Beijing SAR/INS gains depend on matching-area schedule semantics rather than arbitrary switching, this landmark-driven range+Doppler proxy should produce stronger and more stable RF Pzz/Pxz/K response than RF11.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.844 | 3.133 | 0.937 | 0.950 |
| RF-SUF-only-15D | -0.000 | 0.006 | 0.225 | -0.062 | 2.835 | 3.049 | 0.943 | 0.958 |
| RF-SUF+VelOC-like-15D | 0.002 | 0.002 | 0.170 | -0.110 | 2.374 | 1.690 | 0.970 | 0.987 |
| CKF+VelOC-like-15D | 0.002 | 0.002 | 0.000 | 0.000 | 2.350 | 1.700 | 0.970 | 0.988 |
| RF-SUF+WeakVelOC-15D | 0.001 | 0.005 | 0.185 | -0.115 | 2.578 | 2.169 | 0.955 | 0.977 |
| CKF+WeakVelOC-15D | 0.001 | 0.002 | 0.000 | 0.000 | 2.558 | 2.219 | 0.955 | 0.978 |
| RF-SUF+IndirectOC-15D | 0.001 | 0.002 | 0.173 | -0.138 | 2.587 | 2.214 | 0.954 | 0.977 |
| CKF+IndirectOC-15D | 0.000 | -0.002 | 0.000 | 0.000 | 2.565 | 2.282 | 0.954 | 0.977 |
| RF-SUF+PosOC-15D | -0.001 | -0.019 | 0.198 | -0.073 | 1.928 | 2.087 | 0.990 | 0.975 |
| RF-SUF+GeomOC-15D | 0.003 | -0.002 | 0.185 | -0.090 | 2.167 | 2.193 | 0.985 | 0.980 |
| RF-SUF+PaperPVOC-15D | 0.000 | 0.007 | 0.258 | -0.128 | 1.685 | 1.885 | 0.993 | 0.991 |
| CKF+PaperPVOC-15D | -0.001 | 0.003 | 0.000 | 0.000 | 1.674 | 1.896 | 0.993 | 0.991 |
| RF-SUF+NonPVOC-15D | 0.001 | 0.003 | 0.187 | -0.222 | 2.658 | 2.324 | 0.955 | 0.979 |
| CKF+NonPVOC-15D | -0.000 | -0.002 | 0.000 | 0.000 | 2.642 | 2.370 | 0.954 | 0.979 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.187e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 5.502e-01 | 2.192e-01 | 3.098e-03 | 2.434e-03 | 1.173e-02 |
| RF-SUF+VelOC-like-15D | 3.931e-01 | 1.188e-01 | 5.011e-03 | 3.203e-03 | 1.530e-02 |
| CKF+VelOC-like-15D | 0.000e+00 | 6.261e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 4.312e-01 | 1.486e-01 | 4.017e-03 | 2.774e-03 | 1.459e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 7.716e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 4.325e-01 | 1.554e-01 | 4.214e-03 | 3.335e-03 | 1.569e-02 |
| CKF+IndirectOC-15D | 0.000e+00 | 8.118e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 5.523e-01 | 1.176e-01 | 5.052e-03 | 3.511e-03 | 1.370e-02 |
| RF-SUF+GeomOC-15D | 3.956e-01 | 1.222e-01 | 5.411e-03 | 3.873e-03 | 1.402e-02 |
| RF-SUF+PaperPVOC-15D | 4.779e-01 | 2.018e-01 | 4.396e-03 | 3.206e-03 | 1.729e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.042e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 5.279e-01 | 2.424e-01 | 4.426e-03 | 3.920e-03 | 1.967e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 9.717e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.225`, `K_gain=-0.062`).
- Performance pass: `pass` (stress pos gain=-0.000, stress vel gain=0.006, consistency gain=0.084).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.170`, `K_gain=-0.110`).
- Performance pass: `pass` (stress pos gain=0.002, stress vel gain=0.002, consistency gain=-0.007).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.002, stress vel gain=0.002, consistency gain=-0.007).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.185`, `K_gain=-0.115`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.005, consistency gain=0.007).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.002, consistency gain=0.007).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.173`, `K_gain=-0.138`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.002, consistency gain=0.009).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=-0.002, consistency gain=0.009).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.198`, `K_gain=-0.073`).
- Performance pass: `fail` (stress pos gain=-0.001, stress vel gain=-0.019, consistency gain=-0.025).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.185`, `K_gain=-0.090`).
- Performance pass: `pass` (stress pos gain=0.003, stress vel gain=-0.002, consistency gain=-0.022).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.258`, `K_gain=-0.128`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.007, consistency gain=-0.031).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.001, stress vel gain=0.003, consistency gain=-0.031).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.187`, `K_gain=-0.222`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.003, consistency gain=0.008).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.000, stress vel gain=-0.002, consistency gain=0.009).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
- RF13-A is only a matching-area schedule proxy: it still uses m/s range-rate and fixed R, not full SAR Hz Doppler or landmark-std equivalent R.
