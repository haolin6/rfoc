# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 02:58:56`
- Scenario: `rf09_multi_rhodot_projection` - RF09 multi-view rhodot projection
- Phase: `t05_postprop_ref_screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with primary rho/theta/phi plus three rhodot projections
- Measurement: primary radar plus multi-view rhodot stations `rho/theta/phi+3rhodot`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Postprop reference samples: `256` antithetic pairs, covariance matching `1`

- Rangedot station positions: `[0 6500 -4500;0 -3500 4200;0 1200 1800]`

- Stress window: `[18.00, 52.00] s`

- Radar outage windows: `[22 29;42 46] s`

Design: Keep the RF08 S-turn and outage pressure, but replace the single radial-velocity channel with three rhodot projections from separated virtual stations while keeping one primary rho/theta/phi radar.

Hypothesis: If RF activation requires a stronger velocity measurement subspace, multi-view rhodot should lift the velocity Fisher rank beyond the RF08 single-projection case and may create a measurable RF reference advantage.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 58.1833 | 2.53923 | 5.88386 | 0.962 | 8.428e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 58.1836 | 2.5388 | 5.88339 | 0.962 | 3.307e-05 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 10 | 58.2554 | 2.61138 | 5.41691 | 0.969 | 3.436e-05 | 3.000e-18 | 7.853e-01 |
| CKF+VelOC-like-15D | 10 | 58.2548 | 2.61161 | 5.41714 | 0.969 | 8.577e-15 | 3.000e-18 | 7.850e-01 |
| RF-SUF+WeakVelOC-15D | 10 | 58.1855 | 2.54346 | 5.77558 | 0.961 | 3.294e-05 | 3.000e-18 | 9.135e-02 |
| CKF+WeakVelOC-15D | 10 | 58.185 | 2.54378 | 5.77577 | 0.961 | 7.424e-15 | 3.000e-18 | 9.132e-02 |
| RF-SUF+IndirectOC-15D | 10 | 58.184 | 2.54177 | 5.7861 | 0.962 | 3.406e-05 | 3.000e-18 | 9.211e-02 |
| CKF+IndirectOC-15D | 10 | 58.1835 | 2.54213 | 5.78651 | 0.962 | 7.202e-15 | 3.000e-18 | 9.202e-02 |
| RF-SUF+PosOC-15D | 10 | 58.2882 | 2.54226 | 5.53574 | 0.970 | 1.773e-05 | 4.138e+01 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 10 | 58.2604 | 2.541 | 5.44549 | 0.969 | 2.120e-05 | 2.624e+01 | 9.048e-02 |
| RF-SUF+PaperPVOC-15D | 10 | 58.4123 | 2.58456 | 5.11736 | 0.980 | 1.422e-05 | 5.087e+01 | 7.416e-01 |
| CKF+PaperPVOC-15D | 10 | 58.4121 | 2.58491 | 5.11723 | 0.980 | 8.469e-15 | 5.085e+01 | 7.414e-01 |
| RF-SUF+NonPVOC-15D | 10 | 58.1998 | 2.57884 | 5.70902 | 0.964 | 6.673e-05 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 10 | 58.1992 | 2.57906 | 5.70919 | 0.964 | 7.372e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 5.52657 | 0.587832 |
| RF-SUF-only-15D | 5.52629 | 0.587531 |
| RF-SUF+VelOC-like-15D | 6.23666 | 0.786543 |
| CKF+VelOC-like-15D | 6.23652 | 0.786764 |
| RF-SUF+WeakVelOC-15D | 5.54162 | 0.60285 |
| CKF+WeakVelOC-15D | 5.54101 | 0.60296 |
| RF-SUF+IndirectOC-15D | 5.52649 | 0.594406 |
| CKF+IndirectOC-15D | 5.52617 | 0.594611 |
| RF-SUF+PosOC-15D | 6.28338 | 0.597857 |
| RF-SUF+GeomOC-15D | 6.06573 | 0.607355 |
| RF-SUF+PaperPVOC-15D | 7.09268 | 0.708222 |
| CKF+PaperPVOC-15D | 7.09348 | 0.708784 |
| RF-SUF+NonPVOC-15D | 5.69923 | 0.769283 |
| CKF+NonPVOC-15D | 5.69703 | 0.768629 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.75426 | 2.79356 | 0.965 | 0.966 |
| RF-SUF-only-15D | 2.7534 | 2.7905 | 0.965 | 0.967 |
| RF-SUF+VelOC-like-15D | 2.50971 | 1.30988 | 0.971 | 0.996 |
| CKF+VelOC-like-15D | 2.50906 | 1.30997 | 0.971 | 0.996 |
| RF-SUF+WeakVelOC-15D | 2.61858 | 2.21861 | 0.973 | 0.982 |
| CKF+WeakVelOC-15D | 2.61823 | 2.21923 | 0.973 | 0.982 |
| RF-SUF+IndirectOC-15D | 2.64861 | 2.33623 | 0.973 | 0.981 |
| CKF+IndirectOC-15D | 2.64879 | 2.33763 | 0.973 | 0.980 |
| RF-SUF+PosOC-15D | 1.55886 | 2.4889 | 0.997 | 0.979 |
| RF-SUF+GeomOC-15D | 1.65282 | 2.01431 | 0.996 | 0.990 |
| RF-SUF+PaperPVOC-15D | 1.40627 | 1.51987 | 0.997 | 0.996 |
| CKF+PaperPVOC-15D | 1.40627 | 1.51996 | 0.997 | 0.996 |
| RF-SUF+NonPVOC-15D | 2.54386 | 2.17373 | 0.974 | 0.977 |
| CKF+NonPVOC-15D | 2.54332 | 2.17485 | 0.974 | 0.976 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.432e-04 / 2.432e-04 | 1.660e-04 / 1.660e-04 | 4.982e-04 / 4.982e-04 | 0.000 | 0.000 |
| RF-SUF-only-15D | 3.945e-04 / 2.433e-04 | 3.101e-04 / 1.660e-04 | 6.751e-04 / 4.982e-04 | 0.031 | -0.355 |
| RF-SUF+VelOC-like-15D | 3.107e-04 / 2.471e-04 | 2.640e-04 / 1.688e-04 | 6.000e-04 / 5.008e-04 | 0.031 | -0.198 |
| CKF+VelOC-like-15D | 2.471e-04 / 2.471e-04 | 1.688e-04 / 1.688e-04 | 5.008e-04 / 5.008e-04 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 3.426e-04 / 2.436e-04 | 2.771e-04 / 1.664e-04 | 6.407e-04 / 4.986e-04 | 0.031 | -0.285 |
| CKF+WeakVelOC-15D | 2.436e-04 / 2.436e-04 | 1.664e-04 / 1.664e-04 | 4.985e-04 / 4.985e-04 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 3.757e-04 / 2.435e-04 | 2.948e-04 / 1.663e-04 | 6.674e-04 / 4.987e-04 | 0.031 | -0.338 |
| CKF+IndirectOC-15D | 2.435e-04 / 2.435e-04 | 1.663e-04 / 1.663e-04 | 4.986e-04 / 4.986e-04 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 4.440e-04 / 2.488e-04 | 2.943e-04 / 1.708e-04 | 7.693e-04 / 5.177e-04 | 0.034 | -0.486 |
| RF-SUF+GeomOC-15D | 3.127e-04 / 2.458e-04 | 2.683e-04 / 1.699e-04 | 6.656e-04 / 5.026e-04 | 0.031 | -0.324 |
| RF-SUF+PaperPVOC-15D | 3.124e-04 / 2.531e-04 | 2.399e-04 / 1.752e-04 | 7.099e-04 / 5.227e-04 | 0.031 | -0.358 |
| CKF+PaperPVOC-15D | 2.531e-04 / 2.531e-04 | 1.752e-04 / 1.752e-04 | 5.226e-04 / 5.226e-04 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 4.082e-04 / 2.444e-04 | 3.417e-04 / 1.671e-04 | 7.351e-04 / 5.025e-04 | 0.031 | -0.463 |
| CKF+NonPVOC-15D | 2.444e-04 / 2.444e-04 | 1.671e-04 / 1.671e-04 | 5.024e-04 / 5.024e-04 | 0.000 | 0.000 |

## Postprop Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain | ESS fraction |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.655e-04 / 7.655e-04 | 7.182e-04 / 7.182e-04 | 1.492e-03 / 1.492e-03 | 0.000 | 0.000 | 0.652 |
| RF-SUF-only-15D | 8.565e-04 / 7.991e-04 | 7.783e-04 / 7.321e-04 | 1.598e-03 / 1.551e-03 | 0.318 | -0.030 | 0.651 |
| RF-SUF+VelOC-like-15D | 1.206e-03 / 1.207e-03 | 1.360e-03 / 1.344e-03 | 1.714e-03 / 1.702e-03 | 0.451 | -0.007 | 0.567 |
| CKF+VelOC-like-15D | 1.081e-03 / 1.081e-03 | 1.192e-03 / 1.192e-03 | 1.623e-03 / 1.623e-03 | 0.000 | 0.000 | 0.566 |
| RF-SUF+WeakVelOC-15D | 7.932e-04 / 7.821e-04 | 7.710e-04 / 7.527e-04 | 1.518e-03 / 1.504e-03 | 0.423 | -0.009 | 0.633 |
| CKF+WeakVelOC-15D | 8.051e-04 / 8.051e-04 | 7.562e-04 / 7.562e-04 | 1.549e-03 / 1.549e-03 | 0.000 | 0.000 | 0.634 |
| RF-SUF+IndirectOC-15D | 8.379e-04 / 7.936e-04 | 7.903e-04 / 7.625e-04 | 1.581e-03 / 1.548e-03 | 0.328 | -0.021 | 0.637 |
| CKF+IndirectOC-15D | 8.198e-04 / 8.198e-04 | 7.569e-04 / 7.569e-04 | 1.564e-03 / 1.564e-03 | 0.000 | 0.000 | 0.636 |
| RF-SUF+PosOC-15D | 1.076e-03 / 1.004e-03 | 9.466e-04 / 9.258e-04 | 2.173e-03 / 2.111e-03 | 0.320 | -0.029 | 0.583 |
| RF-SUF+GeomOC-15D | 1.116e-03 / 1.114e-03 | 1.177e-03 / 1.166e-03 | 1.835e-03 / 1.817e-03 | 0.493 | -0.010 | 0.578 |
| RF-SUF+PaperPVOC-15D | 1.578e-03 / 1.577e-03 | 1.655e-03 / 1.651e-03 | 2.657e-03 / 2.643e-03 | 0.485 | -0.005 | 0.533 |
| CKF+PaperPVOC-15D | 1.577e-03 / 1.577e-03 | 1.604e-03 / 1.604e-03 | 2.585e-03 / 2.585e-03 | 0.000 | 0.000 | 0.531 |
| RF-SUF+NonPVOC-15D | 1.066e-03 / 1.029e-03 | 9.925e-04 / 9.722e-04 | 1.908e-03 / 1.879e-03 | 0.392 | -0.015 | 0.604 |
| CKF+NonPVOC-15D | 9.936e-04 / 9.936e-04 | 9.753e-04 / 9.753e-04 | 1.791e-03 / 1.791e-03 | 0.000 | 0.000 | 0.602 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 6.760e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.644e-01 | 1.573e-01 | 1.549e-04 | 1.486e-04 | 1.985e-04 |
| RF-SUF+VelOC-like-15D | 1.084e-01 | 1.013e-01 | 7.529e-05 | 1.047e-04 | 1.221e-04 |
| CKF+VelOC-like-15D | 0.000e+00 | 5.011e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.345e-01 | 1.274e-01 | 1.046e-04 | 1.162e-04 | 1.657e-04 |
| CKF+WeakVelOC-15D | 0.000e+00 | 5.880e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.419e-01 | 1.348e-01 | 1.365e-04 | 1.335e-04 | 1.916e-04 |
| CKF+IndirectOC-15D | 0.000e+00 | 6.347e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.542e-01 | 1.470e-01 | 2.113e-04 | 1.349e-04 | 2.932e-04 |
| RF-SUF+GeomOC-15D | 1.220e-01 | 1.148e-01 | 7.860e-05 | 1.087e-04 | 1.927e-04 |
| RF-SUF+PaperPVOC-15D | 1.122e-01 | 1.049e-01 | 8.392e-05 | 8.073e-05 | 2.398e-04 |
| CKF+PaperPVOC-15D | 0.000e+00 | 5.716e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.918e-01 | 1.847e-01 | 1.687e-04 | 1.800e-04 | 2.566e-04 |
| CKF+NonPVOC-15D | 0.000e+00 | 6.578e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.053e+02 | 5.360e+01 |
| RF-SUF-only-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.053e+02 | 5.360e+01 |
| RF-SUF+VelOC-like-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.052e+02 | 5.394e+01 |
| CKF+VelOC-like-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.052e+02 | 5.395e+01 |
| RF-SUF+WeakVelOC-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.053e+02 | 5.360e+01 |
| CKF+WeakVelOC-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.053e+02 | 5.360e+01 |
| RF-SUF+IndirectOC-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.053e+02 | 5.359e+01 |
| CKF+IndirectOC-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.053e+02 | 5.359e+01 |
| RF-SUF+PosOC-15D | 3.000 | 3.000 | 4.096e-02 | 4.688e+00 | 6.053e+02 | 5.385e+01 |
| RF-SUF+GeomOC-15D | 3.000 | 3.000 | 4.095e-02 | 4.688e+00 | 6.054e+02 | 5.378e+01 |
| RF-SUF+PaperPVOC-15D | 3.000 | 3.000 | 4.094e-02 | 4.688e+00 | 6.054e+02 | 5.430e+01 |
| CKF+PaperPVOC-15D | 3.000 | 3.000 | 4.094e-02 | 4.688e+00 | 6.054e+02 | 5.430e+01 |
| RF-SUF+NonPVOC-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.053e+02 | 5.366e+01 |
| CKF+NonPVOC-15D | 3.000 | 3.000 | 4.099e-02 | 4.688e+00 | 6.053e+02 | 5.366e+01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi+3rhodot` measurements.
- Multi-view range-rate gives several direct velocity projections; this run tests whether lifting the velocity Fisher rank is enough to activate RF point inheritance.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
