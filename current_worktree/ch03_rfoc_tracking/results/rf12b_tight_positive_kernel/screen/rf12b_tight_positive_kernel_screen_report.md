# rf12b_tight_positive_kernel - screen Report

- Created at: `2026-07-05 11:55:06`
- Scenario title: RF12-b tight positive range+Doppler kernel
- MC runs: `10`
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
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 2.845 | 4.125 | 0.992 | 0.868 |
| RF-SUF-only-15D | -0.001 | 0.000 | 0.429 | 0.099 | 2.873 | 4.129 | 0.993 | 0.866 |
| RF-SUF+VelOC-like-15D | -0.001 | 0.002 | 0.457 | 0.107 | 2.826 | 3.763 | 0.993 | 0.879 |
| CKF+VelOC-like-15D | -0.000 | 0.002 | 0.000 | 0.000 | 2.809 | 3.744 | 0.993 | 0.879 |
| RF-SUF+WeakVelOC-15D | -0.001 | 0.001 | 0.429 | 0.084 | 2.858 | 4.016 | 0.993 | 0.877 |
| CKF+WeakVelOC-15D | 0.000 | 0.001 | 0.000 | 0.000 | 2.834 | 4.000 | 0.993 | 0.879 |
| RF-SUF+IndirectOC-15D | -0.001 | 0.001 | 0.443 | 0.103 | 2.857 | 3.983 | 0.993 | 0.879 |
| CKF+IndirectOC-15D | 0.000 | 0.001 | 0.000 | 0.000 | 2.830 | 3.979 | 0.993 | 0.879 |
| RF-SUF+PosOC-15D | -0.002 | -0.001 | 0.500 | 0.095 | 2.757 | 3.810 | 0.993 | 0.879 |
| RF-SUF+GeomOC-15D | -0.003 | -0.001 | 0.500 | 0.099 | 2.769 | 3.832 | 0.993 | 0.879 |
| RF-SUF+PaperPVOC-15D | -0.003 | 0.004 | 0.457 | 0.099 | 2.783 | 3.882 | 0.993 | 0.879 |
| CKF+PaperPVOC-15D | -0.003 | 0.004 | 0.000 | 0.000 | 2.764 | 3.872 | 0.993 | 0.879 |
| RF-SUF+NonPVOC-15D | -0.001 | -0.001 | 0.457 | 0.104 | 2.875 | 4.144 | 0.993 | 0.866 |
| CKF+NonPVOC-15D | -0.000 | -0.000 | 0.000 | 0.000 | 2.845 | 4.124 | 0.992 | 0.868 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.511e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.321e+01 | 4.291e-02 | 8.721e-03 | 7.590e-03 | 6.932e-02 |
| RF-SUF+VelOC-like-15D | 1.323e+01 | 3.011e-02 | 1.074e-02 | 9.174e-03 | 7.783e-02 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.006e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.324e+01 | 3.881e-02 | 9.523e-03 | 7.794e-03 | 7.507e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.140e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.376e+01 | 3.557e-02 | 1.009e-02 | 8.281e-03 | 7.651e-02 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.150e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.323e+01 | 2.353e-02 | 8.734e-03 | 8.064e-03 | 5.851e-02 |
| RF-SUF+GeomOC-15D | 1.332e+01 | 2.269e-02 | 8.078e-03 | 7.213e-03 | 5.355e-02 |
| RF-SUF+PaperPVOC-15D | 1.342e+01 | 3.318e-02 | 8.158e-03 | 8.077e-03 | 6.068e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.280e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.854e+01 | 4.621e-02 | 9.550e-03 | 8.163e-03 | 7.767e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.390e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.429`, `K_gain=0.099`).
- Performance pass: `pass` (stress pos gain=-0.001, stress vel gain=0.000, consistency gain=0.029).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.457`, `K_gain=0.107`).
- Performance pass: `pass` (stress pos gain=-0.001, stress vel gain=0.002, consistency gain=0.362).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.000, stress vel gain=0.002, consistency gain=0.381).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.429`, `K_gain=0.084`).
- Performance pass: `pass` (stress pos gain=-0.001, stress vel gain=0.001, consistency gain=0.109).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.001, consistency gain=0.125).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.443`, `K_gain=0.103`).
- Performance pass: `pass` (stress pos gain=-0.001, stress vel gain=0.001, consistency gain=0.142).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.001, consistency gain=0.146).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.500`, `K_gain=0.095`).
- Performance pass: `pass` (stress pos gain=-0.002, stress vel gain=-0.001, consistency gain=0.315).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.500`, `K_gain=0.099`).
- Performance pass: `pass` (stress pos gain=-0.003, stress vel gain=-0.001, consistency gain=0.293).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.457`, `K_gain=0.099`).
- Performance pass: `pass` (stress pos gain=-0.003, stress vel gain=0.004, consistency gain=0.243).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.003, stress vel gain=0.004, consistency gain=0.253).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.457`, `K_gain=0.104`).
- Performance pass: `pass` (stress pos gain=-0.001, stress vel gain=-0.001, consistency gain=0.030).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.000, stress vel gain=-0.000, consistency gain=0.001).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
