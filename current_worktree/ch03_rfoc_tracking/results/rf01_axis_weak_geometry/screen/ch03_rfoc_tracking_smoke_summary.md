# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 02:57:27`
- Scenario: `rf01_axis_weak_geometry` - RF01 axis weak geometry
- Phase: `screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: CV truth with nominal INS mechanization
- Measurement: single radar `rho, theta, phi`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Stress window: `[0.00, 38.00] s`

Design: Move the trajectory close to the radar vertical axis so the horizontal range is small while avoiding numerical singularity.

Hypothesis: Weak angular geometry and stronger angle nonlinearity may make inherited RF points produce different Pzz/Pxz/K than standard CKF resampling.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 46.4562 | 3.61711 | 3.05155 | 0.944 | 2.399e-15 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 46.453 | 3.61427 | 3.05259 | 0.944 | 3.140e-08 | 0.000e+00 |
| RF-SUF+PosOC-15D | 10 | 46.9683 | 3.92468 | 2.59588 | 0.970 | 1.052e-08 | 1.030e+02 |
| RF-SUF+GeomOC-15D | 10 | 46.466 | 3.68521 | 2.71941 | 0.956 | 6.890e-09 | 1.708e+01 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 46.4562 | 3.61711 |
| RF-SUF-only-15D | 46.453 | 3.61427 |
| RF-SUF+PosOC-15D | 46.9683 | 3.92468 |
| RF-SUF+GeomOC-15D | 46.466 | 3.68521 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.50642 | 3.09799 | 0.971 | 0.948 |
| RF-SUF-only-15D | 2.50425 | 3.09616 | 0.971 | 0.950 |
| RF-SUF+PosOC-15D | 1.55263 | 1.30579 | 0.997 | 1.000 |
| RF-SUF+GeomOC-15D | 1.94045 | 2.25508 | 0.994 | 0.990 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.464e-02 / 7.464e-02 | 1.219e-01 / 1.219e-01 | 1.111e-01 / 1.111e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.464e-02 / 7.464e-02 | 1.219e-01 / 1.219e-01 | 1.112e-01 / 1.112e-01 | 0.494 | -0.000 |
| RF-SUF+PosOC-15D | 7.418e-02 / 7.419e-02 | 1.166e-01 / 1.166e-01 | 9.695e-02 / 9.693e-02 | 0.517 | -0.000 |
| RF-SUF+GeomOC-15D | 7.460e-02 / 7.461e-02 | 1.268e-01 / 1.268e-01 | 1.095e-01 / 1.095e-01 | 0.508 | 0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 2.861e-01 | 0.000e+00 | 7.806e+02 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 2.860e-01 | 0.000e+00 | 7.806e+02 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 2.858e-01 | 0.000e+00 | 7.807e+02 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 2.858e-01 | 0.000e+00 | 7.806e+02 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
