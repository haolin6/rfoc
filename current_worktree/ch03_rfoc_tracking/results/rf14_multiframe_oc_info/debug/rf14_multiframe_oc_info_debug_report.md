# rf14_multiframe_oc_info - debug Report

- Created at: `2026-07-06 14:25:10`
- Scenario title: RF14-A multi-frame information OC on RF10
- MC runs: `1`
- Stress window: `[18.00, 52.00] s`
- Measurement boundary: single range+Doppler radar `range+Doppler`.
- Radar outage windows: `[22 29;42 46] s`.

## Design Before Running

- Design: Start from RF10 range+Doppler, but add RF-SUF+MultiFrameOC and CKF+MultiFrameOC-like controls whose OC weights use a sliding memory of Fisher information and update energy instead of a single-update H/R/K snapshot.
- Mechanism hypothesis: If RF10 has a real RF-SUF point-cloud mechanism but the existing OC weights are too local, a conservative multi-frame information OC may turn the RF10 K-statistics clue into a separable RMSE or consistency signal.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 1.189 | 1.513 | 1.000 | 1.000 |
| RF-SUF-only-15D | 0.095 | 0.178 | 0.557 | 0.201 | 1.300 | 1.275 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 0.129 | 0.264 | 0.344 | -0.484 | 1.589 | 1.127 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | -0.106 | 0.117 | 0.000 | 0.000 | 1.101 | 1.143 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 0.142 | 0.275 | 0.361 | -0.451 | 1.555 | 1.227 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | -0.066 | 0.045 | 0.000 | 0.000 | 1.136 | 1.391 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 0.115 | 0.280 | 0.361 | -0.344 | 1.463 | 1.123 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | -0.025 | 0.057 | 0.000 | 0.000 | 1.051 | 1.262 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 0.199 | 0.236 | 0.525 | 0.045 | 1.228 | 1.048 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 0.090 | 0.125 | 0.443 | 0.017 | 1.257 | 1.213 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 0.124 | 0.233 | 0.279 | -0.545 | 1.430 | 1.249 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | -0.114 | 0.059 | 0.000 | 0.000 | 1.188 | 1.355 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 0.034 | 0.239 | 0.393 | -0.777 | 1.487 | 1.266 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | -0.145 | -0.088 | 0.000 | 0.000 | 1.274 | 1.686 | 1.000 | 1.000 |
| RF-SUF+MultiFrameOC-15D | 0.166 | 0.276 | 0.590 | 0.162 | 1.392 | 1.183 | 1.000 | 1.000 |
| CKF+MultiFrameOC-like-15D | -0.012 | 0.097 | 0.000 | 0.000 | 1.058 | 1.220 | 1.000 | 1.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 2.981e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 2.124e-01 | 1.813e-01 | 2.669e-01 | 1.469e-01 | 2.583e-01 |
| RF-SUF+VelOC-like-15D | 9.898e-02 | 9.500e-02 | 2.311e-01 | 2.123e-01 | 3.005e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.187e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.327e-01 | 1.307e-01 | 2.255e-01 | 2.296e-01 | 4.658e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.428e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.353e-01 | 1.272e-01 | 1.920e-01 | 2.006e-01 | 3.573e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.702e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 2.855e-01 | 8.107e-02 | 1.053e-01 | 4.577e-02 | 2.035e-01 |
| RF-SUF+GeomOC-15D | 7.653e-02 | 6.838e-02 | 9.517e-02 | 5.312e-02 | 1.618e-01 |
| RF-SUF+PaperPVOC-15D | 1.904e-01 | 1.841e-01 | 2.150e-01 | 2.049e-01 | 3.276e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 2.155e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.853e-01 | 1.786e-01 | 2.031e-01 | 2.736e-01 | 5.709e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.022e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+MultiFrameOC-15D | 1.074e-01 | 1.030e-01 | 1.421e-01 | 6.273e-02 | 2.133e-01 |
| CKF+MultiFrameOC-like-15D | 0.000e+00 | 1.402e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.557`, `K_gain=0.201`).
- Performance pass: `pass` (stress pos gain=0.095, stress vel gain=0.178, consistency gain=0.112).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.344`, `K_gain=-0.484`).
- Performance pass: `pass` (stress pos gain=0.129, stress vel gain=0.264, consistency gain=0.401).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.106, stress vel gain=0.117, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.361`, `K_gain=-0.451`).
- Performance pass: `pass` (stress pos gain=0.142, stress vel gain=0.275, consistency gain=0.367).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.066, stress vel gain=0.045, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.361`, `K_gain=-0.344`).
- Performance pass: `pass` (stress pos gain=0.115, stress vel gain=0.280, consistency gain=0.274).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.025, stress vel gain=0.057, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.525`, `K_gain=0.045`).
- Performance pass: `pass` (stress pos gain=0.199, stress vel gain=0.236, consistency gain=0.039).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.443`, `K_gain=0.017`).
- Performance pass: `pass` (stress pos gain=0.090, stress vel gain=0.125, consistency gain=0.068).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.279`, `K_gain=-0.545`).
- Performance pass: `pass` (stress pos gain=0.124, stress vel gain=0.233, consistency gain=0.242).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.114, stress vel gain=0.059, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.393`, `K_gain=-0.777`).
- Performance pass: `pass` (stress pos gain=0.034, stress vel gain=0.239, consistency gain=0.298).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.145, stress vel gain=-0.088, consistency gain=0.173).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+MultiFrameOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.590`, `K_gain=0.162`).
- Performance pass: `pass` (stress pos gain=0.166, stress vel gain=0.276, consistency gain=0.203).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+MultiFrameOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.012, stress vel gain=0.097, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
- RF14-A is a new OC-mechanism probe: any improvement must be compared against CKF+MultiFrameOC-like before attributing it to RF-SUF.
