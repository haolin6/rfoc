# rf14_multiframe_oc_info - screen Report

- Created at: `2026-07-06 14:27:04`
- Scenario title: RF14-A multi-frame information OC on RF10
- MC runs: `10`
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
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 14.847 | 7.343 | 0.645 | 0.745 |
| RF-SUF-only-15D | 0.004 | 0.028 | 0.566 | 0.116 | 13.003 | 6.285 | 0.698 | 0.765 |
| RF-SUF+VelOC-like-15D | -0.042 | 0.004 | 0.426 | -0.088 | 11.036 | 4.434 | 0.780 | 0.866 |
| CKF+VelOC-like-15D | 0.020 | 0.023 | 0.000 | 0.000 | 6.549 | 3.839 | 0.860 | 0.885 |
| RF-SUF+WeakVelOC-15D | -0.049 | -0.013 | 0.454 | -0.042 | 13.693 | 5.758 | 0.713 | 0.772 |
| CKF+WeakVelOC-15D | -0.002 | 0.005 | 0.000 | 0.000 | 11.426 | 5.460 | 0.762 | 0.838 |
| RF-SUF+IndirectOC-15D | -0.054 | -0.004 | 0.454 | -0.041 | 14.294 | 5.481 | 0.717 | 0.814 |
| CKF+IndirectOC-15D | -0.015 | 0.007 | 0.000 | 0.000 | 12.514 | 5.437 | 0.769 | 0.839 |
| RF-SUF+PosOC-15D | 0.038 | 0.044 | 0.467 | -0.063 | 6.225 | 4.338 | 0.831 | 0.857 |
| RF-SUF+GeomOC-15D | 0.066 | 0.046 | 0.531 | 0.042 | 4.776 | 4.177 | 0.862 | 0.858 |
| RF-SUF+PaperPVOC-15D | -0.011 | 0.030 | 0.490 | -0.128 | 7.912 | 4.907 | 0.778 | 0.840 |
| CKF+PaperPVOC-15D | 0.023 | 0.047 | 0.000 | 0.000 | 6.265 | 4.375 | 0.863 | 0.867 |
| RF-SUF+NonPVOC-15D | -0.097 | -0.055 | 0.434 | -0.261 | 14.729 | 6.557 | 0.656 | 0.782 |
| CKF+NonPVOC-15D | -0.090 | -0.085 | 0.000 | 0.000 | 16.110 | 6.500 | 0.725 | 0.797 |
| RF-SUF+MultiFrameOC-15D | -0.042 | 0.001 | 0.487 | 0.020 | 13.454 | 5.084 | 0.757 | 0.825 |
| CKF+MultiFrameOC-like-15D | -0.020 | 0.003 | 0.000 | 0.000 | 10.410 | 4.690 | 0.804 | 0.858 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 3.261e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 4.011e-01 | 1.900e-01 | 2.231e-01 | 1.269e-01 | 2.819e-01 |
| RF-SUF+VelOC-like-15D | 1.426e-01 | 9.241e-02 | 2.249e-01 | 1.592e-01 | 3.130e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.363e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.313e+00 | 1.153e-01 | 2.027e-01 | 1.376e-01 | 3.216e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.743e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.623e-01 | 1.406e-01 | 2.137e-01 | 1.499e-01 | 2.957e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.931e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 8.234e-01 | 9.025e-02 | 1.786e-01 | 1.307e-01 | 2.491e-01 |
| RF-SUF+GeomOC-15D | 9.901e-02 | 8.701e-02 | 1.550e-01 | 9.887e-02 | 2.397e-01 |
| RF-SUF+PaperPVOC-15D | 1.453e+00 | 1.492e-01 | 2.114e-01 | 1.562e-01 | 3.115e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 2.271e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 2.752e-01 | 1.652e-01 | 2.385e-01 | 1.860e-01 | 4.223e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.257e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+MultiFrameOC-15D | 1.828e-01 | 1.002e-01 | 2.028e-01 | 1.393e-01 | 2.759e-01 |
| CKF+MultiFrameOC-like-15D | 0.000e+00 | 1.679e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.566`, `K_gain=0.116`).
- Performance pass: `pass` (stress pos gain=0.004, stress vel gain=0.028, consistency gain=1.844).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.426`, `K_gain=-0.088`).
- Performance pass: `pass` (stress pos gain=-0.042, stress vel gain=0.004, consistency gain=3.811).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.020, stress vel gain=0.023, consistency gain=8.298).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.454`, `K_gain=-0.042`).
- Performance pass: `pass` (stress pos gain=-0.049, stress vel gain=-0.013, consistency gain=1.585).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.002, stress vel gain=0.005, consistency gain=3.421).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.454`, `K_gain=-0.041`).
- Performance pass: `pass` (stress pos gain=-0.054, stress vel gain=-0.004, consistency gain=1.863).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.015, stress vel gain=0.007, consistency gain=2.333).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.467`, `K_gain=-0.063`).
- Performance pass: `pass` (stress pos gain=0.038, stress vel gain=0.044, consistency gain=8.622).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.531`, `K_gain=0.042`).
- Performance pass: `pass` (stress pos gain=0.066, stress vel gain=0.046, consistency gain=10.071).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.490`, `K_gain=-0.128`).
- Performance pass: `pass` (stress pos gain=-0.011, stress vel gain=0.030, consistency gain=6.936).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.023, stress vel gain=0.047, consistency gain=8.582).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.434`, `K_gain=-0.261`).
- Performance pass: `pass` (stress pos gain=-0.097, stress vel gain=-0.055, consistency gain=0.786).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.090, stress vel gain=-0.085, consistency gain=0.843).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+MultiFrameOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.487`, `K_gain=0.020`).
- Performance pass: `pass` (stress pos gain=-0.042, stress vel gain=0.001, consistency gain=2.259).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+MultiFrameOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.020, stress vel gain=0.003, consistency gain=4.437).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
- RF14-A is a new OC-mechanism probe: any improvement must be compared against CKF+MultiFrameOC-like before attributing it to RF-SUF.
