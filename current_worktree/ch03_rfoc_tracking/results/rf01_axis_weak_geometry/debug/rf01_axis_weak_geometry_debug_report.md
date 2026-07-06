# rf01_axis_weak_geometry - debug Report

- Created at: `2026-07-02 02:55:32`
- Scenario title: RF01 axis weak geometry
- MC runs: `1`
- Stress window: `[0.00, 38.00] s`
- Measurement boundary: single radar `rho/theta/phi`; no Doppler or range-rate.

## Design Before Running

- Design: Move the trajectory close to the radar vertical axis so the horizontal range is small while avoiding numerical singularity.
- Mechanism hypothesis: Weak angular geometry and stronger angle nonlinearity may make inherited RF points produce different Pzz/Pxz/K than standard CKF resampling.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.547 | 4.142 | 0.911 | 0.869 |
| RF-SUF-only-15D | 0.000 | -0.001 | 0.429 | -0.001 | 3.538 | 4.128 | 0.909 | 0.874 |
| RF-SUF+PosOC-15D | -0.037 | 0.045 | 0.492 | -0.001 | 1.911 | 1.019 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | -0.002 | -0.032 | 0.492 | -0.001 | 2.533 | 2.600 | 0.984 | 1.000 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.429`, `K_gain=-0.001`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=-0.001, consistency gain=0.015).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.492`, `K_gain=-0.001`).
- Performance pass: `pass` (stress pos gain=-0.002, stress vel gain=-0.032, consistency gain=0.743).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
