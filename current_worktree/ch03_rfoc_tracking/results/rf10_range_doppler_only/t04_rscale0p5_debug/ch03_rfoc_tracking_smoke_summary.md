# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 11:31:18`
- Scenario: `rf10_range_doppler_only` - RF10 SAR-like range+Doppler only / R x0.5
- Phase: `t04_rscale0p5_debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with SAR-like range+Doppler only and short outages
- Measurement: single range+Doppler radar `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[18.00, 52.00] s`

- Radar outage windows: `[22 29;42 46] s`

Design: Keep the RF08/RF09 S-turn, outage pressure, nonlinear RF propagation, and radar location, but remove angle measurements so the update is a SAR-like range+Doppler pair rather than rho/theta/phi/rhodot. Phase modifier: scale both range and Doppler noise by 0.5.

Hypothesis: If the SAR positive case is driven by the range+Doppler measurement-statistics structure rather than direct velocity rank alone, stripping angle channels should create stronger Pzz/Pxz/K response than RF08/RF09. This checks whether RF10 was limited by measurement noise being too loose.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 172.71 | 7.71629 | 0.906559 | 1.000 | 4.591e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 195.753 | 8.97185 | 0.697166 | 1.000 | 8.344e-06 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 165.696 | 8.91984 | 0.514141 | 1.000 | 6.563e-06 | 3.000e-18 | 1.971e+00 |
| CKF+VelOC-like-15D | 1 | 192.813 | 8.61877 | 0.629723 | 1.000 | 7.410e-15 | 3.000e-18 | 2.444e+00 |
| RF-SUF+WeakVelOC-15D | 1 | 173.355 | 8.84294 | 0.607805 | 1.000 | 7.769e-06 | 3.000e-18 | 4.008e-01 |
| CKF+WeakVelOC-15D | 1 | 185.02 | 8.18679 | 0.766437 | 1.000 | 6.105e-15 | 3.000e-18 | 4.741e-01 |
| RF-SUF+IndirectOC-15D | 1 | 161.823 | 8.88257 | 0.579241 | 1.000 | 7.870e-06 | 3.000e-18 | 4.419e-01 |
| CKF+IndirectOC-15D | 1 | 180.87 | 8.26018 | 0.770283 | 1.000 | 5.257e-15 | 3.000e-18 | 4.762e-01 |
| RF-SUF+PosOC-15D | 1 | 127.892 | 9.28306 | 0.405556 | 1.000 | 6.605e-06 | 9.784e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 151.954 | 8.33488 | 0.474858 | 1.000 | 5.896e-06 | 6.880e+02 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 1 | 138.639 | 8.71075 | 0.474968 | 1.000 | 6.762e-06 | 1.121e+03 | 2.489e+00 |
| CKF+PaperPVOC-15D | 1 | 168.532 | 8.31552 | 0.595394 | 1.000 | 6.118e-15 | 1.376e+03 | 3.002e+00 |
| RF-SUF+NonPVOC-15D | 1 | 180.307 | 8.76643 | 0.607901 | 1.000 | 7.736e-06 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 180.073 | 8.43805 | 0.789411 | 1.000 | 6.101e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 153.996 | 7.03456 |
| RF-SUF-only-15D | 176.16 | 8.36606 |
| RF-SUF+VelOC-like-15D | 153.251 | 7.66889 |
| CKF+VelOC-like-15D | 202.908 | 8.52096 |
| RF-SUF+WeakVelOC-15D | 162.89 | 8.0148 |
| CKF+WeakVelOC-15D | 179.598 | 7.76507 |
| RF-SUF+IndirectOC-15D | 153.994 | 7.80307 |
| CKF+IndirectOC-15D | 179.119 | 7.91852 |
| RF-SUF+PosOC-15D | 94.364 | 7.72157 |
| RF-SUF+GeomOC-15D | 132.849 | 7.38152 |
| RF-SUF+PaperPVOC-15D | 113.821 | 7.35498 |
| CKF+PaperPVOC-15D | 153.211 | 7.79435 |
| RF-SUF+NonPVOC-15D | 165.554 | 8.03433 |
| CKF+NonPVOC-15D | 167.827 | 8.09514 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 1.3653 | 1.23397 | 1.000 | 1.000 |
| RF-SUF-only-15D | 1.7503 | 1.5018 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 1.74843 | 1.14551 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 1.28965 | 0.797197 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 1.66874 | 1.25188 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | 1.28524 | 0.947686 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 1.5584 | 1.30422 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | 1.2045 | 0.925332 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 1.81096 | 1.23618 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 1.32995 | 1.02576 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 1.6689 | 1.27389 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 1.33499 | 1.0362 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 1.55066 | 1.24478 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 1.33312 | 1.1876 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1.258e+00 / 1.258e+00 | 4.349e-02 / 4.349e-02 | 4.214e-01 / 4.214e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.758e-01 / 1.359e+00 | 1.901e-01 / 2.849e-02 | 2.994e-01 / 4.284e-01 | 0.656 | 0.301 |
| RF-SUF+VelOC-like-15D | 9.262e-01 / 1.425e+00 | 1.757e-01 / 2.845e-02 | 3.199e-01 / 3.018e-01 | 0.426 | -0.060 |
| CKF+VelOC-like-15D | 1.379e+00 / 1.379e+00 | 5.220e-02 / 5.220e-02 | 3.682e-01 / 3.682e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 8.740e-01 / 1.383e+00 | 1.655e-01 / 2.668e-02 | 3.806e-01 / 3.849e-01 | 0.508 | 0.011 |
| CKF+WeakVelOC-15D | 1.344e+00 / 1.344e+00 | 4.458e-02 / 4.458e-02 | 4.172e-01 / 4.172e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 1.075e+00 / 1.367e+00 | 6.560e-02 / 2.677e-02 | 2.641e-01 / 3.916e-01 | 0.836 | 0.326 |
| CKF+IndirectOC-15D | 1.363e+00 / 1.363e+00 | 4.518e-02 / 4.518e-02 | 3.967e-01 / 3.967e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 9.371e-01 / 1.417e+00 | 2.198e-01 / 2.847e-02 | 3.549e-01 / 2.756e-01 | 0.328 | -0.288 |
| RF-SUF+GeomOC-15D | 1.208e+00 / 1.292e+00 | 4.991e-02 / 3.307e-02 | 4.354e-01 / 3.776e-01 | 0.508 | -0.153 |
| RF-SUF+PaperPVOC-15D | 7.889e-01 / 1.331e+00 | 1.872e-01 / 2.647e-02 | 3.688e-01 / 3.512e-01 | 0.475 | -0.050 |
| CKF+PaperPVOC-15D | 1.292e+00 / 1.292e+00 | 3.244e-02 / 3.244e-02 | 3.519e-01 / 3.519e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 8.639e-01 / 1.365e+00 | 1.994e-01 / 2.897e-02 | 3.997e-01 / 3.715e-01 | 0.492 | -0.076 |
| CKF+NonPVOC-15D | 1.294e+00 / 1.294e+00 | 4.510e-02 / 4.510e-02 | 4.371e-01 / 4.371e-01 | 0.000 | 0.000 |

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

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 2.769e-02 | 6.250e+00 | 1.183e+03 | 1.600e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 2.768e-02 | 6.250e+00 | 1.219e+03 | 1.600e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 2.781e-02 | 6.250e+00 | 1.132e+03 | 1.600e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 2.785e-02 | 6.250e+00 | 1.159e+03 | 1.600e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 2.773e-02 | 6.250e+00 | 1.158e+03 | 1.600e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 2.773e-02 | 6.250e+00 | 1.193e+03 | 1.600e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 2.776e-02 | 6.250e+00 | 1.114e+03 | 1.600e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 2.777e-02 | 6.250e+00 | 1.155e+03 | 1.600e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 2.806e-02 | 6.250e+00 | 1.088e+03 | 1.600e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 2.785e-02 | 6.250e+00 | 1.161e+03 | 1.600e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 2.794e-02 | 6.250e+00 | 1.108e+03 | 1.600e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 2.785e-02 | 6.250e+00 | 1.181e+03 | 1.600e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 2.768e-02 | 6.250e+00 | 1.198e+03 | 1.600e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 2.772e-02 | 6.250e+00 | 1.193e+03 | 1.600e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- `range+Doppler` removes the angle channels and is used here as a SAR-like measurement-statistics probe; it is not yet a full SAR matching-area scene.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
