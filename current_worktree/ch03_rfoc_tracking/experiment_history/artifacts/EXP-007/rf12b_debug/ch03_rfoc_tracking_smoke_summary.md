# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 11:54:13`
- Scenario: `rf12b_tight_positive_kernel` - RF12-b tight positive range+Doppler kernel
- Phase: `debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: RF10 tight positive approach kernel with SAR-like range+Doppler only
- Measurement: single range+Doppler radar `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[0.00, 6.00] s`

Design: Start from the RF10 trajectory state at t=12.0 s and keep the same S-turn acceleration phase, so the shortened run keeps only the core positive approach geometry around range 2000 m to 1500 m.

Hypothesis: If RF12 failed because the local-positive window still included negative-response edges, this tighter kernel should increase RF-SUF-only K_better_fraction.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 153.103 | 6.47926 | 0.269227 | 1.000 | 2.799e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 151.779 | 6.49091 | 0.271712 | 1.000 | 8.050e-07 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 152.617 | 6.42539 | 0.260782 | 1.000 | 7.190e-07 | 3.000e-18 | 2.284e+00 |
| CKF+VelOC-like-15D | 1 | 153.681 | 6.43099 | 0.261655 | 1.000 | 3.279e-15 | 3.000e-18 | 2.571e+00 |
| RF-SUF+WeakVelOC-15D | 1 | 152.17 | 6.46993 | 0.268726 | 1.000 | 7.762e-07 | 3.000e-18 | 4.958e-01 |
| CKF+WeakVelOC-15D | 1 | 153.305 | 6.46523 | 0.26716 | 1.000 | 4.499e-15 | 3.000e-18 | 5.413e-01 |
| RF-SUF+IndirectOC-15D | 1 | 152.238 | 6.44725 | 0.266137 | 1.000 | 7.644e-07 | 3.000e-18 | 4.676e-01 |
| CKF+IndirectOC-15D | 1 | 153.364 | 6.44568 | 0.26523 | 1.000 | 4.942e-15 | 3.000e-18 | 5.101e-01 |
| RF-SUF+PosOC-15D | 1 | 152 | 6.37956 | 0.235559 | 1.000 | 6.880e-07 | 4.764e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 152.053 | 6.39527 | 0.239943 | 1.000 | 6.926e-07 | 3.521e+02 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 1 | 151.402 | 6.47938 | 0.250287 | 1.000 | 7.439e-07 | 5.390e+02 | 2.164e+00 |
| CKF+PaperPVOC-15D | 1 | 152.301 | 6.47674 | 0.246912 | 1.000 | 3.015e-15 | 6.158e+02 | 2.378e+00 |
| RF-SUF+NonPVOC-15D | 1 | 151.837 | 6.49009 | 0.271826 | 1.000 | 8.054e-07 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 153.103 | 6.47898 | 0.269218 | 1.000 | 3.104e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 153.103 | 6.47926 |
| RF-SUF-only-15D | 151.779 | 6.49091 |
| RF-SUF+VelOC-like-15D | 152.617 | 6.42539 |
| CKF+VelOC-like-15D | 153.681 | 6.43099 |
| RF-SUF+WeakVelOC-15D | 152.17 | 6.46993 |
| CKF+WeakVelOC-15D | 153.305 | 6.46523 |
| RF-SUF+IndirectOC-15D | 152.238 | 6.44725 |
| CKF+IndirectOC-15D | 153.364 | 6.44568 |
| RF-SUF+PosOC-15D | 152 | 6.37956 |
| RF-SUF+GeomOC-15D | 152.053 | 6.39527 |
| RF-SUF+PaperPVOC-15D | 151.402 | 6.47938 |
| CKF+PaperPVOC-15D | 152.301 | 6.47674 |
| RF-SUF+NonPVOC-15D | 151.837 | 6.49009 |
| CKF+NonPVOC-15D | 153.103 | 6.47898 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 1.00552 | 0.47786 | 1.000 | 1.000 |
| RF-SUF-only-15D | 1.0516 | 0.477096 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 1.04685 | 0.420613 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 1.0013 | 0.423429 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 1.05004 | 0.455228 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | 1.00475 | 0.457829 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 1.0468 | 0.444332 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | 1.00276 | 0.447346 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 0.905282 | 0.411659 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 0.961736 | 0.416585 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 0.958157 | 0.457994 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 0.914197 | 0.459246 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 1.05131 | 0.47656 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 1.00549 | 0.477628 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.022e-01 / 7.022e-01 | 1.485e-01 / 1.485e-01 | 3.863e-01 / 3.863e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.167e-01 / 7.160e-01 | 1.526e-01 / 1.577e-01 | 3.091e-01 / 3.666e-01 | 0.714 | 0.157 |
| RF-SUF+VelOC-like-15D | 7.218e-01 / 7.209e-01 | 1.507e-01 / 1.544e-01 | 2.640e-01 / 3.147e-01 | 0.714 | 0.161 |
| CKF+VelOC-like-15D | 7.074e-01 / 7.074e-01 | 1.471e-01 / 1.471e-01 | 3.278e-01 / 3.278e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 7.185e-01 / 7.157e-01 | 1.523e-01 / 1.558e-01 | 3.023e-01 / 3.544e-01 | 0.714 | 0.147 |
| CKF+WeakVelOC-15D | 7.035e-01 / 7.035e-01 | 1.480e-01 / 1.480e-01 | 3.703e-01 / 3.703e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 7.192e-01 / 7.164e-01 | 1.518e-01 / 1.552e-01 | 2.960e-01 / 3.474e-01 | 0.714 | 0.148 |
| CKF+IndirectOC-15D | 7.042e-01 / 7.042e-01 | 1.476e-01 / 1.476e-01 | 3.622e-01 / 3.622e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 6.856e-01 / 6.771e-01 | 1.456e-01 / 1.451e-01 | 2.094e-01 / 2.351e-01 | 1.000 | 0.109 |
| RF-SUF+GeomOC-15D | 7.037e-01 / 7.002e-01 | 1.480e-01 / 1.511e-01 | 2.000e-01 / 2.457e-01 | 0.714 | 0.186 |
| RF-SUF+PaperPVOC-15D | 6.765e-01 / 6.758e-01 | 1.500e-01 / 1.546e-01 | 2.279e-01 / 2.657e-01 | 0.714 | 0.142 |
| CKF+PaperPVOC-15D | 6.645e-01 / 6.645e-01 | 1.480e-01 / 1.480e-01 | 2.657e-01 / 2.657e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 7.169e-01 / 7.153e-01 | 1.528e-01 / 1.573e-01 | 3.121e-01 / 3.678e-01 | 0.714 | 0.151 |
| CKF+NonPVOC-15D | 7.022e-01 / 7.022e-01 | 1.485e-01 / 1.485e-01 | 3.863e-01 / 3.863e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.721e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 8.161e-02 | 4.846e-02 | 9.199e-03 | 1.195e-02 | 7.126e-02 |
| RF-SUF+VelOC-like-15D | 5.397e-02 | 3.014e-02 | 9.061e-03 | 1.113e-02 | 6.681e-02 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.122e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 7.427e-02 | 3.797e-02 | 8.425e-03 | 1.051e-02 | 6.398e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.041e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 6.362e-02 | 3.601e-02 | 8.427e-03 | 1.047e-02 | 6.368e-02 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.037e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 7.320e-02 | 1.573e-02 | 5.998e-03 | 5.946e-03 | 3.113e-02 |
| RF-SUF+GeomOC-15D | 4.865e-02 | 2.438e-02 | 8.197e-03 | 1.035e-02 | 5.806e-02 |
| RF-SUF+PaperPVOC-15D | 5.844e-02 | 3.768e-02 | 8.757e-03 | 1.131e-02 | 5.951e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.127e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 6.839e-02 | 4.799e-02 | 8.830e-03 | 1.133e-02 | 6.822e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 8.938e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 1.494e-02 | 1.562e+00 | 4.943e+02 | 6.400e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 1.494e-02 | 1.562e+00 | 4.943e+02 | 6.400e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 1.499e-02 | 1.562e+00 | 4.941e+02 | 6.400e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 1.498e-02 | 1.562e+00 | 4.941e+02 | 6.400e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 1.495e-02 | 1.562e+00 | 4.942e+02 | 6.400e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 1.495e-02 | 1.562e+00 | 4.942e+02 | 6.400e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 1.496e-02 | 1.562e+00 | 4.942e+02 | 6.400e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 1.496e-02 | 1.562e+00 | 4.942e+02 | 6.400e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 1.500e-02 | 1.562e+00 | 4.941e+02 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 1.500e-02 | 1.562e+00 | 4.941e+02 | 6.400e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 1.493e-02 | 1.562e+00 | 4.943e+02 | 6.400e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 1.493e-02 | 1.562e+00 | 4.943e+02 | 6.400e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 1.494e-02 | 1.562e+00 | 4.943e+02 | 6.400e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 1.494e-02 | 1.562e+00 | 4.943e+02 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- `range+Doppler` removes the angle channels and is used here as a SAR-like measurement-statistics probe; it is not yet a full SAR matching-area scene.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
