# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 02:41:59`
- Scenario: `rf09_multi_rhodot_projection` - RF09 multi-view rhodot projection
- Phase: `t05_postprop_ref_debug`
- MC runs: `1`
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
| CKF-15D | 1 | 40.0516 | 3.46946 | 5.37178 | 1.000 | 7.608e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 40.0517 | 3.46935 | 5.37186 | 1.000 | 2.774e-05 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 40.0964 | 3.48571 | 4.95431 | 0.984 | 3.352e-05 | 3.000e-18 | 8.093e-01 |
| CKF+VelOC-like-15D | 1 | 40.0962 | 3.48581 | 4.95407 | 0.984 | 7.690e-15 | 3.000e-18 | 8.088e-01 |
| RF-SUF+WeakVelOC-15D | 1 | 40.0327 | 3.46188 | 5.26012 | 0.984 | 2.703e-05 | 3.000e-18 | 9.488e-02 |
| CKF+WeakVelOC-15D | 1 | 40.0325 | 3.46202 | 5.26009 | 0.984 | 5.166e-15 | 3.000e-18 | 9.482e-02 |
| RF-SUF+IndirectOC-15D | 1 | 40.044 | 3.469 | 5.29475 | 0.984 | 2.845e-05 | 3.000e-18 | 9.607e-02 |
| CKF+IndirectOC-15D | 1 | 40.0438 | 3.46913 | 5.29474 | 0.984 | 5.819e-15 | 3.000e-18 | 9.597e-02 |
| RF-SUF+PosOC-15D | 1 | 40.2345 | 3.46357 | 5.04128 | 1.000 | 1.553e-05 | 4.135e+01 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 40.3007 | 3.45595 | 4.92526 | 1.000 | 1.763e-05 | 2.579e+01 | 8.896e-02 |
| RF-SUF+PaperPVOC-15D | 1 | 40.3469 | 3.47372 | 4.67051 | 1.000 | 1.228e-05 | 5.097e+01 | 7.535e-01 |
| CKF+PaperPVOC-15D | 1 | 40.347 | 3.47388 | 4.67029 | 1.000 | 6.582e-15 | 5.096e+01 | 7.532e-01 |
| RF-SUF+NonPVOC-15D | 1 | 40.0595 | 3.46567 | 5.22955 | 1.000 | 6.569e-05 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 40.0595 | 3.46581 | 5.2296 | 1.000 | 7.372e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 3.40752 | 0.452992 |
| RF-SUF-only-15D | 3.40632 | 0.453229 |
| RF-SUF+VelOC-like-15D | 4.13025 | 0.519509 |
| CKF+VelOC-like-15D | 4.13018 | 0.519243 |
| RF-SUF+WeakVelOC-15D | 3.05838 | 0.363733 |
| CKF+WeakVelOC-15D | 3.05966 | 0.363746 |
| RF-SUF+IndirectOC-15D | 3.25117 | 0.43744 |
| CKF+IndirectOC-15D | 3.2523 | 0.437369 |
| RF-SUF+PosOC-15D | 4.78079 | 0.436883 |
| RF-SUF+GeomOC-15D | 5.02479 | 0.309972 |
| RF-SUF+PaperPVOC-15D | 5.59671 | 0.421363 |
| CKF+PaperPVOC-15D | 5.59841 | 0.42166 |
| RF-SUF+NonPVOC-15D | 3.24857 | 0.366103 |
| CKF+NonPVOC-15D | 3.2508 | 0.36623 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 1.84121 | 2.49175 | 0.950 | 0.955 |
| RF-SUF-only-15D | 1.84052 | 2.49119 | 0.950 | 0.955 |
| RF-SUF+VelOC-like-15D | 1.74268 | 1.13742 | 0.963 | 0.987 |
| CKF+VelOC-like-15D | 1.74291 | 1.13731 | 0.963 | 0.987 |
| RF-SUF+WeakVelOC-15D | 1.68934 | 1.66199 | 0.953 | 0.960 |
| CKF+WeakVelOC-15D | 1.68993 | 1.66263 | 0.953 | 0.960 |
| RF-SUF+IndirectOC-15D | 1.74669 | 1.93612 | 0.953 | 0.960 |
| CKF+IndirectOC-15D | 1.74728 | 1.93681 | 0.953 | 0.960 |
| RF-SUF+PosOC-15D | 1.17219 | 1.92478 | 1.000 | 0.955 |
| RF-SUF+GeomOC-15D | 1.53241 | 1.35524 | 1.000 | 0.964 |
| RF-SUF+PaperPVOC-15D | 1.10428 | 1.13764 | 1.000 | 0.986 |
| CKF+PaperPVOC-15D | 1.10455 | 1.13775 | 1.000 | 0.986 |
| RF-SUF+NonPVOC-15D | 1.7836 | 1.66171 | 0.947 | 0.960 |
| CKF+NonPVOC-15D | 1.78511 | 1.6641 | 0.947 | 0.960 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.405e-04 / 3.405e-04 | 1.444e-04 / 1.444e-04 | 4.515e-04 / 4.515e-04 | 0.000 | 0.000 |
| RF-SUF-only-15D | 5.101e-04 / 3.405e-04 | 3.061e-04 / 1.444e-04 | 6.518e-04 / 4.515e-04 | 0.033 | -0.444 |
| RF-SUF+VelOC-like-15D | 4.158e-04 / 3.443e-04 | 2.612e-04 / 1.472e-04 | 5.650e-04 / 4.543e-04 | 0.033 | -0.244 |
| CKF+VelOC-like-15D | 3.443e-04 / 3.443e-04 | 1.472e-04 / 1.472e-04 | 4.542e-04 / 4.542e-04 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 4.552e-04 / 3.409e-04 | 2.649e-04 / 1.447e-04 | 6.139e-04 / 4.519e-04 | 0.033 | -0.358 |
| CKF+WeakVelOC-15D | 3.409e-04 / 3.409e-04 | 1.447e-04 / 1.447e-04 | 4.519e-04 / 4.519e-04 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 4.852e-04 / 3.407e-04 | 2.826e-04 / 1.446e-04 | 6.470e-04 / 4.520e-04 | 0.033 | -0.431 |
| CKF+IndirectOC-15D | 3.407e-04 / 3.407e-04 | 1.446e-04 / 1.446e-04 | 4.520e-04 / 4.520e-04 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 5.437e-04 / 3.462e-04 | 2.768e-04 / 1.491e-04 | 7.543e-04 / 4.701e-04 | 0.033 | -0.605 |
| RF-SUF+GeomOC-15D | 4.082e-04 / 3.432e-04 | 2.521e-04 / 1.482e-04 | 6.385e-04 / 4.550e-04 | 0.033 | -0.403 |
| RF-SUF+PaperPVOC-15D | 4.098e-04 / 3.504e-04 | 2.309e-04 / 1.536e-04 | 6.702e-04 / 4.756e-04 | 0.033 | -0.409 |
| CKF+PaperPVOC-15D | 3.504e-04 / 3.504e-04 | 1.535e-04 / 1.535e-04 | 4.755e-04 / 4.755e-04 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 5.168e-04 / 3.417e-04 | 3.450e-04 / 1.455e-04 | 7.018e-04 / 4.560e-04 | 0.033 | -0.539 |
| CKF+NonPVOC-15D | 3.417e-04 / 3.417e-04 | 1.455e-04 / 1.455e-04 | 4.559e-04 / 4.559e-04 | 0.000 | 0.000 |

## Postprop Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain | ESS fraction |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.169e-04 / 7.169e-04 | 5.282e-04 / 5.282e-04 | 1.226e-03 / 1.226e-03 | 0.000 | 0.000 | 0.672 |
| RF-SUF-only-15D | 9.229e-04 / 8.090e-04 | 6.830e-04 / 6.175e-04 | 1.287e-03 / 1.186e-03 | 0.295 | -0.085 | 0.669 |
| RF-SUF+VelOC-like-15D | 1.477e-03 / 1.494e-03 | 1.468e-03 / 1.438e-03 | 1.754e-03 / 1.741e-03 | 0.410 | -0.007 | 0.588 |
| CKF+VelOC-like-15D | 1.101e-03 / 1.101e-03 | 1.183e-03 / 1.183e-03 | 1.503e-03 / 1.503e-03 | 0.000 | 0.000 | 0.600 |
| RF-SUF+WeakVelOC-15D | 9.761e-04 / 9.131e-04 | 8.126e-04 / 7.975e-04 | 1.510e-03 / 1.456e-03 | 0.213 | -0.038 | 0.659 |
| CKF+WeakVelOC-15D | 7.954e-04 / 7.954e-04 | 6.447e-04 / 6.447e-04 | 1.320e-03 / 1.320e-03 | 0.000 | 0.000 | 0.654 |
| RF-SUF+IndirectOC-15D | 9.122e-04 / 9.055e-04 | 6.909e-04 / 6.592e-04 | 1.495e-03 / 1.415e-03 | 0.230 | -0.057 | 0.660 |
| CKF+IndirectOC-15D | 8.855e-04 / 8.855e-04 | 6.902e-04 / 6.902e-04 | 1.677e-03 / 1.677e-03 | 0.000 | 0.000 | 0.656 |
| RF-SUF+PosOC-15D | 1.269e-03 / 1.130e-03 | 9.418e-04 / 9.134e-04 | 2.195e-03 / 2.105e-03 | 0.246 | -0.043 | 0.615 |
| RF-SUF+GeomOC-15D | 1.146e-03 / 1.167e-03 | 1.131e-03 / 1.117e-03 | 1.805e-03 / 1.788e-03 | 0.508 | -0.009 | 0.601 |
| RF-SUF+PaperPVOC-15D | 1.634e-03 / 1.629e-03 | 1.553e-03 / 1.534e-03 | 2.716e-03 / 2.726e-03 | 0.459 | 0.003 | 0.554 |
| CKF+PaperPVOC-15D | 1.512e-03 / 1.512e-03 | 1.677e-03 / 1.677e-03 | 2.347e-03 / 2.347e-03 | 0.000 | 0.000 | 0.552 |
| RF-SUF+NonPVOC-15D | 9.756e-04 / 9.592e-04 | 9.550e-04 / 9.533e-04 | 2.163e-03 / 2.108e-03 | 0.377 | -0.026 | 0.629 |
| CKF+NonPVOC-15D | 1.031e-03 / 1.031e-03 | 8.300e-04 / 8.300e-04 | 1.575e-03 / 1.575e-03 | 0.000 | 0.000 | 0.619 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 6.825e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1.660e-01 | 1.640e-01 | 1.729e-04 | 1.659e-04 | 2.209e-04 |
| RF-SUF+VelOC-like-15D | 1.077e-01 | 1.056e-01 | 8.352e-05 | 1.236e-04 | 1.329e-04 |
| CKF+VelOC-like-15D | 0.000e+00 | 5.169e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.350e-01 | 1.329e-01 | 1.208e-04 | 1.254e-04 | 1.850e-04 |
| CKF+WeakVelOC-15D | 0.000e+00 | 5.797e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.423e-01 | 1.402e-01 | 1.486e-04 | 1.426e-04 | 2.170e-04 |
| CKF+IndirectOC-15D | 0.000e+00 | 6.620e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.539e-01 | 1.518e-01 | 2.114e-04 | 1.382e-04 | 3.254e-04 |
| RF-SUF+GeomOC-15D | 1.240e-01 | 1.218e-01 | 7.730e-05 | 1.136e-04 | 2.128e-04 |
| RF-SUF+PaperPVOC-15D | 1.153e-01 | 1.116e-01 | 8.207e-05 | 9.247e-05 | 2.453e-04 |
| CKF+PaperPVOC-15D | 0.000e+00 | 5.993e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.944e-01 | 1.924e-01 | 1.801e-04 | 2.045e-04 | 2.714e-04 |
| CKF+NonPVOC-15D | 0.000e+00 | 6.846e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 3.000 | 4.086e-02 | 4.688e+00 | 6.052e+02 | 5.421e+01 |
| RF-SUF-only-15D | 3.000 | 3.000 | 4.086e-02 | 4.688e+00 | 6.052e+02 | 5.420e+01 |
| RF-SUF+VelOC-like-15D | 3.000 | 3.000 | 4.086e-02 | 4.688e+00 | 6.053e+02 | 5.398e+01 |
| CKF+VelOC-like-15D | 3.000 | 3.000 | 4.086e-02 | 4.688e+00 | 6.053e+02 | 5.398e+01 |
| RF-SUF+WeakVelOC-15D | 3.000 | 3.000 | 4.086e-02 | 4.687e+00 | 6.053e+02 | 5.397e+01 |
| CKF+WeakVelOC-15D | 3.000 | 3.000 | 4.086e-02 | 4.688e+00 | 6.053e+02 | 5.397e+01 |
| RF-SUF+IndirectOC-15D | 3.000 | 3.000 | 4.086e-02 | 4.688e+00 | 6.052e+02 | 5.389e+01 |
| CKF+IndirectOC-15D | 3.000 | 3.000 | 4.086e-02 | 4.687e+00 | 6.052e+02 | 5.390e+01 |
| RF-SUF+PosOC-15D | 3.000 | 3.000 | 4.080e-02 | 4.688e+00 | 6.052e+02 | 5.420e+01 |
| RF-SUF+GeomOC-15D | 3.000 | 3.000 | 4.074e-02 | 4.687e+00 | 6.054e+02 | 5.422e+01 |
| RF-SUF+PaperPVOC-15D | 3.000 | 3.000 | 4.080e-02 | 4.687e+00 | 6.054e+02 | 5.483e+01 |
| CKF+PaperPVOC-15D | 3.000 | 3.000 | 4.080e-02 | 4.688e+00 | 6.054e+02 | 5.483e+01 |
| RF-SUF+NonPVOC-15D | 3.000 | 3.000 | 4.085e-02 | 4.688e+00 | 6.054e+02 | 5.372e+01 |
| CKF+NonPVOC-15D | 3.000 | 3.000 | 4.085e-02 | 4.688e+00 | 6.054e+02 | 5.373e+01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi+3rhodot` measurements.
- Multi-view range-rate gives several direct velocity projections; this run tests whether lifting the velocity Fisher rank is enough to activate RF point inheritance.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
