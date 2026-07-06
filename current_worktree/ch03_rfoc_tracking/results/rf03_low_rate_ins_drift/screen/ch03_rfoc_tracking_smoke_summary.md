# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 02:57:53`
- Scenario: `rf03_low_rate_ins_drift` - RF03 low radar rate plus INS drift
- Phase: `screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: CV truth with nominal INS mechanization
- Measurement: single radar `rho, theta, phi`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Stress window: `[0.00, 60.00] s`

Design: Increase radar update interval and IMU drift to lengthen prediction and amplify propagated posterior-cloud differences.

Hypothesis: Longer prediction intervals and stronger INS drift may make RF point inheritance affect Pxz/K or consistency.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 60.8176 | 4.21961 | 2.93274 | 0.967 | 2.763e-15 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 60.8176 | 4.21961 | 2.93276 | 0.967 | 3.256e-07 | 0.000e+00 |
| RF-SUF+PosOC-15D | 10 | 63.0218 | 4.52634 | 2.45873 | 0.985 | 2.768e-07 | 8.158e+02 |
| RF-SUF+GeomOC-15D | 10 | 61.0983 | 4.2667 | 2.68644 | 0.973 | 2.324e-07 | 2.093e+02 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 60.8176 | 4.21961 |
| RF-SUF-only-15D | 60.8176 | 4.21961 |
| RF-SUF+PosOC-15D | 63.0218 | 4.52634 |
| RF-SUF+GeomOC-15D | 61.0983 | 4.2667 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.90515 | 2.94669 | 0.960 | 0.972 |
| RF-SUF-only-15D | 2.9052 | 2.94669 | 0.960 | 0.972 |
| RF-SUF+PosOC-15D | 1.69412 | 1.45679 | 0.997 | 1.000 |
| RF-SUF+GeomOC-15D | 2.24437 | 1.9334 | 0.979 | 0.994 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.595e-02 / 7.595e-02 | 1.745e-01 / 1.745e-01 | 7.579e-02 / 7.579e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.594e-02 / 7.595e-02 | 1.745e-01 / 1.745e-01 | 7.579e-02 / 7.579e-02 | 0.497 | -0.000 |
| RF-SUF+PosOC-15D | 7.576e-02 / 7.578e-02 | 1.791e-01 / 1.791e-01 | 6.357e-02 / 6.357e-02 | 0.488 | -0.000 |
| RF-SUF+GeomOC-15D | 7.575e-02 / 7.576e-02 | 1.468e-01 / 1.468e-01 | 7.359e-02 / 7.359e-02 | 0.497 | -0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 3.951e-03 | 0.000e+00 | 5.228e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 3.951e-03 | 0.000e+00 | 5.228e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 3.951e-03 | 0.000e+00 | 5.228e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 3.951e-03 | 0.000e+00 | 5.228e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
