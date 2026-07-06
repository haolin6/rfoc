# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 02:55:32`
- Scenario: `rf01_axis_weak_geometry` - RF01 axis weak geometry
- Phase: `debug`
- MC runs: `1`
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
| CKF-15D | 1 | 28.9217 | 2.03204 | 3.20557 | 0.937 | 1.991e-15 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 28.9093 | 2.03343 | 3.2068 | 0.937 | 3.140e-08 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1 | 29.9864 | 1.94116 | 2.57415 | 0.952 | 1.039e-14 | 1.067e+02 |
| RF-SUF+GeomOC-15D | 1 | 28.9655 | 2.0963 | 2.74149 | 0.937 | 9.634e-15 | 1.890e+01 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 28.9217 | 2.03204 |
| RF-SUF-only-15D | 28.9093 | 2.03343 |
| RF-SUF+PosOC-15D | 29.9864 | 1.94116 |
| RF-SUF+GeomOC-15D | 28.9655 | 2.0963 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 3.54657 | 4.14244 | 0.911 | 0.869 |
| RF-SUF-only-15D | 3.53765 | 4.12753 | 0.909 | 0.874 |
| RF-SUF+PosOC-15D | 1.91137 | 1.0188 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 2.53346 | 2.6002 | 0.984 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 6.771e-02 / 6.771e-02 | 1.245e-01 / 1.245e-01 | 1.125e-01 / 1.125e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 6.771e-02 / 6.771e-02 | 1.245e-01 / 1.245e-01 | 1.127e-01 / 1.126e-01 | 0.429 | -0.001 |
| RF-SUF+PosOC-15D | 6.751e-02 / 6.751e-02 | 1.175e-01 / 1.175e-01 | 9.828e-02 / 9.814e-02 | 0.492 | -0.001 |
| RF-SUF+GeomOC-15D | 6.770e-02 / 6.770e-02 | 1.303e-01 / 1.303e-01 | 1.110e-01 / 1.109e-01 | 0.492 | -0.001 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 2.817e-01 | 0.000e+00 | 7.810e+02 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 2.818e-01 | 0.000e+00 | 7.810e+02 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 2.804e-01 | 0.000e+00 | 7.811e+02 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 2.802e-01 | 0.000e+00 | 7.811e+02 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
