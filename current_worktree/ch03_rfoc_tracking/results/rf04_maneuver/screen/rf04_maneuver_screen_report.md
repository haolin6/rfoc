# rf04_maneuver - screen Report

- Created at: `2026-07-02 02:58:07`
- Scenario title: RF04 maneuver trajectory
- MC runs: `10`
- Stress window: `[8.00, 42.00] s`
- Measurement boundary: single radar `rho/theta/phi`; no Doppler or range-rate.

## Design Before Running

- Design: Replace CV truth with a smooth S-turn acceleration profile while keeping radar rho/theta/phi.
- Mechanism hypothesis: Maneuver-induced position, velocity, attitude-error, and bias coupling may give RF point inheritance a real outlet.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.841 | 2.826 | 0.970 | 0.977 |
| RF-SUF-only-15D | -0.000 | -0.000 | 0.506 | -0.000 | 2.841 | 2.826 | 0.970 | 0.977 |
| RF-SUF+PosOC-15D | -0.218 | -0.220 | 0.498 | -0.000 | 1.716 | 1.277 | 0.998 | 0.989 |
| RF-SUF+GeomOC-15D | -0.096 | -0.128 | 0.506 | -0.000 | 2.031 | 1.557 | 0.993 | 0.989 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.506`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.000, stress vel gain=-0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.506`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.096, stress vel gain=-0.128, consistency gain=-0.012).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
