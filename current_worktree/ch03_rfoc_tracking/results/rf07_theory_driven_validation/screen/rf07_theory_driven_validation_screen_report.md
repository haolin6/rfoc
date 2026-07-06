# rf07_theory_driven_validation - screen Report

- Created at: `2026-07-02 03:00:32`
- Scenario title: RF07 theory-driven validation
- MC runs: `10`
- Stress window: `[12.00, 34.00] s`
- Measurement boundary: single radar `rho/theta/phi`; no Doppler or range-rate.

## Design Before Running

- Design: After RF06 principle rethink, force an angle-dominant multi-frame scene across the azimuth branch boundary while keeping rho/theta/phi only.
- Mechanism hypothesis: RF should matter only if the nonlinear angular posterior shape carries information that CKF covariance resampling discards; crossing the atan2 branch with angle-dominant measurements is designed to create that posterior shape.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.490 | 2.569 | 0.992 | 0.983 |
| RF-SUF-only-15D | 0.000 | 0.000 | 0.514 | 0.000 | 2.488 | 2.564 | 0.992 | 0.983 |
| RF-SUF+PosOC-15D | -0.060 | -0.133 | 0.516 | 0.000 | 1.552 | 1.329 | 0.998 | 1.000 |
| RF-SUF+GeomOC-15D | -0.098 | -0.091 | 0.508 | 0.000 | 1.739 | 1.610 | 0.996 | 1.000 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.514`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.508`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.098, stress vel gain=-0.091, consistency gain=-0.004).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
