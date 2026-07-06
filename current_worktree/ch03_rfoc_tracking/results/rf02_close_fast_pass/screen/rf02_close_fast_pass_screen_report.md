# rf02_close_fast_pass - screen Report

- Created at: `2026-07-02 02:57:39`
- Scenario title: RF02 close fast pass
- MC runs: `10`
- Stress window: `[14.00, 24.00] s`
- Measurement boundary: single radar `rho/theta/phi`; no Doppler or range-rate.

## Design Before Running

- Design: Let the target pass close to the radar with fast angular motion, without crossing the radar origin.
- Mechanism hypothesis: Large atan2 curvature and fast angle change may expose a difference between propagated posterior point clouds and freshly sampled CKF points.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.480 | 3.765 | 0.911 | 0.902 |
| RF-SUF-only-15D | 0.000 | 0.000 | 0.503 | 0.000 | 3.481 | 3.765 | 0.911 | 0.902 |
| RF-SUF+PosOC-15D | -0.205 | -0.373 | 0.488 | 0.002 | 1.865 | 1.650 | 0.993 | 1.000 |
| RF-SUF+GeomOC-15D | -0.060 | -0.178 | 0.478 | 0.001 | 2.171 | 1.907 | 0.984 | 0.998 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.503`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.478`, `K_gain=0.001`).
- Performance pass: `pass` (stress pos gain=-0.060, stress vel gain=-0.178, consistency gain=0.004).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
