# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 02:58:07`
- Scenario: `rf04_maneuver` - RF04 maneuver trajectory
- Phase: `screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with nominal INS mechanization
- Measurement: single radar `rho, theta, phi`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Stress window: `[8.00, 42.00] s`

Design: Replace CV truth with a smooth S-turn acceleration profile while keeping radar rho/theta/phi.

Hypothesis: Maneuver-induced position, velocity, attitude-error, and bias coupling may give RF point inheritance a real outlet.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 42.3085 | 3.61145 | 3.0979 | 0.939 | 2.731e-15 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 42.3085 | 3.6115 | 3.09791 | 0.939 | 7.474e-08 | 0.000e+00 |
| RF-SUF+PosOC-15D | 10 | 44.1621 | 3.90893 | 2.67994 | 0.955 | 4.352e-08 | 2.243e+02 |
| RF-SUF+GeomOC-15D | 10 | 43.0428 | 3.74394 | 2.82964 | 0.945 | 4.654e-08 | 1.037e+02 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 17.9277 | 2.51095 |
| RF-SUF-only-15D | 17.9278 | 2.51097 |
| RF-SUF+PosOC-15D | 21.836 | 3.06438 |
| RF-SUF+GeomOC-15D | 19.653 | 2.83351 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.84058 | 2.826 | 0.970 | 0.977 |
| RF-SUF-only-15D | 2.84058 | 2.82597 | 0.970 | 0.977 |
| RF-SUF+PosOC-15D | 1.71596 | 1.27694 | 0.998 | 0.989 |
| RF-SUF+GeomOC-15D | 2.03122 | 1.55674 | 0.993 | 0.989 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.165e-02 / 7.165e-02 | 1.390e-01 / 1.390e-01 | 8.898e-02 / 8.898e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.164e-02 / 7.164e-02 | 1.390e-01 / 1.390e-01 | 8.898e-02 / 8.898e-02 | 0.506 | -0.000 |
| RF-SUF+PosOC-15D | 7.187e-02 / 7.187e-02 | 1.437e-01 / 1.437e-01 | 7.706e-02 / 7.706e-02 | 0.498 | -0.000 |
| RF-SUF+GeomOC-15D | 7.189e-02 / 7.189e-02 | 1.234e-01 / 1.234e-01 | 8.620e-02 / 8.620e-02 | 0.506 | -0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 5.301e-03 | 0.000e+00 | 2.404e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 5.301e-03 | 0.000e+00 | 2.404e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 5.302e-03 | 0.000e+00 | 2.404e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 5.302e-03 | 0.000e+00 | 2.404e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
