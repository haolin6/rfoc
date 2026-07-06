# rf13b_sar_matching_stats - debug Report

- Created at: `2026-07-06 14:09:55`
- Scenario title: RF13-B full SAR matching-area statistics proxy
- MC runs: `1`
- Stress window: `[0.00, 36.00] s`
- Measurement boundary: SAR matching-area full statistics proxy `SAR range+Hz-Doppler`.
- Landmark schedule proxy: `252` candidates, `50` preloaded, `8` active unique landmarks.
- Landmark switch fraction: `1.000`; visible preloaded count mean/min/max: `50.0 / 50 / 50`.

- SAR statistics: `lambda=0.03 m`, `sigma_R=3 m`, `sigma_fd=20 Hz`, `landmark_std=8 m`.


## Design Before Running

- Design: After RF13-A failed, keep the same ground landmark schedule but replace m/s range-rate with SAR Hz Doppler and landmark-std equivalent measurement covariance.
- Mechanism hypothesis: If Beijing SAR/INS gains require full SAR statistics rather than schedule form alone, adding Hz Doppler and R_eq may recover RF Pzz/Pxz/K response that RF13-A lost.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 1.225 | 3.280 | 1.000 | 0.983 |
| RF-SUF-only-15D | -0.022 | 0.005 | 0.333 | -0.092 | 1.197 | 3.151 | 1.000 | 0.983 |
| RF-SUF+VelOC-like-15D | -0.335 | 0.138 | 0.183 | -0.178 | 1.431 | 2.050 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | -0.321 | 0.092 | 0.000 | 0.000 | 1.400 | 2.130 | 1.000 | 0.983 |
| RF-SUF+WeakVelOC-15D | -0.170 | 0.043 | 0.267 | 0.072 | 1.197 | 2.544 | 1.000 | 0.983 |
| CKF+WeakVelOC-15D | -0.084 | 0.046 | 0.000 | 0.000 | 1.269 | 2.632 | 1.000 | 0.983 |
| RF-SUF+IndirectOC-15D | -0.156 | 0.089 | 0.200 | 0.019 | 1.247 | 2.269 | 1.000 | 0.994 |
| CKF+IndirectOC-15D | -0.060 | 0.078 | 0.000 | 0.000 | 1.293 | 2.647 | 1.000 | 0.983 |
| RF-SUF+PosOC-15D | -0.189 | 0.103 | 0.233 | -0.058 | 1.106 | 2.138 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | -0.244 | 0.133 | 0.233 | -0.092 | 1.237 | 1.994 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | -0.265 | 0.087 | 0.517 | 0.040 | 1.079 | 1.827 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | -0.312 | 0.074 | 0.000 | 0.000 | 1.179 | 1.898 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | -0.182 | 0.152 | 0.200 | -0.060 | 1.286 | 1.791 | 1.000 | 0.983 |
| CKF+NonPVOC-15D | -0.092 | 0.147 | 0.000 | 0.000 | 1.398 | 2.194 | 1.000 | 0.983 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.522e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 8.705e-02 | 6.994e-02 | 9.421e-02 | 1.167e-02 | 1.310e-01 |
| RF-SUF+VelOC-like-15D | 2.072e-01 | 1.970e-01 | 1.642e-01 | 1.099e-01 | 1.942e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 9.112e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.360e-01 | 1.213e-01 | 1.250e-01 | 2.523e-02 | 1.565e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.178e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 2.519e-01 | 2.414e-01 | 1.538e-01 | 5.827e-02 | 1.979e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.257e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 2.687e-01 | 2.638e-01 | 1.643e-01 | 8.277e-02 | 2.164e-01 |
| RF-SUF+GeomOC-15D | 1.965e-01 | 1.888e-01 | 1.650e-01 | 8.655e-02 | 1.962e-01 |
| RF-SUF+PaperPVOC-15D | 1.340e-01 | 4.474e-02 | 9.245e-02 | 2.372e-02 | 9.794e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 9.325e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 2.622e-01 | 2.468e-01 | 1.632e-01 | 9.787e-02 | 2.085e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.171e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.333`, `K_gain=-0.092`).
- Performance pass: `pass` (stress pos gain=-0.022, stress vel gain=0.005, consistency gain=0.129).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.183`, `K_gain=-0.178`).
- Performance pass: `pass` (stress pos gain=-0.335, stress vel gain=0.138, consistency gain=0.206).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.321, stress vel gain=0.092, consistency gain=0.175).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.267`, `K_gain=0.072`).
- Performance pass: `pass` (stress pos gain=-0.170, stress vel gain=0.043, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.084, stress vel gain=0.046, consistency gain=0.044).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.200`, `K_gain=0.019`).
- Performance pass: `pass` (stress pos gain=-0.156, stress vel gain=0.089, consistency gain=0.022).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.060, stress vel gain=0.078, consistency gain=0.068).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.233`, `K_gain=-0.058`).
- Performance pass: `pass` (stress pos gain=-0.189, stress vel gain=0.103, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.233`, `K_gain=-0.092`).
- Performance pass: `pass` (stress pos gain=-0.244, stress vel gain=0.133, consistency gain=0.012).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.517`, `K_gain=0.040`).
- Performance pass: `pass` (stress pos gain=-0.265, stress vel gain=0.087, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.312, stress vel gain=0.074, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.200`, `K_gain=-0.060`).
- Performance pass: `pass` (stress pos gain=-0.182, stress vel gain=0.152, consistency gain=0.061).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.092, stress vel gain=0.147, consistency gain=0.173).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
- RF13-B is a full SAR statistics necessity check: Hz Doppler and landmark-std equivalent R are enabled, but this is still not the complete Beijing INS/SAR pipeline.
