# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 03:03:13`
- Scenario: `rf07b_nonlinear_rf_validation` - RF07-b nonlinear RF propagation validation
- Phase: `screen`
- MC runs: `10`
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
| CKF-15D | 10 | 68.7242 | 6.4638 | 3.02473 | 0.954 | 2.693e-15 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 68.7382 | 6.46415 | 3.02059 | 0.956 | 2.825e-05 | 0.000e+00 |
| RF-SUF+PosOC-15D | 10 | 69.9049 | 6.73936 | 2.40367 | 0.986 | 1.640e-05 | 7.403e+02 |
| RF-SUF+GeomOC-15D | 10 | 69.9135 | 6.72415 | 2.44653 | 0.986 | 3.397e-05 | 1.320e+02 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 39.9596 | 6.83037 |
| RF-SUF-only-15D | 40.0122 | 6.83778 |
| RF-SUF+PosOC-15D | 38.9187 | 7.34808 |
| RF-SUF+GeomOC-15D | 41.2045 | 7.11652 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.82369 | 3.55085 | 0.965 | 0.913 |
| RF-SUF-only-15D | 2.81619 | 3.50082 | 0.964 | 0.916 |
| RF-SUF+PosOC-15D | 1.61677 | 1.43319 | 0.998 | 1.000 |
| RF-SUF+GeomOC-15D | 1.77981 | 1.6913 | 0.996 | 0.993 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.064e-02 / 7.064e-02 | 7.448e-02 / 7.448e-02 | 2.141e-01 / 2.141e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.064e-02 / 7.063e-02 | 7.448e-02 / 7.447e-02 | 2.156e-01 / 2.143e-01 | 0.492 | -0.006 |
| RF-SUF+PosOC-15D | 7.095e-02 / 7.095e-02 | 7.507e-02 / 7.507e-02 | 1.859e-01 / 1.855e-01 | 0.480 | -0.002 |
| RF-SUF+GeomOC-15D | 7.096e-02 / 7.096e-02 | 7.579e-02 / 7.578e-02 | 2.015e-01 / 2.013e-01 | 0.524 | -0.001 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 5.951e-02 | 0.000e+00 | 6.472e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 5.951e-02 | 0.000e+00 | 6.472e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 5.963e-02 | 0.000e+00 | 6.472e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 5.961e-02 | 0.000e+00 | 6.472e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
