# rf01_axis_weak_geometry - screen Report

- Created at: `2026-07-02 02:57:27`
- Scenario title: RF01 axis weak geometry
- MC runs: `10`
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
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.506 | 3.098 | 0.971 | 0.948 |
| RF-SUF-only-15D | 0.000 | 0.001 | 0.494 | -0.000 | 2.504 | 3.096 | 0.971 | 0.950 |
| RF-SUF+PosOC-15D | -0.011 | -0.085 | 0.517 | -0.000 | 1.553 | 1.306 | 0.997 | 1.000 |
| RF-SUF+GeomOC-15D | -0.000 | -0.019 | 0.508 | 0.000 | 1.940 | 2.255 | 0.994 | 0.990 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.494`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.001, consistency gain=0.002).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.508`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.000, stress vel gain=-0.019, consistency gain=-0.023).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
