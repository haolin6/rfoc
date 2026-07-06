# rf00_baseline - formal Report

- Created at: `2026-07-02 02:57:08`
- Scenario title: RF00 current baseline
- MC runs: `50`
- Stress window: `[0.00, 36.00] s`
- Measurement boundary: single radar `rho/theta/phi`; no Doppler or range-rate.

## Design Before Running

- Design: Current CV truth, nominal INS mechanization, and one fixed radar at the origin.
- Mechanism hypothesis: Formalize the current negative result: RF-SUF should remain close to CKF and K gain should remain near zero if the clean scene is not activating RF.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Formal mechanism: `K_better_fraction >= 0.65` and `K_gain >= 0.05`.
- Formal performance: stress-window position or velocity RMSE improves by at least 5.0%, while full-time RMSE worsens by no more than 2%.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.286 | 3.418 | 0.930 | 0.930 |
| RF-SUF-only-15D | -0.000 | 0.000 | 0.491 | -0.000 | 3.286 | 3.418 | 0.930 | 0.930 |
| RF-SUF+PosOC-15D | -0.035 | -0.129 | 0.467 | -0.000 | 1.738 | 1.856 | 0.992 | 0.993 |
| RF-SUF+GeomOC-15D | -0.006 | -0.046 | 0.486 | -0.000 | 2.384 | 2.268 | 0.970 | 0.986 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.491`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.000, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.486`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.006, stress vel gain=-0.046, consistency gain=0.001).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
