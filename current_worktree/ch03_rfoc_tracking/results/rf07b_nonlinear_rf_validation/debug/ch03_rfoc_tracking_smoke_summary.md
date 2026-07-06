# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 03:02:29`
- Scenario: `rf07b_nonlinear_rf_validation` - RF07-b nonlinear RF propagation validation
- Phase: `debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: Angle-wrap S-turn truth with nonlinear RF error-sigma propagation
- Measurement: single radar `rho, theta, phi`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Stress window: `[12.00, 34.00] s`

Design: After RF07 failed, keep the angle-dominant branch-boundary scene but let the RF branch propagate posterior error sigma points through a nonlinear INS-error mapping instead of only Phi.

Hypothesis: If the previous failures came from linear Phi suppressing RF point inheritance, nonlinear error-sigma propagation should create a measurable K diagnostic difference under maneuver and angle-dominant rho/theta/phi updates.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 36.9087 | 3.62526 | 2.43765 | 0.980 | 1.557e-15 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 36.9304 | 3.62583 | 2.43625 | 0.980 | 2.825e-05 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1 | 39.3403 | 4.10025 | 1.97022 | 1.000 | 1.525e-05 | 7.520e+02 |
| RF-SUF+GeomOC-15D | 1 | 40.5835 | 3.57627 | 1.957 | 1.000 | 2.353e-05 | 1.359e+02 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 37.3134 | 2.90218 |
| RF-SUF-only-15D | 37.3221 | 2.90422 |
| RF-SUF+PosOC-15D | 40.1449 | 4.37176 |
| RF-SUF+GeomOC-15D | 46.4254 | 2.24702 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.23958 | 1.53198 | 0.993 | 1.000 |
| RF-SUF-only-15D | 2.23706 | 1.52532 | 0.993 | 1.000 |
| RF-SUF+PosOC-15D | 1.27624 | 0.637626 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 1.39485 | 0.772591 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.480e-02 / 7.480e-02 | 7.870e-02 / 7.870e-02 | 2.184e-01 / 2.184e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.480e-02 / 7.480e-02 | 7.870e-02 / 7.870e-02 | 2.222e-01 / 2.189e-01 | 0.440 | -0.015 |
| RF-SUF+PosOC-15D | 7.470e-02 / 7.468e-02 | 7.886e-02 / 7.886e-02 | 1.974e-01 / 1.963e-01 | 0.480 | -0.006 |
| RF-SUF+GeomOC-15D | 7.506e-02 / 7.506e-02 | 7.992e-02 / 7.992e-02 | 2.149e-01 / 2.147e-01 | 0.560 | -0.001 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 5.927e-02 | 0.000e+00 | 6.472e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 5.927e-02 | 0.000e+00 | 6.472e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 5.945e-02 | 0.000e+00 | 6.472e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 5.938e-02 | 0.000e+00 | 6.472e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
