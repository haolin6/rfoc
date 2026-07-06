# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-06 14:11:34`
- Scenario: `rf13b_sar_matching_stats` - RF13-B full SAR matching-area statistics proxy
- Phase: `screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with full SAR range/Hz-Doppler landmark statistics proxy
- Measurement: SAR matching-area full statistics proxy `SAR range+Hz-Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Landmark schedule proxy: `252` candidates, `50` preloaded, `8` active unique landmarks.
- Landmark switch fraction: `1.000`; visible preloaded count mean/min/max: `50.0 / 50 / 50`.

- SAR statistics: `lambda=0.03 m`, `sigma_R=3 m`, `sigma_fd=20 Hz`, `landmark_std=8 m`.

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[0.00, 36.00] s`

Design: After RF13-A failed, keep the same ground landmark schedule but replace m/s range-rate with SAR Hz Doppler and landmark-std equivalent measurement covariance.

Hypothesis: If Beijing SAR/INS gains require full SAR statistics rather than schedule form alone, adding Hz Doppler and R_eq may recover RF Pzz/Pxz/K response that RF13-A lost.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 218.923 | 7.52792 | 1.73191 | 0.955 | 8.945e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 222.103 | 7.57393 | 1.63551 | 0.962 | 1.393e-05 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 10 | 224.403 | 7.49439 | 1.30965 | 0.973 | 1.792e-05 | 3.000e-18 | 6.160e-01 |
| CKF+VelOC-like-15D | 10 | 220.469 | 7.67416 | 1.42229 | 0.968 | 8.451e-15 | 3.000e-18 | 8.767e-01 |
| RF-SUF+WeakVelOC-15D | 10 | 222.814 | 7.36451 | 1.51318 | 0.963 | 1.159e-05 | 3.000e-18 | 1.246e-01 |
| CKF+WeakVelOC-15D | 10 | 218.697 | 7.51405 | 1.5994 | 0.965 | 7.702e-15 | 3.000e-18 | 1.630e-01 |
| RF-SUF+IndirectOC-15D | 10 | 225.096 | 7.43387 | 1.42346 | 0.968 | 1.545e-05 | 3.000e-18 | 8.989e-02 |
| CKF+IndirectOC-15D | 10 | 218.714 | 7.42496 | 1.54276 | 0.970 | 7.679e-15 | 3.000e-18 | 1.249e-01 |
| RF-SUF+PosOC-15D | 10 | 220.711 | 7.49119 | 1.33394 | 0.978 | 8.998e-06 | 2.420e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 10 | 222.56 | 7.42203 | 1.28843 | 0.980 | 1.224e-05 | 1.014e+02 | 1.628e-01 |
| RF-SUF+PaperPVOC-15D | 10 | 222.459 | 7.67225 | 1.29546 | 0.977 | 1.268e-05 | 2.584e+02 | 6.282e-01 |
| CKF+PaperPVOC-15D | 10 | 217.506 | 7.69485 | 1.35653 | 0.978 | 8.050e-15 | 4.718e+02 | 1.002e+00 |
| RF-SUF+NonPVOC-15D | 10 | 222.009 | 7.3788 | 1.45209 | 0.968 | 1.923e-05 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 10 | 216.552 | 7.37369 | 1.57164 | 0.968 | 6.911e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 218.923 | 7.52792 |
| RF-SUF-only-15D | 222.103 | 7.57393 |
| RF-SUF+VelOC-like-15D | 224.403 | 7.49439 |
| CKF+VelOC-like-15D | 220.469 | 7.67416 |
| RF-SUF+WeakVelOC-15D | 222.814 | 7.36451 |
| CKF+WeakVelOC-15D | 218.697 | 7.51405 |
| RF-SUF+IndirectOC-15D | 225.096 | 7.43387 |
| CKF+IndirectOC-15D | 218.714 | 7.42496 |
| RF-SUF+PosOC-15D | 220.711 | 7.49119 |
| RF-SUF+GeomOC-15D | 222.56 | 7.42203 |
| RF-SUF+PaperPVOC-15D | 222.459 | 7.67225 |
| CKF+PaperPVOC-15D | 217.506 | 7.69485 |
| RF-SUF+NonPVOC-15D | 222.009 | 7.3788 |
| CKF+NonPVOC-15D | 216.552 | 7.37369 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 7.44234 | 3.77475 | 0.785 | 0.918 |
| RF-SUF-only-15D | 11.6905 | 4.21271 | 0.780 | 0.886 |
| RF-SUF+VelOC-like-15D | 7.77495 | 2.38702 | 0.812 | 0.989 |
| CKF+VelOC-like-15D | 5.3552 | 2.33263 | 0.838 | 0.983 |
| RF-SUF+WeakVelOC-15D | 9.44154 | 2.9266 | 0.784 | 0.966 |
| CKF+WeakVelOC-15D | 6.29157 | 2.90552 | 0.793 | 0.967 |
| RF-SUF+IndirectOC-15D | 9.26237 | 2.92266 | 0.781 | 0.971 |
| CKF+IndirectOC-15D | 6.05628 | 2.75234 | 0.798 | 0.976 |
| RF-SUF+PosOC-15D | 5.74973 | 3.12208 | 0.856 | 0.965 |
| RF-SUF+GeomOC-15D | 4.17302 | 2.52567 | 0.884 | 0.990 |
| RF-SUF+PaperPVOC-15D | 6.12922 | 2.51359 | 0.839 | 0.979 |
| CKF+PaperPVOC-15D | 3.71231 | 2.32896 | 0.899 | 0.988 |
| RF-SUF+NonPVOC-15D | 9.36633 | 2.96776 | 0.794 | 0.961 |
| CKF+NonPVOC-15D | 6.17552 | 2.8733 | 0.819 | 0.966 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 4.514e-01 / 4.514e-01 | 1.413e-02 / 1.413e-02 | 2.476e-01 / 2.476e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 2.403e-01 / 4.944e-01 | 3.993e-02 / 1.527e-02 | 2.345e-01 / 2.063e-01 | 0.167 | -0.136 |
| RF-SUF+VelOC-like-15D | 2.433e-01 / 4.745e-01 | 4.437e-02 / 1.597e-02 | 2.361e-01 / 2.123e-01 | 0.192 | -0.112 |
| CKF+VelOC-like-15D | 4.392e-01 / 4.392e-01 | 1.543e-02 / 1.543e-02 | 2.561e-01 / 2.561e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 2.686e-01 / 4.814e-01 | 2.801e-02 / 1.551e-02 | 2.465e-01 / 2.225e-01 | 0.197 | -0.108 |
| CKF+WeakVelOC-15D | 4.488e-01 / 4.488e-01 | 1.445e-02 / 1.445e-02 | 2.549e-01 / 2.549e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 2.485e-01 / 5.055e-01 | 3.489e-02 / 1.624e-02 | 2.299e-01 / 2.111e-01 | 0.173 | -0.089 |
| CKF+IndirectOC-15D | 4.580e-01 / 4.580e-01 | 1.469e-02 / 1.469e-02 | 2.566e-01 / 2.566e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 2.227e-01 / 5.073e-01 | 3.341e-02 / 1.583e-02 | 2.282e-01 / 1.998e-01 | 0.158 | -0.142 |
| RF-SUF+GeomOC-15D | 2.376e-01 / 4.977e-01 | 5.028e-02 / 1.667e-02 | 2.235e-01 / 1.971e-01 | 0.192 | -0.134 |
| RF-SUF+PaperPVOC-15D | 2.436e-01 / 5.057e-01 | 3.542e-02 / 1.651e-02 | 2.229e-01 / 1.994e-01 | 0.252 | -0.118 |
| CKF+PaperPVOC-15D | 4.729e-01 / 4.729e-01 | 1.707e-02 / 1.707e-02 | 2.281e-01 / 2.281e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 2.256e-01 / 5.043e-01 | 4.863e-02 / 1.695e-02 | 2.340e-01 / 2.033e-01 | 0.153 | -0.151 |
| CKF+NonPVOC-15D | 4.524e-01 / 4.524e-01 | 1.595e-02 / 1.595e-02 | 2.540e-01 / 2.540e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.679e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 5.273e-01 | 2.520e-01 | 1.238e-01 | 4.640e-02 | 1.520e-01 |
| RF-SUF+VelOC-like-15D | 4.784e-01 | 1.628e-01 | 1.125e-01 | 4.952e-02 | 1.450e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.112e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 4.408e-01 | 1.539e-01 | 1.013e-01 | 2.964e-02 | 1.198e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.353e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 4.843e-01 | 2.043e-01 | 1.188e-01 | 4.325e-02 | 1.526e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.306e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 4.948e-01 | 2.119e-01 | 1.301e-01 | 4.137e-02 | 1.561e-01 |
| RF-SUF+GeomOC-15D | 5.432e-01 | 1.709e-01 | 1.227e-01 | 5.962e-02 | 1.447e-01 |
| RF-SUF+PaperPVOC-15D | 4.518e-01 | 1.645e-01 | 1.227e-01 | 4.333e-02 | 1.452e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.130e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 7.515e-01 | 2.394e-01 | 1.286e-01 | 5.929e-02 | 1.545e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.318e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 1.458e-02 | 1.048e+01 | 4.087e+03 | 9.569e-02 |
| RF-SUF-only-15D | 2.000 | 1.000 | 1.459e-02 | 1.048e+01 | 4.100e+03 | 9.573e-02 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 1.460e-02 | 1.047e+01 | 4.416e+03 | 9.579e-02 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 1.459e-02 | 1.048e+01 | 4.436e+03 | 9.572e-02 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 1.459e-02 | 1.048e+01 | 4.117e+03 | 9.576e-02 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 1.459e-02 | 1.048e+01 | 4.143e+03 | 9.570e-02 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 1.459e-02 | 1.047e+01 | 4.132e+03 | 9.578e-02 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 1.459e-02 | 1.047e+01 | 4.111e+03 | 9.576e-02 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 1.459e-02 | 1.048e+01 | 4.165e+03 | 9.575e-02 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 1.459e-02 | 1.047e+01 | 4.328e+03 | 9.577e-02 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 1.459e-02 | 1.048e+01 | 4.559e+03 | 9.576e-02 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 1.458e-02 | 1.049e+01 | 4.588e+03 | 9.565e-02 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 1.460e-02 | 1.047e+01 | 4.063e+03 | 9.578e-02 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 1.459e-02 | 1.048e+01 | 4.043e+03 | 9.574e-02 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `SAR range+Hz-Doppler` measurements.
- RF13-B tests full SAR statistics necessity: Hz Doppler and landmark-std equivalent R are enabled, while the RF-SUF/OC algorithm body is unchanged.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
