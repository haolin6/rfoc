# rf00_baseline - paper_nonpv_oc_screen Report

- Created at: `2026-07-03 17:07:37`
- Scenario title: RF00 current baseline
- MC runs: `10`
- Stress window: `[0.00, 36.00] s`
- Measurement boundary: single radar `rho/theta/phi`.

## Design Before Running

- Design: Current CV truth, nominal INS mechanization, and one fixed radar at the origin.
- Mechanism hypothesis: Formalize the current negative result: RF-SUF should remain close to CKF and K gain should remain near zero if the clean scene is not activating RF.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.793 | 4.161 | 0.876 | 0.863 |
| RF-SUF-only-15D | 0.000 | 0.000 | 0.478 | -0.000 | 3.793 | 4.161 | 0.876 | 0.863 |
| RF-SUF+VelOC-like-15D | -0.011 | -0.107 | 0.453 | -0.000 | 2.863 | 1.379 | 0.955 | 1.000 |
| CKF+VelOC-like-15D | -0.011 | -0.107 | 0.000 | 0.000 | 2.863 | 1.379 | 0.955 | 1.000 |
| RF-SUF+WeakVelOC-15D | 0.001 | -0.001 | 0.482 | -0.000 | 3.515 | 2.937 | 0.897 | 0.942 |
| CKF+WeakVelOC-15D | 0.001 | -0.001 | 0.000 | 0.000 | 3.515 | 2.937 | 0.897 | 0.942 |
| RF-SUF+IndirectOC-15D | 0.001 | -0.001 | 0.480 | -0.000 | 3.495 | 2.901 | 0.899 | 0.945 |
| CKF+IndirectOC-15D | 0.001 | -0.001 | 0.000 | 0.000 | 3.495 | 2.901 | 0.899 | 0.945 |
| RF-SUF+PosOC-15D | -0.022 | -0.044 | 0.475 | -0.000 | 1.862 | 1.518 | 0.991 | 1.000 |
| RF-SUF+GeomOC-15D | -0.002 | -0.012 | 0.493 | -0.000 | 2.744 | 2.401 | 0.938 | 0.977 |
| RF-SUF+PaperPVOC-15D | -0.045 | -0.038 | 0.462 | -0.000 | 1.712 | 2.176 | 0.997 | 0.991 |
| CKF+PaperPVOC-15D | -0.045 | -0.038 | 0.000 | 0.000 | 1.712 | 2.176 | 0.997 | 0.991 |
| RF-SUF+NonPVOC-15D | 0.000 | -0.000 | 0.467 | -0.000 | 3.729 | 3.942 | 0.888 | 0.880 |
| CKF+NonPVOC-15D | 0.000 | -0.000 | 0.000 | 0.000 | 3.729 | 3.942 | 0.888 | 0.880 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.478`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.453`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.011, stress vel gain=-0.107, consistency gain=0.656).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.011, stress vel gain=-0.107, consistency gain=0.656).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.482`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=-0.001, consistency gain=1.099).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=-0.001, consistency gain=1.099).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.480`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=-0.001, consistency gain=1.062).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=-0.001, consistency gain=1.062).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.475`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.022, stress vel gain=-0.044, consistency gain=0.037).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.493`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.002, stress vel gain=-0.012, consistency gain=0.563).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.462`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.045, stress vel gain=-0.038, consistency gain=0.338).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.045, stress vel gain=-0.038, consistency gain=0.338).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.467`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=-0.000, consistency gain=0.219).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=-0.000, consistency gain=0.219).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
