# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-06 13:51:01`
- Scenario: `rf13_sar_matching_proxy` - RF13 SAR matching-area landmark schedule proxy
- Phase: `debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with SAR matching-area landmark schedule range+Doppler proxy
- Measurement: SAR matching-area landmark schedule proxy `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Landmark schedule proxy: `252` candidates, `50` preloaded, `14` active unique landmarks.
- Landmark switch fraction: `0.627`; visible preloaded count mean/min/max: `50.0 / 50 / 50`.

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[0.00, 36.00] s`

Design: Replace RF10 fixed range+Doppler with a ground landmark schedule: generate trajectory-near candidate matching areas, preload the most informative subset, and select one active landmark per radar update by range+Doppler information gain.

Hypothesis: If Beijing SAR/INS gains depend on matching-area schedule semantics rather than arbitrary switching, this landmark-driven range+Doppler proxy should produce stronger and more stable RF Pzz/Pxz/K response than RF11.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 101.665 | 5.8974 | 2.10295 | 0.950 | 5.707e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 101.479 | 5.74083 | 2.066 | 0.950 | 3.572e-05 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 100.733 | 5.28169 | 1.68862 | 0.983 | 3.683e-05 | 3.000e-18 | 1.231e+00 |
| CKF+VelOC-like-15D | 1 | 101.07 | 5.26479 | 1.71332 | 0.967 | 5.653e-15 | 3.000e-18 | 1.248e+00 |
| RF-SUF+WeakVelOC-15D | 1 | 100.97 | 5.55178 | 1.90034 | 0.950 | 3.733e-05 | 3.000e-18 | 2.197e-01 |
| CKF+WeakVelOC-15D | 1 | 101.355 | 5.64908 | 1.94344 | 0.950 | 6.835e-15 | 3.000e-18 | 2.231e-01 |
| RF-SUF+IndirectOC-15D | 1 | 100.742 | 5.54608 | 1.89546 | 0.950 | 3.726e-05 | 3.000e-18 | 2.180e-01 |
| CKF+IndirectOC-15D | 1 | 101.369 | 5.6982 | 1.96083 | 0.950 | 7.928e-15 | 3.000e-18 | 2.212e-01 |
| RF-SUF+PosOC-15D | 1 | 100.094 | 5.39386 | 1.57418 | 1.000 | 2.056e-05 | 1.119e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 100.882 | 5.57595 | 1.69904 | 0.983 | 2.552e-05 | 6.173e+01 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 1 | 100.472 | 5.52148 | 1.63997 | 0.950 | 2.545e-05 | 1.256e+02 | 1.462e+00 |
| CKF+PaperPVOC-15D | 1 | 100.993 | 5.61272 | 1.68038 | 0.950 | 7.514e-15 | 1.278e+02 | 1.479e+00 |
| RF-SUF+NonPVOC-15D | 1 | 101.082 | 5.65277 | 1.95641 | 0.950 | 4.892e-05 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 101.526 | 5.82999 | 2.00642 | 0.950 | 6.244e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 101.665 | 5.8974 |
| RF-SUF-only-15D | 101.479 | 5.74083 |
| RF-SUF+VelOC-like-15D | 100.733 | 5.28169 |
| CKF+VelOC-like-15D | 101.07 | 5.26479 |
| RF-SUF+WeakVelOC-15D | 100.97 | 5.55178 |
| CKF+WeakVelOC-15D | 101.355 | 5.64908 |
| RF-SUF+IndirectOC-15D | 100.742 | 5.54608 |
| CKF+IndirectOC-15D | 101.369 | 5.6982 |
| RF-SUF+PosOC-15D | 100.094 | 5.39386 |
| RF-SUF+GeomOC-15D | 100.882 | 5.57595 |
| RF-SUF+PaperPVOC-15D | 100.472 | 5.52148 |
| CKF+PaperPVOC-15D | 100.993 | 5.61272 |
| RF-SUF+NonPVOC-15D | 101.082 | 5.65277 |
| CKF+NonPVOC-15D | 101.526 | 5.82999 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 1.72405 | 2.95377 | 1.000 | 1.000 |
| RF-SUF-only-15D | 1.67694 | 2.74192 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 1.66605 | 1.2543 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 1.54222 | 1.26328 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 1.57484 | 1.88683 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | 1.50831 | 2.00264 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 1.58979 | 1.90051 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | 1.5161 | 2.09421 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 1.4173 | 1.60848 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 1.65789 | 1.97363 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 1.32199 | 1.54876 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 1.32548 | 1.60223 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 1.23893 | 1.60599 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 1.20019 | 1.68824 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.949e-02 / 3.949e-02 | 1.224e-02 / 1.224e-02 | 3.714e-02 / 3.714e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 3.903e-02 / 3.950e-02 | 1.443e-02 / 1.225e-02 | 4.119e-02 / 3.691e-02 | 0.267 | -0.116 |
| RF-SUF+VelOC-like-15D | 3.909e-02 / 4.041e-02 | 1.493e-02 / 1.269e-02 | 4.133e-02 / 3.658e-02 | 0.167 | -0.130 |
| CKF+VelOC-like-15D | 4.011e-02 / 4.011e-02 | 1.242e-02 / 1.242e-02 | 3.730e-02 / 3.730e-02 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 3.876e-02 / 3.983e-02 | 1.444e-02 / 1.245e-02 | 4.024e-02 / 3.646e-02 | 0.200 | -0.104 |
| CKF+WeakVelOC-15D | 3.965e-02 / 3.965e-02 | 1.229e-02 / 1.229e-02 | 3.709e-02 / 3.709e-02 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 3.887e-02 / 4.009e-02 | 1.496e-02 / 1.262e-02 | 4.102e-02 / 3.619e-02 | 0.200 | -0.133 |
| CKF+IndirectOC-15D | 3.967e-02 / 3.967e-02 | 1.228e-02 / 1.228e-02 | 3.701e-02 / 3.701e-02 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 3.840e-02 / 4.122e-02 | 1.538e-02 / 1.356e-02 | 3.609e-02 / 3.408e-02 | 0.233 | -0.059 |
| RF-SUF+GeomOC-15D | 4.020e-02 / 4.099e-02 | 1.636e-02 / 1.292e-02 | 3.983e-02 / 3.586e-02 | 0.200 | -0.111 |
| RF-SUF+PaperPVOC-15D | 3.852e-02 / 4.047e-02 | 1.572e-02 / 1.338e-02 | 4.162e-02 / 3.632e-02 | 0.300 | -0.146 |
| CKF+PaperPVOC-15D | 4.025e-02 / 4.025e-02 | 1.311e-02 / 1.311e-02 | 3.664e-02 / 3.664e-02 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 3.992e-02 / 3.969e-02 | 1.579e-02 / 1.238e-02 | 4.681e-02 / 3.661e-02 | 0.233 | -0.279 |
| CKF+NonPVOC-15D | 3.955e-02 / 3.955e-02 | 1.226e-02 / 1.226e-02 | 3.720e-02 / 3.720e-02 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.228e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 2.411e-01 | 2.239e-01 | 2.998e-03 | 2.725e-03 | 1.058e-02 |
| RF-SUF+VelOC-like-15D | 1.175e-01 | 1.127e-01 | 4.978e-03 | 3.063e-03 | 1.396e-02 |
| CKF+VelOC-like-15D | 0.000e+00 | 5.868e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.490e-01 | 1.402e-01 | 3.533e-03 | 2.684e-03 | 1.175e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 7.447e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.599e-01 | 1.551e-01 | 4.188e-03 | 3.103e-03 | 1.439e-02 |
| CKF+IndirectOC-15D | 0.000e+00 | 7.810e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.333e-01 | 1.206e-01 | 5.098e-03 | 3.081e-03 | 1.273e-02 |
| RF-SUF+GeomOC-15D | 1.246e-01 | 1.170e-01 | 5.607e-03 | 4.404e-03 | 1.240e-02 |
| RF-SUF+PaperPVOC-15D | 2.238e-01 | 2.090e-01 | 4.671e-03 | 3.233e-03 | 1.816e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 9.641e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 3.523e-01 | 2.436e-01 | 4.094e-03 | 3.989e-03 | 1.787e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.030e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 5.013e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 5.013e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 5.032e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 5.026e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 5.029e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 5.028e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 5.031e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 5.029e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 5.049e-02 | 1.562e+00 | 4.258e+02 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 5.044e-02 | 1.562e+00 | 4.258e+02 | 6.400e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 5.034e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 5.033e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 5.018e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 5.019e-02 | 1.562e+00 | 4.259e+02 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- RF13-A emulates SAR matching-area schedule semantics by selecting one ground landmark per update; it is still a proxy because it uses m/s range-rate and fixed R rather than full SAR Hz Doppler and landmark-std equivalent R.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
