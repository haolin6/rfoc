# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 10:08:46`
- Scenario: `rf08_doppler_maneuver` - RF08 Doppler maneuver and outage recovery
- Phase: `screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with single-radar rho/theta/phi/rhodot and short outages
- Measurement: single radar `rho/theta/phi/rhodot`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Stress window: `[18.00, 52.00] s`

- Radar outage windows: `[22 29;42 46] s`

Design: Add a single-radar range-rate channel to rho/theta/phi, use an S-turn maneuver, and include short radar outages to test whether direct radial-velocity information activates RF point inheritance.

Hypothesis: Doppler adds a direct velocity projection and couples position with velocity; during maneuver and outage recovery, RF-SUF may preserve useful posterior-cloud structure that CKF resampling discards.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 40.3836 | 3.56586 | 3.87181 | 0.952 | 2.939e-15 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 40.3901 | 3.56796 | 3.87071 | 0.952 | 8.360e-05 | 0.000e+00 |
| RF-SUF+PosOC-15D | 10 | 40.8003 | 3.6772 | 3.43393 | 0.980 | 3.422e-05 | 6.172e+01 |
| RF-SUF+GeomOC-15D | 10 | 40.6214 | 3.63471 | 3.42756 | 0.975 | 5.966e-05 | 3.988e+01 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 8.18041 | 0.938569 |
| RF-SUF-only-15D | 8.20914 | 0.94729 |
| RF-SUF+PosOC-15D | 10.1244 | 1.14329 |
| RF-SUF+GeomOC-15D | 9.10155 | 1.0196 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 3.33709 | 3.08416 | 0.962 | 0.962 |
| RF-SUF-only-15D | 3.33518 | 3.08823 | 0.962 | 0.962 |
| RF-SUF+PosOC-15D | 1.79518 | 2.02012 | 0.997 | 0.995 |
| RF-SUF+GeomOC-15D | 1.95285 | 1.7808 | 0.995 | 0.997 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.252e-02 / 7.252e-02 | 1.181e-01 / 1.181e-01 | 9.347e-02 / 9.347e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.252e-02 / 7.255e-02 | 1.182e-01 / 1.182e-01 | 9.336e-02 / 9.335e-02 | 0.484 | -0.000 |
| RF-SUF+PosOC-15D | 7.238e-02 / 7.237e-02 | 1.082e-01 / 1.082e-01 | 8.772e-02 / 8.772e-02 | 0.505 | 0.000 |
| RF-SUF+GeomOC-15D | 7.292e-02 / 7.295e-02 | 1.222e-01 / 1.222e-01 | 7.887e-02 / 7.887e-02 | 0.498 | -0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 1.000 | 3.936e-02 | 1.562e+00 | 7.159e+02 | 6.400e-01 |
| RF-SUF-only-15D | 3.000 | 1.000 | 3.936e-02 | 1.562e+00 | 7.159e+02 | 6.400e-01 |
| RF-SUF+PosOC-15D | 3.000 | 1.000 | 3.932e-02 | 1.562e+00 | 7.159e+02 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 3.000 | 1.000 | 3.934e-02 | 1.562e+00 | 7.158e+02 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi/rhodot` measurements.
- Doppler/range-rate gives the measurement model one direct radial-velocity channel; velocity OC weights are therefore enabled in GeomOC.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
