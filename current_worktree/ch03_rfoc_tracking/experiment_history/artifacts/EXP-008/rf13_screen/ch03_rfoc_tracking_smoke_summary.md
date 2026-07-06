# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-06 13:53:18`
- Scenario: `rf13_sar_matching_proxy` - RF13 SAR matching-area landmark schedule proxy
- Phase: `screen`
- MC runs: `10`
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
| CKF-15D | 10 | 88.8917 | 6.63006 | 2.00943 | 0.952 | 8.249e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 88.892 | 6.5876 | 1.98954 | 0.957 | 3.730e-05 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 10 | 88.6793 | 6.6192 | 1.64842 | 0.975 | 3.848e-05 | 3.000e-18 | 1.279e+00 |
| CKF+VelOC-like-15D | 10 | 88.7041 | 6.61953 | 1.65499 | 0.973 | 8.144e-15 | 3.000e-18 | 1.303e+00 |
| RF-SUF+WeakVelOC-15D | 10 | 88.7807 | 6.59577 | 1.83717 | 0.963 | 3.831e-05 | 3.000e-18 | 2.282e-01 |
| CKF+WeakVelOC-15D | 10 | 88.834 | 6.61584 | 1.85234 | 0.963 | 9.229e-15 | 3.000e-18 | 2.330e-01 |
| RF-SUF+IndirectOC-15D | 10 | 88.7858 | 6.61499 | 1.84722 | 0.965 | 3.842e-05 | 3.000e-18 | 2.395e-01 |
| CKF+IndirectOC-15D | 10 | 88.862 | 6.6462 | 1.86602 | 0.965 | 9.191e-15 | 3.000e-18 | 2.446e-01 |
| RF-SUF+PosOC-15D | 10 | 88.957 | 6.75383 | 1.56947 | 0.982 | 2.298e-05 | 1.172e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 10 | 88.6461 | 6.64397 | 1.6671 | 0.973 | 2.797e-05 | 6.599e+01 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 10 | 88.8768 | 6.58681 | 1.57999 | 0.977 | 2.678e-05 | 1.367e+02 | 1.491e+00 |
| CKF+PaperPVOC-15D | 10 | 88.9723 | 6.60751 | 1.58778 | 0.977 | 8.001e-15 | 1.390e+02 | 1.507e+00 |
| RF-SUF+NonPVOC-15D | 10 | 88.8244 | 6.60753 | 1.89311 | 0.958 | 5.120e-05 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 10 | 88.9075 | 6.64424 | 1.91606 | 0.957 | 9.727e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 88.8917 | 6.63006 |
| RF-SUF-only-15D | 88.892 | 6.5876 |
| RF-SUF+VelOC-like-15D | 88.6793 | 6.6192 |
| CKF+VelOC-like-15D | 88.7041 | 6.61953 |
| RF-SUF+WeakVelOC-15D | 88.7807 | 6.59577 |
| CKF+WeakVelOC-15D | 88.834 | 6.61584 |
| RF-SUF+IndirectOC-15D | 88.7858 | 6.61499 |
| CKF+IndirectOC-15D | 88.862 | 6.6462 |
| RF-SUF+PosOC-15D | 88.957 | 6.75383 |
| RF-SUF+GeomOC-15D | 88.6461 | 6.64397 |
| RF-SUF+PaperPVOC-15D | 88.8768 | 6.58681 |
| CKF+PaperPVOC-15D | 88.9723 | 6.60751 |
| RF-SUF+NonPVOC-15D | 88.8244 | 6.60753 |
| CKF+NonPVOC-15D | 88.9075 | 6.64424 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.8437 | 3.13309 | 0.937 | 0.950 |
| RF-SUF-only-15D | 2.83472 | 3.04938 | 0.943 | 0.958 |
| RF-SUF+VelOC-like-15D | 2.37434 | 1.6901 | 0.970 | 0.987 |
| CKF+VelOC-like-15D | 2.35023 | 1.69952 | 0.970 | 0.988 |
| RF-SUF+WeakVelOC-15D | 2.5777 | 2.16921 | 0.955 | 0.977 |
| CKF+WeakVelOC-15D | 2.55823 | 2.21895 | 0.955 | 0.978 |
| RF-SUF+IndirectOC-15D | 2.58717 | 2.21423 | 0.954 | 0.977 |
| CKF+IndirectOC-15D | 2.56483 | 2.28197 | 0.954 | 0.977 |
| RF-SUF+PosOC-15D | 1.92757 | 2.0869 | 0.990 | 0.975 |
| RF-SUF+GeomOC-15D | 2.1673 | 2.19293 | 0.985 | 0.980 |
| RF-SUF+PaperPVOC-15D | 1.6853 | 1.88493 | 0.993 | 0.991 |
| CKF+PaperPVOC-15D | 1.67407 | 1.89587 | 0.993 | 0.991 |
| RF-SUF+NonPVOC-15D | 2.65817 | 2.32374 | 0.955 | 0.979 |
| CKF+NonPVOC-15D | 2.64221 | 2.37027 | 0.954 | 0.979 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.880e-02 / 3.880e-02 | 1.288e-02 / 1.288e-02 | 4.485e-02 / 4.485e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 3.736e-02 / 3.882e-02 | 1.460e-02 / 1.296e-02 | 4.783e-02 / 4.504e-02 | 0.225 | -0.062 |
| RF-SUF+VelOC-like-15D | 3.812e-02 / 3.975e-02 | 1.553e-02 / 1.330e-02 | 4.879e-02 / 4.396e-02 | 0.170 | -0.110 |
| CKF+VelOC-like-15D | 3.970e-02 / 3.970e-02 | 1.316e-02 / 1.316e-02 | 4.406e-02 / 4.406e-02 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 3.757e-02 / 3.909e-02 | 1.506e-02 / 1.312e-02 | 4.976e-02 / 4.463e-02 | 0.185 | -0.115 |
| CKF+WeakVelOC-15D | 3.905e-02 / 3.905e-02 | 1.295e-02 / 1.295e-02 | 4.461e-02 / 4.461e-02 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 3.776e-02 / 3.911e-02 | 1.557e-02 / 1.309e-02 | 5.085e-02 / 4.470e-02 | 0.173 | -0.138 |
| CKF+IndirectOC-15D | 3.905e-02 / 3.905e-02 | 1.294e-02 / 1.294e-02 | 4.466e-02 / 4.466e-02 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 3.760e-02 / 4.040e-02 | 1.618e-02 / 1.405e-02 | 3.965e-02 / 3.694e-02 | 0.198 | -0.073 |
| RF-SUF+GeomOC-15D | 3.861e-02 / 4.090e-02 | 1.638e-02 / 1.372e-02 | 4.384e-02 / 4.022e-02 | 0.185 | -0.090 |
| RF-SUF+PaperPVOC-15D | 3.773e-02 / 3.938e-02 | 1.612e-02 / 1.388e-02 | 4.613e-02 / 4.091e-02 | 0.258 | -0.128 |
| CKF+PaperPVOC-15D | 3.942e-02 / 3.942e-02 | 1.379e-02 / 1.379e-02 | 4.084e-02 / 4.084e-02 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 3.849e-02 / 3.893e-02 | 1.619e-02 / 1.307e-02 | 5.492e-02 / 4.495e-02 | 0.187 | -0.222 |
| CKF+NonPVOC-15D | 3.886e-02 / 3.886e-02 | 1.290e-02 / 1.290e-02 | 4.494e-02 / 4.494e-02 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.187e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 5.502e-01 | 2.192e-01 | 3.098e-03 | 2.434e-03 | 1.173e-02 |
| RF-SUF+VelOC-like-15D | 3.931e-01 | 1.188e-01 | 5.011e-03 | 3.203e-03 | 1.530e-02 |
| CKF+VelOC-like-15D | 0.000e+00 | 6.261e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 4.312e-01 | 1.486e-01 | 4.017e-03 | 2.774e-03 | 1.459e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 7.716e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 4.325e-01 | 1.554e-01 | 4.214e-03 | 3.335e-03 | 1.569e-02 |
| CKF+IndirectOC-15D | 0.000e+00 | 8.118e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 5.523e-01 | 1.176e-01 | 5.052e-03 | 3.511e-03 | 1.370e-02 |
| RF-SUF+GeomOC-15D | 3.956e-01 | 1.222e-01 | 5.411e-03 | 3.873e-03 | 1.402e-02 |
| RF-SUF+PaperPVOC-15D | 4.779e-01 | 2.018e-01 | 4.396e-03 | 3.206e-03 | 1.729e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.042e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 5.279e-01 | 2.424e-01 | 4.426e-03 | 3.920e-03 | 1.967e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 9.717e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 5.092e-02 | 1.562e+00 | 4.257e+02 | 6.400e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 5.092e-02 | 1.562e+00 | 4.257e+02 | 6.400e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 5.100e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 5.099e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 5.098e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 5.098e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 5.100e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 5.099e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 5.107e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 5.103e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 5.094e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 5.094e-02 | 1.562e+00 | 4.256e+02 | 6.400e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 5.090e-02 | 1.562e+00 | 4.257e+02 | 6.400e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 5.089e-02 | 1.562e+00 | 4.257e+02 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- RF13-A emulates SAR matching-area schedule semantics by selecting one ground landmark per update; it is still a proxy because it uses m/s range-rate and fixed R rather than full SAR Hz Doppler and landmark-std equivalent R.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
