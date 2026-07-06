# rf07b_nonlinear_rf_validation - debug Report

- Created at: `2026-07-02 03:02:29`
- Scenario title: RF07-b nonlinear RF propagation validation
- MC runs: `1`
- Stress window: `[12.00, 34.00] s`
- Measurement boundary: single radar `rho/theta/phi`; no Doppler or range-rate.

## Design Before Running

- Design: After RF07 failed, keep the angle-dominant branch-boundary scene but let the RF branch propagate posterior error sigma points through a nonlinear INS-error mapping instead of only Phi.
- Mechanism hypothesis: If the previous failures came from linear Phi suppressing RF point inheritance, nonlinear error-sigma propagation should create a measurable K diagnostic difference under maneuver and angle-dominant rho/theta/phi updates.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.240 | 1.532 | 0.993 | 1.000 |
| RF-SUF-only-15D | -0.000 | -0.001 | 0.440 | -0.015 | 2.237 | 1.525 | 0.993 | 1.000 |
| RF-SUF+PosOC-15D | -0.076 | -0.506 | 0.480 | -0.006 | 1.276 | 0.638 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | -0.244 | 0.226 | 0.560 | -0.001 | 1.395 | 0.773 | 1.000 | 1.000 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.440`, `K_gain=-0.015`).
- Performance pass: `fail` (stress pos gain=-0.000, stress vel gain=-0.001, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.560`, `K_gain=-0.001`).
- Performance pass: `pass` (stress pos gain=-0.244, stress vel gain=0.226, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
