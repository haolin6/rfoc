# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 11:32:00`
- Scenario: `rf10_range_doppler_only` - RF10 SAR-like range+Doppler only / R x2
- Phase: `t04_rscale2_debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with SAR-like range+Doppler only and short outages
- Measurement: single range+Doppler radar `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[18.00, 52.00] s`

- Radar outage windows: `[22 29;42 46] s`

Design: Keep the RF08/RF09 S-turn, outage pressure, nonlinear RF propagation, and radar location, but remove angle measurements so the update is a SAR-like range+Doppler pair rather than rho/theta/phi/rhodot. Phase modifier: scale both range and Doppler noise by 2.

Hypothesis: If the SAR positive case is driven by the range+Doppler measurement-statistics structure rather than direct velocity rank alone, stripping angle channels should create stronger Pzz/Pxz/K response than RF08/RF09. This checks whether RF10 needs a softer measurement update to expose RF point-cloud differences.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 228.234 | 12.2717 | 1.0418 | 1.000 | 4.772e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 199.069 | 10.9493 | 1.04251 | 0.984 | 4.641e-06 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 212.916 | 10.6175 | 0.856952 | 1.000 | 3.988e-06 | 3.000e-18 | 5.606e+00 |
| CKF+VelOC-like-15D | 1 | 227.375 | 11.5749 | 0.908812 | 1.000 | 4.848e-15 | 3.000e-18 | 5.953e+00 |
| RF-SUF+WeakVelOC-15D | 1 | 204.893 | 10.6623 | 0.967612 | 1.000 | 4.425e-06 | 3.000e-18 | 9.156e-01 |
| CKF+WeakVelOC-15D | 1 | 228.893 | 11.9056 | 0.989597 | 1.000 | 4.490e-15 | 3.000e-18 | 9.851e-01 |
| RF-SUF+IndirectOC-15D | 1 | 195.854 | 10.6866 | 0.972939 | 1.000 | 4.394e-06 | 3.000e-18 | 9.630e-01 |
| CKF+IndirectOC-15D | 1 | 217.721 | 11.7986 | 0.982892 | 1.000 | 4.175e-15 | 3.000e-18 | 1.019e+00 |
| RF-SUF+PosOC-15D | 1 | 225.484 | 11.8561 | 0.736554 | 1.000 | 3.635e-06 | 3.487e+03 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 258.592 | 13.1573 | 0.73397 | 1.000 | 3.748e-06 | 3.052e+03 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 1 | 248.299 | 11.0378 | 0.773965 | 1.000 | 3.581e-06 | 4.283e+03 | 6.525e+00 |
| CKF+PaperPVOC-15D | 1 | 279.621 | 12.3489 | 0.790604 | 1.000 | 6.212e-15 | 4.331e+03 | 6.834e+00 |
| RF-SUF+NonPVOC-15D | 1 | 214.669 | 10.8372 | 0.98053 | 1.000 | 4.282e-06 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 241.207 | 12.1906 | 0.992709 | 1.000 | 4.681e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 236.363 | 13.0213 |
| RF-SUF-only-15D | 210.357 | 11.2533 |
| RF-SUF+VelOC-like-15D | 219.18 | 10.7482 |
| CKF+VelOC-like-15D | 236.129 | 12.0521 |
| RF-SUF+WeakVelOC-15D | 211.118 | 10.8338 |
| CKF+WeakVelOC-15D | 233.406 | 12.4939 |
| RF-SUF+IndirectOC-15D | 201.982 | 10.8042 |
| CKF+IndirectOC-15D | 222.553 | 12.3311 |
| RF-SUF+PosOC-15D | 232.794 | 12.2644 |
| RF-SUF+GeomOC-15D | 251.847 | 13.235 |
| RF-SUF+PaperPVOC-15D | 248.189 | 11.0969 |
| CKF+PaperPVOC-15D | 279.443 | 12.8476 |
| RF-SUF+NonPVOC-15D | 218.271 | 11.1635 |
| CKF+NonPVOC-15D | 247.263 | 13.0251 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 1.28972 | 1.63577 | 1.000 | 1.000 |
| RF-SUF-only-15D | 1.21035 | 1.37345 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 1.10747 | 1.21717 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 1.02947 | 1.41553 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 1.19414 | 1.37825 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | 1.17435 | 1.56672 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 1.13836 | 1.3094 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | 1.07284 | 1.44526 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 0.966515 | 1.27687 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 1.10369 | 1.48933 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 1.19774 | 1.40035 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 1.20312 | 1.57303 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 1.28903 | 1.53935 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 1.30826 | 1.73951 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1.137e+00 / 1.137e+00 | 4.552e-02 / 4.552e-02 | 1.757e-01 / 1.757e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 6.789e-01 / 1.181e+00 | 2.484e-01 / 3.790e-02 | 2.098e-01 / 1.672e-01 | 0.443 | -0.254 |
| RF-SUF+VelOC-like-15D | 9.718e-01 / 1.253e+00 | 5.318e-02 / 4.197e-02 | 1.598e-01 / 1.752e-01 | 0.672 | 0.088 |
| CKF+VelOC-like-15D | 1.196e+00 / 1.196e+00 | 4.726e-02 / 4.726e-02 | 1.872e-01 / 1.872e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 7.871e-01 / 1.210e+00 | 2.350e-01 / 3.937e-02 | 2.572e-01 / 1.819e-01 | 0.393 | -0.414 |
| CKF+WeakVelOC-15D | 1.154e+00 / 1.154e+00 | 4.551e-02 / 4.551e-02 | 1.960e-01 / 1.960e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 7.155e-01 / 1.215e+00 | 2.705e-01 / 3.781e-02 | 2.974e-01 / 1.894e-01 | 0.443 | -0.570 |
| CKF+IndirectOC-15D | 1.159e+00 / 1.159e+00 | 4.585e-02 / 4.585e-02 | 1.857e-01 / 1.857e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 7.878e-01 / 1.146e+00 | 9.801e-02 / 4.357e-02 | 1.469e-01 / 1.744e-01 | 0.738 | 0.157 |
| RF-SUF+GeomOC-15D | 6.832e-01 / 1.069e+00 | 3.018e-01 / 4.290e-02 | 3.369e-01 / 1.962e-01 | 0.426 | -0.717 |
| RF-SUF+PaperPVOC-15D | 8.446e-01 / 1.089e+00 | 7.483e-02 / 4.326e-02 | 1.791e-01 / 1.723e-01 | 0.623 | -0.040 |
| CKF+PaperPVOC-15D | 1.068e+00 / 1.068e+00 | 4.999e-02 / 4.999e-02 | 1.757e-01 / 1.757e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 6.541e-01 / 1.164e+00 | 3.133e-01 / 3.669e-02 | 4.345e-01 / 1.988e-01 | 0.426 | -1.185 |
| CKF+NonPVOC-15D | 1.136e+00 / 1.136e+00 | 4.653e-02 / 4.653e-02 | 1.948e-01 / 1.948e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 2.267e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.910e-01 | 1.885e-01 | 2.219e-01 | 2.534e-01 | 2.519e-01 |
| RF-SUF+VelOC-like-15D | 7.824e-02 | 5.501e-02 | 1.193e-01 | 5.305e-02 | 1.553e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 8.725e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.072e-01 | 1.003e-01 | 1.832e-01 | 2.380e-01 | 3.062e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.194e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.234e-01 | 1.208e-01 | 2.150e-01 | 2.761e-01 | 3.858e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.422e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 8.261e-02 | 7.839e-02 | 1.555e-01 | 1.140e-01 | 1.964e-01 |
| RF-SUF+GeomOC-15D | 9.642e-02 | 9.394e-02 | 1.741e-01 | 3.193e-01 | 6.245e-01 |
| RF-SUF+PaperPVOC-15D | 1.189e-01 | 9.031e-02 | 1.152e-01 | 7.394e-02 | 1.727e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.463e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.517e-01 | 1.487e-01 | 2.225e-01 | 3.236e-01 | 6.258e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.742e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 1.748e-03 | 3.906e-01 | 1.768e+04 | 2.560e+00 |
| RF-SUF-only-15D | 2.000 | 1.000 | 1.747e-03 | 3.906e-01 | 1.782e+04 | 2.560e+00 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 1.748e-03 | 3.906e-01 | 1.904e+04 | 2.560e+00 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 1.750e-03 | 3.906e-01 | 1.863e+04 | 2.560e+00 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 1.747e-03 | 3.906e-01 | 1.841e+04 | 2.560e+00 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 1.748e-03 | 3.906e-01 | 1.814e+04 | 2.560e+00 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 1.748e-03 | 3.906e-01 | 1.785e+04 | 2.560e+00 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 1.748e-03 | 3.906e-01 | 1.768e+04 | 2.560e+00 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 1.757e-03 | 3.906e-01 | 1.747e+04 | 2.560e+00 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 1.755e-03 | 3.906e-01 | 1.633e+04 | 2.560e+00 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 1.755e-03 | 3.906e-01 | 1.819e+04 | 2.560e+00 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 1.757e-03 | 3.906e-01 | 1.796e+04 | 2.560e+00 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 1.748e-03 | 3.906e-01 | 1.959e+04 | 2.560e+00 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 1.749e-03 | 3.906e-01 | 1.883e+04 | 2.560e+00 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- `range+Doppler` removes the angle channels and is used here as a SAR-like measurement-statistics probe; it is not yet a full SAR matching-area scene.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
