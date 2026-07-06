# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 11:29:25`
- Scenario: `rf11_switching_range_doppler` - RF11 SAR-like switching range+Doppler
- Phase: `debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with switching SAR-like range+Doppler reference centers
- Measurement: switching range+Doppler reference centers `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Switching range-Doppler station positions: `[0 5200 -4800 2100;0 -3800 4300 6100;0 900 1500 -600]`
- Station switch period: `2` radar updates

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[18.00, 52.00] s`

- Radar outage windows: `[22 29;42 46] s`

Design: Keep the RF10 range+Doppler measurement and RF08/RF09 motion pressure, but switch the effective range-Doppler reference station across several separated matching-area centers at radar updates.

Hypothesis: If RF10 is limited by one fixed line of sight, SAR-like matching-area switching should make the range+Doppler measurement statistics respond more strongly to propagated RF point-cloud shape.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 52.9896 | 3.52335 | 1.5833 | 0.984 | 7.776e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 52.6522 | 3.52374 | 1.58608 | 0.984 | 1.758e-05 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 53.961 | 3.55255 | 1.41512 | 0.984 | 1.528e-05 | 3.000e-18 | 4.185e-01 |
| CKF+VelOC-like-15D | 1 | 54.1799 | 3.55709 | 1.41382 | 0.984 | 6.264e-15 | 3.000e-18 | 4.185e-01 |
| RF-SUF+WeakVelOC-15D | 1 | 52.8081 | 3.51661 | 1.54444 | 0.984 | 1.709e-05 | 3.000e-18 | 6.501e-02 |
| CKF+WeakVelOC-15D | 1 | 53.2177 | 3.52225 | 1.54191 | 0.984 | 7.149e-15 | 3.000e-18 | 6.493e-02 |
| RF-SUF+IndirectOC-15D | 1 | 53.0591 | 3.52003 | 1.53841 | 0.984 | 1.699e-05 | 3.000e-18 | 5.372e-02 |
| CKF+IndirectOC-15D | 1 | 53.1698 | 3.51885 | 1.53741 | 0.984 | 7.328e-15 | 3.000e-18 | 5.365e-02 |
| RF-SUF+PosOC-15D | 1 | 53.6111 | 3.49928 | 1.45185 | 0.984 | 1.278e-05 | 1.893e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 52.8935 | 3.51695 | 1.48096 | 0.984 | 1.737e-05 | 5.488e+01 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 1 | 54.8972 | 3.52273 | 1.29713 | 1.000 | 1.126e-05 | 2.020e+02 | 4.427e-01 |
| CKF+PaperPVOC-15D | 1 | 55.0818 | 3.52456 | 1.29371 | 1.000 | 7.792e-15 | 2.024e+02 | 4.421e-01 |
| RF-SUF+NonPVOC-15D | 1 | 52.8816 | 3.54558 | 1.51007 | 0.984 | 1.804e-05 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 53.0347 | 3.54907 | 1.50948 | 0.984 | 7.204e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 11.3366 | 1.35344 |
| RF-SUF-only-15D | 11.3829 | 1.34944 |
| RF-SUF+VelOC-like-15D | 14.6878 | 1.47805 |
| CKF+VelOC-like-15D | 14.4795 | 1.48014 |
| RF-SUF+WeakVelOC-15D | 12.2642 | 1.36012 |
| CKF+WeakVelOC-15D | 12.0692 | 1.37081 |
| RF-SUF+IndirectOC-15D | 12.0894 | 1.34774 |
| CKF+IndirectOC-15D | 12.0148 | 1.34689 |
| RF-SUF+PosOC-15D | 17.0819 | 1.45894 |
| RF-SUF+GeomOC-15D | 14.0308 | 1.49616 |
| RF-SUF+PaperPVOC-15D | 17.8112 | 1.49077 |
| CKF+PaperPVOC-15D | 17.7548 | 1.48968 |
| RF-SUF+NonPVOC-15D | 11.6009 | 1.46974 |
| CKF+NonPVOC-15D | 11.461 | 1.4751 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.18918 | 2.45799 | 1.000 | 0.920 |
| RF-SUF-only-15D | 2.18293 | 2.45106 | 1.000 | 0.920 |
| RF-SUF+VelOC-like-15D | 2.17365 | 1.46228 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 2.16066 | 1.46664 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 2.17835 | 2.1228 | 1.000 | 0.954 |
| CKF+WeakVelOC-15D | 2.18073 | 2.14411 | 1.000 | 0.953 |
| RF-SUF+IndirectOC-15D | 2.19545 | 2.14418 | 1.000 | 0.954 |
| CKF+IndirectOC-15D | 2.18596 | 2.14357 | 1.000 | 0.958 |
| RF-SUF+PosOC-15D | 1.59432 | 2.44699 | 1.000 | 0.979 |
| RF-SUF+GeomOC-15D | 1.84334 | 2.44319 | 1.000 | 0.973 |
| RF-SUF+PaperPVOC-15D | 1.44598 | 1.4357 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 1.44477 | 1.43702 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 2.2359 | 2.29055 | 1.000 | 0.955 |
| CKF+NonPVOC-15D | 2.22823 | 2.30062 | 1.000 | 0.954 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1.112e-02 / 1.112e-02 | 1.429e-03 / 1.429e-03 | 1.152e-02 / 1.152e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 1.115e-02 / 1.108e-02 | 1.729e-03 / 1.424e-03 | 1.101e-02 / 1.145e-02 | 0.164 | 0.039 |
| RF-SUF+VelOC-like-15D | 1.110e-02 / 1.123e-02 | 1.536e-03 / 1.454e-03 | 1.034e-02 / 1.143e-02 | 0.148 | 0.095 |
| CKF+VelOC-like-15D | 1.124e-02 / 1.124e-02 | 1.458e-03 / 1.458e-03 | 1.128e-02 / 1.128e-02 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 1.110e-02 / 1.110e-02 | 1.676e-03 / 1.429e-03 | 1.049e-02 / 1.137e-02 | 0.148 | 0.077 |
| CKF+WeakVelOC-15D | 1.114e-02 / 1.114e-02 | 1.435e-03 / 1.435e-03 | 1.146e-02 / 1.146e-02 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 1.121e-02 / 1.113e-02 | 1.796e-03 / 1.433e-03 | 1.146e-02 / 1.154e-02 | 0.148 | 0.006 |
| CKF+IndirectOC-15D | 1.115e-02 / 1.115e-02 | 1.436e-03 / 1.436e-03 | 1.150e-02 / 1.150e-02 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 1.021e-02 / 1.022e-02 | 2.011e-03 / 1.601e-03 | 1.189e-02 / 1.167e-02 | 0.197 | -0.019 |
| RF-SUF+GeomOC-15D | 9.902e-03 / 9.870e-03 | 1.711e-03 / 1.432e-03 | 1.088e-02 / 1.088e-02 | 0.148 | -0.000 |
| RF-SUF+PaperPVOC-15D | 1.011e-02 / 1.030e-02 | 1.725e-03 / 1.633e-03 | 1.032e-02 / 1.118e-02 | 0.148 | 0.077 |
| CKF+PaperPVOC-15D | 1.035e-02 / 1.035e-02 | 1.642e-03 / 1.642e-03 | 1.121e-02 / 1.121e-02 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 1.107e-02 / 1.113e-02 | 1.640e-03 / 1.432e-03 | 1.123e-02 / 1.179e-02 | 0.148 | 0.048 |
| CKF+NonPVOC-15D | 1.115e-02 / 1.115e-02 | 1.435e-03 / 1.435e-03 | 1.169e-02 / 1.169e-02 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 7.668e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.830e-01 | 1.715e-01 | 5.424e-04 | 4.990e-04 | 3.711e-03 |
| RF-SUF+VelOC-like-15D | 1.283e-01 | 1.239e-01 | 4.779e-04 | 4.028e-04 | 4.247e-03 |
| CKF+VelOC-like-15D | 0.000e+00 | 6.617e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.597e-01 | 1.567e-01 | 6.872e-04 | 5.988e-04 | 5.639e-03 |
| CKF+WeakVelOC-15D | 0.000e+00 | 7.376e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.475e-01 | 1.344e-01 | 4.077e-04 | 5.069e-04 | 2.442e-03 |
| CKF+IndirectOC-15D | 0.000e+00 | 7.150e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.512e-01 | 1.415e-01 | 4.109e-04 | 6.922e-04 | 3.430e-03 |
| RF-SUF+GeomOC-15D | 1.521e-01 | 1.444e-01 | 3.998e-04 | 4.623e-04 | 3.133e-03 |
| RF-SUF+PaperPVOC-15D | 1.242e-01 | 1.188e-01 | 7.662e-04 | 7.175e-04 | 6.249e-03 |
| CKF+PaperPVOC-15D | 0.000e+00 | 6.249e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.703e-01 | 1.638e-01 | 3.724e-04 | 4.497e-04 | 3.781e-03 |
| CKF+NonPVOC-15D | 0.000e+00 | 7.223e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 4.626e-03 | 1.562e+00 | 3.237e+03 | 6.400e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 4.625e-03 | 1.562e+00 | 3.238e+03 | 6.400e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 4.628e-03 | 1.562e+00 | 3.221e+03 | 6.400e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 4.628e-03 | 1.562e+00 | 3.220e+03 | 6.400e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 4.626e-03 | 1.562e+00 | 3.236e+03 | 6.400e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 4.627e-03 | 1.562e+00 | 3.234e+03 | 6.400e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 4.627e-03 | 1.562e+00 | 3.236e+03 | 6.400e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 4.627e-03 | 1.562e+00 | 3.235e+03 | 6.400e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 4.637e-03 | 1.562e+00 | 3.220e+03 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 4.633e-03 | 1.562e+00 | 3.230e+03 | 6.400e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 4.631e-03 | 1.562e+00 | 3.210e+03 | 6.400e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 4.632e-03 | 1.562e+00 | 3.209e+03 | 6.400e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 4.625e-03 | 1.562e+00 | 3.241e+03 | 6.400e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 4.625e-03 | 1.562e+00 | 3.240e+03 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- Switching `range+Doppler` emulates SAR-like line-of-sight / matching-area changes inside the tracking runner; it is still a controlled proxy rather than the full Beijing SAR scene.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
