# rf08_doppler_maneuver - debug Report

- Created at: `2026-07-02 10:07:54`
- Scenario title: RF08 Doppler maneuver and outage recovery
- MC runs: `1`
- Stress window: `[18.00, 52.00] s`
- Measurement boundary: single radar `rho/theta/phi/rhodot`.
- Radar outage windows: `[22 29;42 46] s`.

## Design Before Running

- Design: Add a single-radar range-rate channel to rho/theta/phi, use an S-turn maneuver, and include short radar outages to test whether direct radial-velocity information activates RF point inheritance.
- Mechanism hypothesis: Doppler adds a direct velocity projection and couples position with velocity; during maneuver and outage recovery, RF-SUF may preserve useful posterior-cloud structure that CKF resampling discards.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.564 | 3.831 | 0.995 | 0.955 |
| RF-SUF-only-15D | 0.001 | 0.001 | 0.492 | -0.000 | 3.559 | 3.827 | 0.995 | 0.953 |
| RF-SUF+PosOC-15D | -0.043 | -0.227 | 0.541 | 0.000 | 1.523 | 1.927 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 0.092 | 0.092 | 0.459 | 0.000 | 1.635 | 1.540 | 1.000 | 1.000 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.492`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=0.001, consistency gain=0.005).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.459`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.092, stress vel gain=0.092, consistency gain=-0.005).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
