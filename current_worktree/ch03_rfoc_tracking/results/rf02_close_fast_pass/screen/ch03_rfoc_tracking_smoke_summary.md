# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 02:57:39`
- Scenario: `rf02_close_fast_pass` - RF02 close fast pass
- Phase: `screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: CV truth with nominal INS mechanization
- Measurement: single radar `rho, theta, phi`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Stress window: `[14.00, 24.00] s`

Design: Let the target pass close to the radar with fast angular motion, without crossing the radar origin.

Hypothesis: Large atan2 curvature and fast angle change may expose a difference between propagated posterior point clouds and freshly sampled CKF points.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 48.1612 | 3.42887 | 3.09541 | 0.950 | 2.224e-15 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 48.1612 | 3.42881 | 3.09568 | 0.950 | 8.450e-08 | 0.000e+00 |
| RF-SUF+PosOC-15D | 10 | 48.4208 | 3.47067 | 2.57624 | 0.975 | 5.457e-08 | 7.908e+01 |
| RF-SUF+GeomOC-15D | 10 | 48.2821 | 3.38186 | 2.72044 | 0.970 | 5.554e-08 | 5.625e+01 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 7.29977 | 1.40066 |
| RF-SUF-only-15D | 7.29941 | 1.40057 |
| RF-SUF+PosOC-15D | 8.79775 | 1.92367 |
| RF-SUF+GeomOC-15D | 7.73635 | 1.65064 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 3.47994 | 3.76538 | 0.911 | 0.902 |
| RF-SUF-only-15D | 3.48061 | 3.76523 | 0.911 | 0.902 |
| RF-SUF+PosOC-15D | 1.86454 | 1.6503 | 0.993 | 1.000 |
| RF-SUF+GeomOC-15D | 2.17135 | 1.90689 | 0.984 | 0.998 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.648e-02 / 7.648e-02 | 9.744e-02 / 9.744e-02 | 1.196e-01 / 1.196e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.649e-02 / 7.649e-02 | 9.744e-02 / 9.744e-02 | 1.196e-01 / 1.196e-01 | 0.503 | 0.000 |
| RF-SUF+PosOC-15D | 7.684e-02 / 7.684e-02 | 1.003e-01 / 1.003e-01 | 1.012e-01 / 1.014e-01 | 0.488 | 0.002 |
| RF-SUF+GeomOC-15D | 7.650e-02 / 7.650e-02 | 1.016e-01 / 1.016e-01 | 1.039e-01 / 1.039e-01 | 0.478 | 0.001 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 2.573e-01 | 0.000e+00 | 5.667e+02 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 2.573e-01 | 0.000e+00 | 5.667e+02 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 2.575e-01 | 0.000e+00 | 5.666e+02 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 2.571e-01 | 0.000e+00 | 5.666e+02 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
