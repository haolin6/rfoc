# rf00_baseline - paper_nonpv_oc_postcheck Report

- Created at: `2026-07-03 17:06:38`
- Scenario title: RF00 current baseline
- MC runs: `1`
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
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.650 | 1.580 | 0.997 | 1.000 |
| RF-SUF-only-15D | 0.000 | 0.000 | 0.500 | -0.000 | 2.650 | 1.580 | 0.997 | 1.000 |
| RF-SUF+VelOC-like-15D | -0.075 | -0.214 | 0.467 | -0.000 | 2.641 | 1.290 | 0.997 | 1.000 |
| CKF+VelOC-like-15D | -0.075 | -0.214 | 0.000 | 0.000 | 2.641 | 1.290 | 0.997 | 1.000 |
| RF-SUF+WeakVelOC-15D | -0.008 | -0.015 | 0.483 | -0.000 | 2.607 | 1.449 | 0.997 | 1.000 |
| CKF+WeakVelOC-15D | -0.008 | -0.015 | 0.000 | 0.000 | 2.607 | 1.449 | 0.997 | 1.000 |
| RF-SUF+IndirectOC-15D | -0.009 | -0.016 | 0.483 | -0.000 | 2.631 | 1.453 | 0.997 | 1.000 |
| CKF+IndirectOC-15D | -0.009 | -0.016 | 0.000 | 0.000 | 2.631 | 1.453 | 0.997 | 1.000 |
| RF-SUF+PosOC-15D | -0.150 | -0.148 | 0.467 | -0.000 | 1.911 | 1.283 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | -0.040 | -0.075 | 0.483 | -0.000 | 2.429 | 1.409 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | -0.208 | -0.135 | 0.450 | -0.000 | 1.793 | 1.695 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | -0.208 | -0.135 | 0.000 | 0.000 | 1.793 | 1.695 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | -0.002 | -0.006 | 0.483 | -0.000 | 2.670 | 1.573 | 0.997 | 1.000 |
| CKF+NonPVOC-15D | -0.002 | -0.006 | 0.000 | 0.000 | 2.671 | 1.573 | 0.997 | 1.000 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.500`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.467`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.075, stress vel gain=-0.214, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.075, stress vel gain=-0.214, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.483`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.008, stress vel gain=-0.015, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.008, stress vel gain=-0.015, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.483`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.009, stress vel gain=-0.016, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.009, stress vel gain=-0.016, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.467`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.150, stress vel gain=-0.148, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.483`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.040, stress vel gain=-0.075, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.450`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.208, stress vel gain=-0.135, consistency gain=0.116).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.208, stress vel gain=-0.135, consistency gain=0.116).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.483`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.002, stress vel gain=-0.006, consistency gain=0.020).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.002, stress vel gain=-0.006, consistency gain=0.020).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
