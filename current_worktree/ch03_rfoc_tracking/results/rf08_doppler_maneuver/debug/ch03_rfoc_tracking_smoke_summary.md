# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 10:07:54`
- Scenario: `rf08_doppler_maneuver` - RF08 Doppler maneuver and outage recovery
- Phase: `debug`
- MC runs: `1`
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
| CKF-15D | 1 | 60.5549 | 3.66626 | 3.42625 | 0.951 | 1.702e-15 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 60.554 | 3.66263 | 3.42504 | 0.951 | 7.589e-05 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1 | 60.6722 | 3.5979 | 3.00802 | 1.000 | 2.959e-05 | 6.230e+01 |
| RF-SUF+GeomOC-15D | 1 | 60.5986 | 3.50855 | 2.9728 | 1.000 | 5.451e-05 | 4.054e+01 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 8.95511 | 1.27321 |
| RF-SUF-only-15D | 8.94627 | 1.27239 |
| RF-SUF+PosOC-15D | 9.34251 | 1.56276 |
| RF-SUF+GeomOC-15D | 8.12716 | 1.15627 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 3.56369 | 3.83105 | 0.995 | 0.955 |
| RF-SUF-only-15D | 3.55865 | 3.82693 | 0.995 | 0.953 |
| RF-SUF+PosOC-15D | 1.52318 | 1.92659 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 1.63526 | 1.54019 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 6.576e-02 / 6.576e-02 | 1.125e-01 / 1.125e-01 | 1.002e-01 / 1.002e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 6.571e-02 / 6.576e-02 | 1.124e-01 / 1.124e-01 | 1.002e-01 / 1.002e-01 | 0.492 | -0.000 |
| RF-SUF+PosOC-15D | 6.644e-02 / 6.642e-02 | 1.028e-01 / 1.028e-01 | 9.202e-02 / 9.203e-02 | 0.541 | 0.000 |
| RF-SUF+GeomOC-15D | 6.599e-02 / 6.605e-02 | 1.169e-01 / 1.170e-01 | 8.341e-02 / 8.341e-02 | 0.459 | 0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 1.000 | 3.927e-02 | 1.562e+00 | 7.158e+02 | 6.400e-01 |
| RF-SUF-only-15D | 3.000 | 1.000 | 3.927e-02 | 1.562e+00 | 7.158e+02 | 6.400e-01 |
| RF-SUF+PosOC-15D | 3.000 | 1.000 | 3.915e-02 | 1.562e+00 | 7.157e+02 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 3.000 | 1.000 | 3.920e-02 | 1.562e+00 | 7.157e+02 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi/rhodot` measurements.
- Doppler/range-rate gives the measurement model one direct radial-velocity channel; velocity OC weights are therefore enabled in GeomOC.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
