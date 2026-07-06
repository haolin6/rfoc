# rf08_doppler_maneuver - screen Report

- Created at: `2026-07-02 10:08:46`
- Scenario title: RF08 Doppler maneuver and outage recovery
- MC runs: `10`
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
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.337 | 3.084 | 0.962 | 0.962 |
| RF-SUF-only-15D | -0.004 | -0.009 | 0.484 | -0.000 | 3.335 | 3.088 | 0.962 | 0.962 |
| RF-SUF+PosOC-15D | -0.238 | -0.218 | 0.505 | 0.000 | 1.795 | 2.020 | 0.997 | 0.995 |
| RF-SUF+GeomOC-15D | -0.113 | -0.086 | 0.498 | -0.000 | 1.953 | 1.781 | 0.995 | 0.997 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.484`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.004, stress vel gain=-0.009, consistency gain=0.002).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.498`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.113, stress vel gain=-0.086, consistency gain=-0.033).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If both RF-SUF-only and RF-SUF+GeomOC fail, this run should be entered into `rf_activation_findings.md` as a negative result for its stated mechanism hypothesis.
- If only RF-SUF+GeomOC passes, treat the result as OC-assisted rather than pure RF-SUF evidence.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
