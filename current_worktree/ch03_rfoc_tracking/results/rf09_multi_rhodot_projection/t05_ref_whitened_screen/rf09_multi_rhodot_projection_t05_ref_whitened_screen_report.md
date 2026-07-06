# rf09_multi_rhodot_projection - t05_ref_whitened_screen Report

- Created at: `2026-07-05 02:03:36`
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
