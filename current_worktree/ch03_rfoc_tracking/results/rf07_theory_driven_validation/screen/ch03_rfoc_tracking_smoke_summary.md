# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 03:00:32`
- Scenario: `rf07_theory_driven_validation` - RF07 theory-driven validation
- Phase: `screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: Theory-driven angle-wrap S-turn truth with nominal INS mechanization
- Measurement: single radar `rho, theta, phi`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Stress window: `[12.00, 34.00] s`

Design: After RF06 principle rethink, force an angle-dominant multi-frame scene across the azimuth branch boundary while keeping rho/theta/phi only.

Hypothesis: RF should matter only if the nonlinear angular posterior shape carries information that CKF covariance resampling discards; crossing the atan2 branch with angle-dominant measurements is designed to create that posterior shape.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 66.5333 | 4.81499 | 2.94848 | 0.968 | 2.065e-15 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 66.5307 | 4.81405 | 2.94848 | 0.968 | 6.386e-08 | 0.000e+00 |
| RF-SUF+PosOC-15D | 10 | 68.4232 | 5.10097 | 2.42761 | 0.986 | 3.712e-08 | 6.207e+02 |
| RF-SUF+GeomOC-15D | 10 | 68.0561 | 5.09877 | 2.48462 | 0.984 | 5.993e-08 | 9.856e+01 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 33.6674 | 3.56741 |
| RF-SUF-only-15D | 33.6592 | 3.56621 |
| RF-SUF+PosOC-15D | 35.6714 | 4.04208 |
| RF-SUF+GeomOC-15D | 36.9692 | 3.89242 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.48997 | 2.56931 | 0.992 | 0.983 |
| RF-SUF-only-15D | 2.48785 | 2.56397 | 0.992 | 0.983 |
| RF-SUF+PosOC-15D | 1.55176 | 1.32943 | 0.998 | 1.000 |
| RF-SUF+GeomOC-15D | 1.73905 | 1.60964 | 0.996 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.264e-02 / 7.264e-02 | 7.599e-02 / 7.599e-02 | 2.261e-01 / 2.261e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.264e-02 / 7.264e-02 | 7.599e-02 / 7.599e-02 | 2.260e-01 / 2.260e-01 | 0.514 | 0.000 |
| RF-SUF+PosOC-15D | 7.288e-02 / 7.288e-02 | 7.644e-02 / 7.644e-02 | 1.851e-01 / 1.852e-01 | 0.516 | 0.000 |
| RF-SUF+GeomOC-15D | 7.283e-02 / 7.283e-02 | 7.723e-02 / 7.723e-02 | 2.160e-01 / 2.160e-01 | 0.508 | 0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 6.235e-02 | 0.000e+00 | 6.470e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 6.235e-02 | 0.000e+00 | 6.470e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 6.240e-02 | 0.000e+00 | 6.470e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 6.235e-02 | 0.000e+00 | 6.470e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
