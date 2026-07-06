# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-06 14:27:04`
- Scenario: `rf14_multiframe_oc_info` - RF14-A multi-frame information OC on RF10
- Phase: `screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: RF10 S-turn range+Doppler with multi-frame information OC variants
- Measurement: single range+Doppler radar `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[18.00, 52.00] s`

- Radar outage windows: `[22 29;42 46] s`

Design: Start from RF10 range+Doppler, but add RF-SUF+MultiFrameOC and CKF+MultiFrameOC-like controls whose OC weights use a sliding memory of Fisher information and update energy instead of a single-update H/R/K snapshot.

Hypothesis: If RF10 has a real RF-SUF point-cloud mechanism but the existing OC weights are too local, a conservative multi-frame information OC may turn the RF10 K-statistics clue into a separable RMSE or consistency signal.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 405.339 | 19.295 | 1.25432 | 0.982 | 6.638e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 404.632 | 18.8664 | 1.15247 | 0.984 | 6.752e-06 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 10 | 428.309 | 19.6317 | 0.859785 | 0.995 | 5.926e-06 | 3.000e-18 | 3.028e+00 |
| CKF+VelOC-like-15D | 10 | 404.151 | 19.3247 | 0.925582 | 0.993 | 5.769e-15 | 3.000e-18 | 3.847e+00 |
| RF-SUF+WeakVelOC-15D | 10 | 424.374 | 19.6378 | 1.02477 | 0.987 | 6.647e-06 | 3.000e-18 | 6.092e-01 |
| CKF+WeakVelOC-15D | 10 | 408.589 | 19.4301 | 1.10968 | 0.992 | 7.358e-15 | 3.000e-18 | 6.774e-01 |
| RF-SUF+IndirectOC-15D | 10 | 423.772 | 19.3232 | 1.01414 | 0.987 | 6.935e-06 | 3.000e-18 | 6.024e-01 |
| CKF+IndirectOC-15D | 10 | 410.593 | 19.2256 | 1.09205 | 0.992 | 6.276e-15 | 3.000e-18 | 6.748e-01 |
| RF-SUF+PosOC-15D | 10 | 402.961 | 19.1844 | 0.737593 | 0.997 | 5.395e-06 | 1.892e+03 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 10 | 389.086 | 18.8563 | 0.755855 | 0.995 | 5.249e-06 | 1.127e+03 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 10 | 416.91 | 19.0786 | 0.832342 | 0.997 | 5.595e-06 | 2.164e+03 | 3.566e+00 |
| CKF+PaperPVOC-15D | 10 | 405.548 | 18.8438 | 0.851434 | 0.995 | 8.862e-15 | 2.327e+03 | 4.013e+00 |
| RF-SUF+NonPVOC-15D | 10 | 441.593 | 20.2663 | 1.01978 | 0.989 | 8.217e-06 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 10 | 445.143 | 20.9753 | 1.10224 | 0.992 | 6.112e-15 | 3.000e-18 | 3.000e-18 |
| RF-SUF+MultiFrameOC-15D | 10 | 419.117 | 19.277 | 0.937384 | 0.990 | 6.385e-06 | 3.000e-18 | 1.036e+00 |
| CKF+MultiFrameOC-like-15D | 10 | 412.264 | 19.3569 | 1.01283 | 0.992 | 7.100e-15 | 3.000e-18 | 1.184e+00 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 399.134 | 21.4188 |
| RF-SUF-only-15D | 397.73 | 20.8101 |
| RF-SUF+VelOC-like-15D | 416.076 | 21.3284 |
| CKF+VelOC-like-15D | 391.092 | 20.9232 |
| RF-SUF+WeakVelOC-15D | 418.583 | 21.6948 |
| CKF+WeakVelOC-15D | 400.046 | 21.3158 |
| RF-SUF+IndirectOC-15D | 420.589 | 21.4993 |
| CKF+IndirectOC-15D | 405.205 | 21.263 |
| RF-SUF+PosOC-15D | 383.847 | 20.4777 |
| RF-SUF+GeomOC-15D | 372.653 | 20.4418 |
| RF-SUF+PaperPVOC-15D | 403.427 | 20.7854 |
| CKF+PaperPVOC-15D | 389.962 | 20.4216 |
| RF-SUF+NonPVOC-15D | 437.71 | 22.5871 |
| CKF+NonPVOC-15D | 434.926 | 23.2371 |
| RF-SUF+MultiFrameOC-15D | 416.075 | 21.398 |
| CKF+MultiFrameOC-like-15D | 407.202 | 21.3601 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 14.8472 | 7.34316 | 0.645 | 0.745 |
| RF-SUF-only-15D | 13.0027 | 6.28548 | 0.698 | 0.765 |
| RF-SUF+VelOC-like-15D | 11.0359 | 4.4339 | 0.780 | 0.866 |
| CKF+VelOC-like-15D | 6.54893 | 3.83856 | 0.860 | 0.885 |
| RF-SUF+WeakVelOC-15D | 13.6927 | 5.75798 | 0.713 | 0.772 |
| CKF+WeakVelOC-15D | 11.426 | 5.45964 | 0.762 | 0.838 |
| RF-SUF+IndirectOC-15D | 14.294 | 5.48065 | 0.717 | 0.814 |
| CKF+IndirectOC-15D | 12.5144 | 5.43682 | 0.769 | 0.839 |
| RF-SUF+PosOC-15D | 6.22481 | 4.33807 | 0.831 | 0.857 |
| RF-SUF+GeomOC-15D | 4.77585 | 4.17678 | 0.862 | 0.858 |
| RF-SUF+PaperPVOC-15D | 7.91159 | 4.90696 | 0.778 | 0.840 |
| CKF+PaperPVOC-15D | 6.26495 | 4.37517 | 0.863 | 0.867 |
| RF-SUF+NonPVOC-15D | 14.7285 | 6.55711 | 0.656 | 0.782 |
| CKF+NonPVOC-15D | 16.1102 | 6.49983 | 0.725 | 0.797 |
| RF-SUF+MultiFrameOC-15D | 13.4535 | 5.08413 | 0.757 | 0.825 |
| CKF+MultiFrameOC-like-15D | 10.4098 | 4.68953 | 0.804 | 0.858 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1.291e+00 / 1.291e+00 | 4.517e-02 / 4.517e-02 | 3.119e-01 / 3.119e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 8.613e-01 / 1.402e+00 | 1.177e-01 / 4.459e-02 | 2.589e-01 / 2.930e-01 | 0.566 | 0.116 |
| RF-SUF+VelOC-like-15D | 9.480e-01 / 1.541e+00 | 1.405e-01 / 4.998e-02 | 3.206e-01 / 2.947e-01 | 0.426 | -0.088 |
| CKF+VelOC-like-15D | 1.447e+00 / 1.447e+00 | 5.732e-02 / 5.732e-02 | 3.184e-01 / 3.184e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 9.489e-01 / 1.462e+00 | 1.263e-01 / 4.634e-02 | 3.242e-01 / 3.111e-01 | 0.454 | -0.042 |
| CKF+WeakVelOC-15D | 1.358e+00 / 1.358e+00 | 4.885e-02 / 4.885e-02 | 3.367e-01 / 3.367e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 9.191e-01 / 1.454e+00 | 1.429e-01 / 4.487e-02 | 3.256e-01 / 3.128e-01 | 0.454 | -0.041 |
| CKF+IndirectOC-15D | 1.362e+00 / 1.362e+00 | 4.936e-02 / 4.936e-02 | 3.373e-01 / 3.373e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 9.784e-01 / 1.433e+00 | 1.134e-01 / 5.271e-02 | 2.704e-01 / 2.543e-01 | 0.467 | -0.063 |
| RF-SUF+GeomOC-15D | 9.982e-01 / 1.369e+00 | 8.766e-02 / 5.535e-02 | 2.548e-01 / 2.660e-01 | 0.531 | 0.042 |
| RF-SUF+PaperPVOC-15D | 8.529e-01 / 1.373e+00 | 1.405e-01 / 4.821e-02 | 3.541e-01 / 3.139e-01 | 0.490 | -0.128 |
| CKF+PaperPVOC-15D | 1.319e+00 / 1.319e+00 | 5.412e-02 / 5.412e-02 | 2.849e-01 / 2.849e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 8.682e-01 / 1.481e+00 | 1.712e-01 / 4.587e-02 | 4.116e-01 / 3.263e-01 | 0.434 | -0.261 |
| CKF+NonPVOC-15D | 1.351e+00 / 1.351e+00 | 4.735e-02 / 4.735e-02 | 3.584e-01 / 3.584e-01 | 0.000 | 0.000 |
| RF-SUF+MultiFrameOC-15D | 9.685e-01 / 1.498e+00 | 1.246e-01 / 4.721e-02 | 3.112e-01 / 3.177e-01 | 0.487 | 0.020 |
| CKF+MultiFrameOC-like-15D | 1.397e+00 / 1.397e+00 | 5.172e-02 / 5.172e-02 | 3.436e-01 / 3.436e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 3.261e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 4.011e-01 | 1.900e-01 | 2.231e-01 | 1.269e-01 | 2.819e-01 |
| RF-SUF+VelOC-like-15D | 1.426e-01 | 9.241e-02 | 2.249e-01 | 1.592e-01 | 3.130e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.363e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.313e+00 | 1.153e-01 | 2.027e-01 | 1.376e-01 | 3.216e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.743e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.623e-01 | 1.406e-01 | 2.137e-01 | 1.499e-01 | 2.957e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.931e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 8.234e-01 | 9.025e-02 | 1.786e-01 | 1.307e-01 | 2.491e-01 |
| RF-SUF+GeomOC-15D | 9.901e-02 | 8.701e-02 | 1.550e-01 | 9.887e-02 | 2.397e-01 |
| RF-SUF+PaperPVOC-15D | 1.453e+00 | 1.492e-01 | 2.114e-01 | 1.562e-01 | 3.115e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 2.271e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 2.752e-01 | 1.652e-01 | 2.385e-01 | 1.860e-01 | 4.223e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.257e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+MultiFrameOC-15D | 1.828e-01 | 1.002e-01 | 2.028e-01 | 1.393e-01 | 2.759e-01 |
| CKF+MultiFrameOC-like-15D | 0.000e+00 | 1.679e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 6.917e-03 | 1.562e+00 | 5.499e+03 | 6.400e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 6.941e-03 | 1.562e+00 | 5.454e+03 | 6.400e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 6.949e-03 | 1.562e+00 | 5.755e+03 | 6.400e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 6.938e-03 | 1.562e+00 | 5.662e+03 | 6.400e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 6.943e-03 | 1.562e+00 | 5.489e+03 | 6.400e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 6.927e-03 | 1.562e+00 | 5.513e+03 | 6.400e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 6.946e-03 | 1.562e+00 | 5.448e+03 | 6.400e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 6.934e-03 | 1.562e+00 | 5.414e+03 | 6.400e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 6.988e-03 | 1.562e+00 | 5.788e+03 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 6.968e-03 | 1.562e+00 | 5.414e+03 | 6.400e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 6.951e-03 | 1.562e+00 | 5.840e+03 | 6.400e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 6.939e-03 | 1.562e+00 | 5.836e+03 | 6.400e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 6.944e-03 | 1.562e+00 | 5.786e+03 | 6.400e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 6.923e-03 | 1.562e+00 | 5.681e+03 | 6.400e-01 |
| RF-SUF+MultiFrameOC-15D | 2.000 | 1.000 | 6.951e-03 | 1.562e+00 | 5.431e+03 | 6.400e-01 |
| CKF+MultiFrameOC-like-15D | 2.000 | 1.000 | 6.939e-03 | 1.562e+00 | 5.428e+03 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- RF14-A adds MultiFrameOC variants: OC weights use a sliding memory of Fisher information and update energy, with CKF+MultiFrameOC-like retained as the attribution control.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
