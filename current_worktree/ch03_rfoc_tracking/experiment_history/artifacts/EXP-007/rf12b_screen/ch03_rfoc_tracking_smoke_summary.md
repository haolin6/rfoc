# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 11:55:06`
- Scenario: `rf12b_tight_positive_kernel` - RF12-b tight positive range+Doppler kernel
- Phase: `screen`
- MC runs: `10`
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
| CKF-15D | 10 | 329.607 | 17.425 | 1.24305 | 0.986 | 8.121e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 329.888 | 17.4236 | 1.16596 | 1.000 | 1.614e-06 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 10 | 329.961 | 17.3899 | 1.03209 | 1.000 | 1.144e-06 | 3.000e-18 | 2.208e+00 |
| CKF+VelOC-like-15D | 10 | 329.746 | 17.3883 | 1.11731 | 1.000 | 6.559e-15 | 3.000e-18 | 2.581e+00 |
| RF-SUF+WeakVelOC-15D | 10 | 329.817 | 17.4129 | 1.12447 | 1.000 | 1.498e-06 | 3.000e-18 | 4.738e-01 |
| CKF+WeakVelOC-15D | 10 | 329.576 | 17.4098 | 1.20873 | 0.986 | 5.182e-15 | 3.000e-18 | 5.404e-01 |
| RF-SUF+IndirectOC-15D | 10 | 329.931 | 17.4033 | 1.11757 | 1.000 | 1.427e-06 | 3.000e-18 | 4.556e-01 |
| CKF+IndirectOC-15D | 10 | 329.584 | 17.4062 | 1.19578 | 0.986 | 4.942e-15 | 3.000e-18 | 5.176e-01 |
| RF-SUF+PosOC-15D | 10 | 330.425 | 17.4498 | 0.892583 | 1.000 | 1.009e-06 | 4.876e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 10 | 330.544 | 17.4437 | 0.918967 | 1.000 | 1.022e-06 | 3.876e+02 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 10 | 330.654 | 17.3614 | 0.939545 | 1.000 | 1.208e-06 | 5.608e+02 | 2.084e+00 |
| CKF+PaperPVOC-15D | 10 | 330.542 | 17.3637 | 0.974132 | 1.000 | 5.665e-15 | 5.985e+02 | 2.312e+00 |
| RF-SUF+NonPVOC-15D | 10 | 330.021 | 17.436 | 1.14542 | 1.000 | 1.663e-06 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 10 | 329.612 | 17.4252 | 1.24291 | 0.986 | 4.864e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 329.607 | 17.425 |
| RF-SUF-only-15D | 329.888 | 17.4236 |
| RF-SUF+VelOC-like-15D | 329.961 | 17.3899 |
| CKF+VelOC-like-15D | 329.746 | 17.3883 |
| RF-SUF+WeakVelOC-15D | 329.817 | 17.4129 |
| CKF+WeakVelOC-15D | 329.576 | 17.4098 |
| RF-SUF+IndirectOC-15D | 329.931 | 17.4033 |
| CKF+IndirectOC-15D | 329.584 | 17.4062 |
| RF-SUF+PosOC-15D | 330.425 | 17.4498 |
| RF-SUF+GeomOC-15D | 330.544 | 17.4437 |
| RF-SUF+PaperPVOC-15D | 330.654 | 17.3614 |
| CKF+PaperPVOC-15D | 330.542 | 17.3637 |
| RF-SUF+NonPVOC-15D | 330.021 | 17.436 |
| CKF+NonPVOC-15D | 329.612 | 17.4252 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.84489 | 4.12489 | 0.992 | 0.868 |
| RF-SUF-only-15D | 2.87346 | 4.12874 | 0.993 | 0.866 |
| RF-SUF+VelOC-like-15D | 2.82562 | 3.7625 | 0.993 | 0.879 |
| CKF+VelOC-like-15D | 2.80876 | 3.74386 | 0.993 | 0.879 |
| RF-SUF+WeakVelOC-15D | 2.85826 | 4.01585 | 0.993 | 0.877 |
| CKF+WeakVelOC-15D | 2.83417 | 4.00028 | 0.993 | 0.879 |
| RF-SUF+IndirectOC-15D | 2.8572 | 3.98291 | 0.993 | 0.879 |
| CKF+IndirectOC-15D | 2.82962 | 3.97932 | 0.993 | 0.879 |
| RF-SUF+PosOC-15D | 2.75723 | 3.81027 | 0.993 | 0.879 |
| RF-SUF+GeomOC-15D | 2.7694 | 3.83198 | 0.993 | 0.879 |
| RF-SUF+PaperPVOC-15D | 2.78284 | 3.88166 | 0.993 | 0.879 |
| CKF+PaperPVOC-15D | 2.76414 | 3.87226 | 0.993 | 0.879 |
| RF-SUF+NonPVOC-15D | 2.87452 | 4.14449 | 0.993 | 0.866 |
| CKF+NonPVOC-15D | 2.84485 | 4.12431 | 0.992 | 0.868 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 6.758e-01 / 6.758e-01 | 9.313e-02 / 9.313e-02 | 3.878e-01 / 3.878e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 6.838e-01 / 6.874e-01 | 9.296e-02 / 9.540e-02 | 3.286e-01 / 3.647e-01 | 0.429 | 0.099 |
| RF-SUF+VelOC-like-15D | 6.929e-01 / 7.013e-01 | 9.391e-02 / 9.742e-02 | 2.797e-01 / 3.132e-01 | 0.457 | 0.107 |
| CKF+VelOC-like-15D | 6.853e-01 / 6.853e-01 | 9.444e-02 / 9.444e-02 | 3.445e-01 / 3.445e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 6.854e-01 / 6.909e-01 | 9.287e-02 / 9.549e-02 | 3.208e-01 / 3.501e-01 | 0.429 | 0.084 |
| CKF+WeakVelOC-15D | 6.783e-01 / 6.783e-01 | 9.339e-02 / 9.339e-02 | 3.763e-01 / 3.763e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 6.855e-01 / 6.926e-01 | 9.252e-02 / 9.555e-02 | 3.061e-01 / 3.414e-01 | 0.443 | 0.103 |
| CKF+IndirectOC-15D | 6.792e-01 / 6.792e-01 | 9.342e-02 / 9.342e-02 | 3.699e-01 / 3.699e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 6.637e-01 / 6.671e-01 | 9.569e-02 / 9.811e-02 | 2.210e-01 / 2.443e-01 | 0.500 | 0.095 |
| RF-SUF+GeomOC-15D | 6.770e-01 / 6.791e-01 | 9.601e-02 / 9.803e-02 | 2.340e-01 / 2.597e-01 | 0.500 | 0.099 |
| RF-SUF+PaperPVOC-15D | 6.579e-01 / 6.615e-01 | 9.745e-02 / 1.003e-01 | 2.429e-01 / 2.696e-01 | 0.457 | 0.099 |
| CKF+PaperPVOC-15D | 6.514e-01 / 6.514e-01 | 9.802e-02 / 9.802e-02 | 2.767e-01 / 2.767e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 6.827e-01 / 6.885e-01 | 9.242e-02 / 9.549e-02 | 3.212e-01 / 3.586e-01 | 0.457 | 0.104 |
| CKF+NonPVOC-15D | 6.758e-01 / 6.758e-01 | 9.313e-02 / 9.313e-02 | 3.880e-01 / 3.880e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.511e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.321e+01 | 4.291e-02 | 8.721e-03 | 7.590e-03 | 6.932e-02 |
| RF-SUF+VelOC-like-15D | 1.323e+01 | 3.011e-02 | 1.074e-02 | 9.174e-03 | 7.783e-02 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.006e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.324e+01 | 3.881e-02 | 9.523e-03 | 7.794e-03 | 7.507e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.140e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.376e+01 | 3.557e-02 | 1.009e-02 | 8.281e-03 | 7.651e-02 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.150e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.323e+01 | 2.353e-02 | 8.734e-03 | 8.064e-03 | 5.851e-02 |
| RF-SUF+GeomOC-15D | 1.332e+01 | 2.269e-02 | 8.078e-03 | 7.213e-03 | 5.355e-02 |
| RF-SUF+PaperPVOC-15D | 1.342e+01 | 3.318e-02 | 8.158e-03 | 8.077e-03 | 6.068e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.280e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.854e+01 | 4.621e-02 | 9.550e-03 | 8.163e-03 | 7.767e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.390e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 1.427e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 1.427e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 1.428e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 1.429e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 1.427e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 1.428e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 1.428e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 1.428e-02 | 1.562e+00 | 5.106e+02 | 6.400e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 1.423e-02 | 1.562e+00 | 5.108e+02 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 1.423e-02 | 1.562e+00 | 5.108e+02 | 6.400e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 1.428e-02 | 1.562e+00 | 5.106e+02 | 6.400e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 1.428e-02 | 1.562e+00 | 5.106e+02 | 6.400e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 1.427e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 1.427e-02 | 1.562e+00 | 5.105e+02 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- `range+Doppler` removes the angle channels and is used here as a SAR-like measurement-statistics probe; it is not yet a full SAR matching-area scene.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
