# rf03_low_rate_ins_drift - screen Report

- Created at: `2026-07-02 02:57:53`
- Scenario title: RF03 low radar rate plus INS drift
- MC runs: `10`
- Stress window: `[0.00, 60.00] s`
- Measurement boundary: single radar `rho/theta/phi`; no Doppler or range-rate.

## Design Before Running

- Design: Increase radar update interval and IMU drift to lengthen prediction and amplify propagated posterior-cloud differences.
- Mechanism hypothesis: Longer prediction intervals and stronger INS drift may make RF point inheritance affect Pxz/K or consistency.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.905 | 2.947 | 0.960 | 0.972 |
| RF-SUF-only-15D | 0.000 | 0.000 | 0.497 | -0.000 | 2.905 | 2.947 | 0.960 | 0.972 |
| RF-SUF+PosOC-15D | -0.036 | -0.073 | 0.488 | -0.000 | 1.694 | 1.457 | 0.997 | 1.000 |
| RF-SUF+GeomOC-15D | -0.005 | -0.011 | 0.497 | -0.000 | 2.244 | 1.933 | 0.979 | 0.994 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.497`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.497`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.005, stress vel gain=-0.011, consistency gain=-0.019).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
