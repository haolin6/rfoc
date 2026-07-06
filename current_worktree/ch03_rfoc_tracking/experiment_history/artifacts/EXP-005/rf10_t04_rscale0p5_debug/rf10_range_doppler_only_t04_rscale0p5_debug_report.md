# rf10_range_doppler_only - t04_rscale0p5_debug Report

- Created at: `2026-07-05 11:31:18`
- Scenario title: RF10 SAR-like range+Doppler only / R x0.5
- MC runs: `1`
- Stress window: `[18.00, 52.00] s`
- Measurement boundary: single range+Doppler radar `range+Doppler`.
- Radar outage windows: `[22 29;42 46] s`.

## Design Before Running

- Design: Keep the RF08/RF09 S-turn, outage pressure, nonlinear RF propagation, and radar location, but remove angle measurements so the update is a SAR-like range+Doppler pair rather than rho/theta/phi/rhodot. Phase modifier: scale both range and Doppler noise by 0.5.
- Mechanism hypothesis: If the SAR positive case is driven by the range+Doppler measurement-statistics structure rather than direct velocity rank alone, stripping angle channels should create stronger Pzz/Pxz/K response than RF08/RF09. This checks whether RF10 was limited by measurement noise being too loose.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 1.365 | 1.234 | 1.000 | 1.000 |
| RF-SUF-only-15D | -0.144 | -0.189 | 0.656 | 0.301 | 1.750 | 1.502 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 0.005 | -0.090 | 0.426 | -0.060 | 1.748 | 1.146 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | -0.318 | -0.211 | 0.000 | 0.000 | 1.290 | 0.797 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | -0.058 | -0.139 | 0.508 | 0.011 | 1.669 | 1.252 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | -0.166 | -0.104 | 0.000 | 0.000 | 1.285 | 0.948 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 0.000 | -0.109 | 0.836 | 0.326 | 1.558 | 1.304 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | -0.163 | -0.126 | 0.000 | 0.000 | 1.205 | 0.925 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 0.387 | -0.098 | 0.328 | -0.288 | 1.811 | 1.236 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 0.137 | -0.049 | 0.508 | -0.153 | 1.330 | 1.026 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 0.261 | -0.046 | 0.475 | -0.050 | 1.669 | 1.274 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 0.005 | -0.108 | 0.000 | 0.000 | 1.335 | 1.036 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | -0.075 | -0.142 | 0.492 | -0.076 | 1.551 | 1.245 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | -0.090 | -0.151 | 0.000 | 0.000 | 1.333 | 1.188 | 1.000 | 1.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 3.632e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 2.437e-01 | 2.393e-01 | 2.407e-01 | 1.878e-01 | 3.449e-01 |
| RF-SUF+VelOC-like-15D | 9.976e-02 | 9.207e-02 | 1.997e-01 | 1.655e-01 | 2.391e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.750e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.577e-01 | 1.430e-01 | 2.075e-01 | 1.610e-01 | 2.908e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 2.076e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.497e-01 | 1.412e-01 | 1.238e-01 | 6.069e-02 | 2.844e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 2.416e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.388e-01 | 1.362e-01 | 1.913e-01 | 2.167e-01 | 2.916e-01 |
| RF-SUF+GeomOC-15D | 6.975e-01 | 5.771e-02 | 5.611e-02 | 2.304e-02 | 2.235e-01 |
| RF-SUF+PaperPVOC-15D | 2.371e-01 | 2.342e-01 | 2.257e-01 | 1.842e-01 | 2.645e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 2.909e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 2.342e-01 | 2.246e-01 | 2.067e-01 | 1.965e-01 | 3.331e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.892e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `pass` (`K_better_fraction=0.656`, `K_gain=0.301`).
- Performance pass: `pass` (stress pos gain=-0.144, stress vel gain=-0.189, consistency gain=0.385).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.426`, `K_gain=-0.060`).
- Performance pass: `pass` (stress pos gain=0.005, stress vel gain=-0.090, consistency gain=0.383).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.318, stress vel gain=-0.211, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.508`, `K_gain=0.011`).
- Performance pass: `pass` (stress pos gain=-0.058, stress vel gain=-0.139, consistency gain=0.303).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.166, stress vel gain=-0.104, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `pass` (`K_better_fraction=0.836`, `K_gain=0.326`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=-0.109, consistency gain=0.193).
- Overall: `pass`.
- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.163, stress vel gain=-0.126, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.328`, `K_gain=-0.288`).
- Performance pass: `pass` (stress pos gain=0.387, stress vel gain=-0.098, consistency gain=0.446).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.508`, `K_gain=-0.153`).
- Performance pass: `pass` (stress pos gain=0.137, stress vel gain=-0.049, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.475`, `K_gain=-0.050`).
- Performance pass: `pass` (stress pos gain=0.261, stress vel gain=-0.046, consistency gain=0.304).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.005, stress vel gain=-0.108, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.492`, `K_gain=-0.076`).
- Performance pass: `pass` (stress pos gain=-0.075, stress vel gain=-0.142, consistency gain=0.185).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.090, stress vel gain=-0.151, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.
