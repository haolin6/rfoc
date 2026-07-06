# rf13_sar_matching_proxy - debug Report

- Created at: `2026-07-06 13:51:01`
- Scenario title: RF13 SAR matching-area landmark schedule proxy
- MC runs: `1`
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
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 1.724 | 2.954 | 1.000 | 1.000 |
| RF-SUF-only-15D | 0.002 | 0.027 | 0.267 | -0.116 | 1.677 | 2.742 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 0.009 | 0.104 | 0.167 | -0.130 | 1.666 | 1.254 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 0.006 | 0.107 | 0.000 | 0.000 | 1.542 | 1.263 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 0.007 | 0.059 | 0.200 | -0.104 | 1.575 | 1.887 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | 0.003 | 0.042 | 0.000 | 0.000 | 1.508 | 2.003 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 0.009 | 0.060 | 0.200 | -0.133 | 1.590 | 1.901 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | 0.003 | 0.034 | 0.000 | 0.000 | 1.516 | 2.094 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 0.015 | 0.085 | 0.233 | -0.059 | 1.417 | 1.608 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 0.008 | 0.055 | 0.200 | -0.111 | 1.658 | 1.974 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 0.012 | 0.064 | 0.300 | -0.146 | 1.322 | 1.549 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 0.007 | 0.048 | 0.000 | 0.000 | 1.325 | 1.602 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 0.006 | 0.041 | 0.233 | -0.279 | 1.239 | 1.606 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 0.001 | 0.011 | 0.000 | 0.000 | 1.200 | 1.688 | 1.000 | 1.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.228e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 2.411e-01 | 2.239e-01 | 2.998e-03 | 2.725e-03 | 1.058e-02 |
| RF-SUF+VelOC-like-15D | 1.175e-01 | 1.127e-01 | 4.978e-03 | 3.063e-03 | 1.396e-02 |
| CKF+VelOC-like-15D | 0.000e+00 | 5.868e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.490e-01 | 1.402e-01 | 3.533e-03 | 2.684e-03 | 1.175e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 7.447e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.599e-01 | 1.551e-01 | 4.188e-03 | 3.103e-03 | 1.439e-02 |
| CKF+IndirectOC-15D | 0.000e+00 | 7.810e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.333e-01 | 1.206e-01 | 5.098e-03 | 3.081e-03 | 1.273e-02 |
| RF-SUF+GeomOC-15D | 1.246e-01 | 1.170e-01 | 5.607e-03 | 4.404e-03 | 1.240e-02 |
| RF-SUF+PaperPVOC-15D | 2.238e-01 | 2.090e-01 | 4.671e-03 | 3.233e-03 | 1.816e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 9.641e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 3.523e-01 | 2.436e-01 | 4.094e-03 | 3.989e-03 | 1.787e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.030e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.267`, `K_gain=-0.116`).
- Performance pass: `pass` (stress pos gain=0.002, stress vel gain=0.027, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.167`, `K_gain=-0.130`).
- Performance pass: `pass` (stress pos gain=0.009, stress vel gain=0.104, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.006, stress vel gain=0.107, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.200`, `K_gain=-0.104`).
- Performance pass: `pass` (stress pos gain=0.007, stress vel gain=0.059, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.003, stress vel gain=0.042, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.200`, `K_gain=-0.133`).
- Performance pass: `pass` (stress pos gain=0.009, stress vel gain=0.060, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.003, stress vel gain=0.034, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.233`, `K_gain=-0.059`).
- Performance pass: `pass` (stress pos gain=0.015, stress vel gain=0.085, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.200`, `K_gain=-0.111`).
- Performance pass: `pass` (stress pos gain=0.008, stress vel gain=0.055, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.300`, `K_gain=-0.146`).
- Performance pass: `pass` (stress pos gain=0.012, stress vel gain=0.064, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.007, stress vel gain=0.048, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.233`, `K_gain=-0.279`).
- Performance pass: `pass` (stress pos gain=0.006, stress vel gain=0.041, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.011, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
- RF13-A is only a matching-area schedule proxy: it still uses m/s range-rate and fixed R, not full SAR Hz Doppler or landmark-std equivalent R.
