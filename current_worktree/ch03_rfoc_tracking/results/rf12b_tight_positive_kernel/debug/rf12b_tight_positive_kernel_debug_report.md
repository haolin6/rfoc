# rf12b_tight_positive_kernel - debug Report

- Created at: `2026-07-05 11:54:13`
- Scenario title: RF12-b tight positive range+Doppler kernel
- MC runs: `1`
- Stress window: `[0.00, 6.00] s`
- Measurement boundary: single range+Doppler radar `range+Doppler`.

## Design Before Running

- Design: Start from the RF10 trajectory state at t=12.0 s and keep the same S-turn acceleration phase, so the shortened run keeps only the core positive approach geometry around range 2000 m to 1500 m.
- Mechanism hypothesis: If RF12 failed because the local-positive window still included negative-response edges, this tighter kernel should increase RF-SUF-only K_better_fraction.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 1.006 | 0.478 | 1.000 | 1.000 |
| RF-SUF-only-15D | 0.009 | -0.002 | 0.714 | 0.157 | 1.052 | 0.477 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 0.003 | 0.008 | 0.714 | 0.161 | 1.047 | 0.421 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | -0.004 | 0.007 | 0.000 | 0.000 | 1.001 | 0.423 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 0.006 | 0.001 | 0.714 | 0.147 | 1.050 | 0.455 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | -0.001 | 0.002 | 0.000 | 0.000 | 1.005 | 0.458 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 0.006 | 0.005 | 0.714 | 0.148 | 1.047 | 0.444 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | -0.002 | 0.005 | 0.000 | 0.000 | 1.003 | 0.447 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 0.007 | 0.015 | 1.000 | 0.109 | 0.905 | 0.412 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 0.007 | 0.013 | 0.714 | 0.186 | 0.962 | 0.417 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 0.011 | -0.000 | 0.714 | 0.142 | 0.958 | 0.458 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 0.005 | 0.000 | 0.000 | 0.000 | 0.914 | 0.459 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 0.008 | -0.002 | 0.714 | 0.151 | 1.051 | 0.477 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 0.000 | 0.000 | 0.000 | 0.000 | 1.005 | 0.478 | 1.000 | 1.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.721e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 8.161e-02 | 4.846e-02 | 9.199e-03 | 1.195e-02 | 7.126e-02 |
| RF-SUF+VelOC-like-15D | 5.397e-02 | 3.014e-02 | 9.061e-03 | 1.113e-02 | 6.681e-02 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.122e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 7.427e-02 | 3.797e-02 | 8.425e-03 | 1.051e-02 | 6.398e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.041e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 6.362e-02 | 3.601e-02 | 8.427e-03 | 1.047e-02 | 6.368e-02 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.037e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 7.320e-02 | 1.573e-02 | 5.998e-03 | 5.946e-03 | 3.113e-02 |
| RF-SUF+GeomOC-15D | 4.865e-02 | 2.438e-02 | 8.197e-03 | 1.035e-02 | 5.806e-02 |
| RF-SUF+PaperPVOC-15D | 5.844e-02 | 3.768e-02 | 8.757e-03 | 1.131e-02 | 5.951e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.127e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 6.839e-02 | 4.799e-02 | 8.830e-03 | 1.133e-02 | 6.822e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 8.938e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `pass` (`K_better_fraction=0.714`, `K_gain=0.157`).
- Performance pass: `pass` (stress pos gain=0.009, stress vel gain=-0.002, consistency gain=0.046).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `pass` (`K_better_fraction=0.714`, `K_gain=0.161`).
- Performance pass: `pass` (stress pos gain=0.003, stress vel gain=0.008, consistency gain=0.041).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.004, stress vel gain=0.007, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `pass` (`K_better_fraction=0.714`, `K_gain=0.147`).
- Performance pass: `pass` (stress pos gain=0.006, stress vel gain=0.001, consistency gain=0.045).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.001, stress vel gain=0.002, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `pass` (`K_better_fraction=0.714`, `K_gain=0.148`).
- Performance pass: `pass` (stress pos gain=0.006, stress vel gain=0.005, consistency gain=0.041).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.002, stress vel gain=0.005, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `pass` (`K_better_fraction=1.000`, `K_gain=0.109`).
- Performance pass: `pass` (stress pos gain=0.007, stress vel gain=0.015, consistency gain=0.000).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### RF-SUF+GeomOC-15D

- Mechanism pass: `pass` (`K_better_fraction=0.714`, `K_gain=0.186`).
- Performance pass: `pass` (stress pos gain=0.007, stress vel gain=0.013, consistency gain=0.000).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `pass` (`K_better_fraction=0.714`, `K_gain=0.142`).
- Performance pass: `pass` (stress pos gain=0.011, stress vel gain=-0.000, consistency gain=0.000).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.005, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `pass` (`K_better_fraction=0.714`, `K_gain=0.151`).
- Performance pass: `pass` (stress pos gain=0.008, stress vel gain=-0.002, consistency gain=0.046).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
