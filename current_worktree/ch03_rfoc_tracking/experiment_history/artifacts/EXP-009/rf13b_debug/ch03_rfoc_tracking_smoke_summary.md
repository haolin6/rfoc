# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-06 14:09:55`
- Scenario: `rf13b_sar_matching_stats` - RF13-B full SAR matching-area statistics proxy
- Phase: `debug`
- MC runs: `1`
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
| CKF-15D | 1 | 148.728 | 7.74471 | 1.73944 | 0.933 | 5.872e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 151.944 | 7.7045 | 1.63358 | 0.933 | 6.574e-06 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 198.531 | 6.67578 | 1.25383 | 0.967 | 7.949e-06 | 3.000e-18 | 5.271e-01 |
| CKF+VelOC-like-15D | 1 | 196.398 | 7.03067 | 1.45103 | 0.933 | 8.451e-15 | 3.000e-18 | 8.657e-01 |
| RF-SUF+WeakVelOC-15D | 1 | 173.972 | 7.41516 | 1.4915 | 0.933 | 6.986e-06 | 3.000e-18 | 1.027e-01 |
| CKF+WeakVelOC-15D | 1 | 161.255 | 7.39011 | 1.63816 | 0.933 | 7.702e-15 | 3.000e-18 | 1.585e-01 |
| RF-SUF+IndirectOC-15D | 1 | 171.961 | 7.05205 | 1.39078 | 0.933 | 7.176e-06 | 3.000e-18 | 7.806e-02 |
| CKF+IndirectOC-15D | 1 | 157.721 | 7.14293 | 1.62005 | 0.933 | 7.679e-15 | 3.000e-18 | 1.201e-01 |
| RF-SUF+PosOC-15D | 1 | 176.912 | 6.94524 | 1.28758 | 0.967 | 6.463e-06 | 1.628e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 185.018 | 6.71774 | 1.23638 | 0.983 | 9.075e-06 | 7.160e+01 | 1.416e-01 |
| RF-SUF+PaperPVOC-15D | 1 | 188.139 | 7.06978 | 1.26392 | 0.967 | 7.385e-06 | 2.456e+02 | 6.773e-01 |
| CKF+PaperPVOC-15D | 1 | 195.107 | 7.17543 | 1.33166 | 0.967 | 6.611e-15 | 3.744e+02 | 8.851e-01 |
| RF-SUF+NonPVOC-15D | 1 | 175.826 | 6.56887 | 1.35825 | 0.950 | 1.000e-05 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 162.373 | 6.60922 | 1.58028 | 0.950 | 6.051e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 148.728 | 7.74471 |
| RF-SUF-only-15D | 151.944 | 7.7045 |
| RF-SUF+VelOC-like-15D | 198.531 | 6.67578 |
| CKF+VelOC-like-15D | 196.398 | 7.03067 |
| RF-SUF+WeakVelOC-15D | 173.972 | 7.41516 |
| CKF+WeakVelOC-15D | 161.255 | 7.39011 |
| RF-SUF+IndirectOC-15D | 171.961 | 7.05205 |
| CKF+IndirectOC-15D | 157.721 | 7.14293 |
| RF-SUF+PosOC-15D | 176.912 | 6.94524 |
| RF-SUF+GeomOC-15D | 185.018 | 6.71774 |
| RF-SUF+PaperPVOC-15D | 188.139 | 7.06978 |
| CKF+PaperPVOC-15D | 195.107 | 7.17543 |
| RF-SUF+NonPVOC-15D | 175.826 | 6.56887 |
| CKF+NonPVOC-15D | 162.373 | 6.60922 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 1.22515 | 3.27992 | 1.000 | 0.983 |
| RF-SUF-only-15D | 1.19699 | 3.15082 | 1.000 | 0.983 |
| RF-SUF+VelOC-like-15D | 1.43087 | 2.05025 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 1.39982 | 2.13035 | 1.000 | 0.983 |
| RF-SUF+WeakVelOC-15D | 1.19744 | 2.54413 | 1.000 | 0.983 |
| CKF+WeakVelOC-15D | 1.26902 | 2.63164 | 1.000 | 0.983 |
| RF-SUF+IndirectOC-15D | 1.2474 | 2.26862 | 1.000 | 0.994 |
| CKF+IndirectOC-15D | 1.29277 | 2.64671 | 1.000 | 0.983 |
| RF-SUF+PosOC-15D | 1.10626 | 2.13811 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 1.23669 | 1.99437 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 1.07883 | 1.82685 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 1.17912 | 1.89769 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 1.28623 | 1.79101 | 1.000 | 0.983 |
| CKF+NonPVOC-15D | 1.39842 | 2.19413 | 1.000 | 0.983 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 5.740e-01 / 5.740e-01 | 2.137e-02 / 2.137e-02 | 3.453e-01 / 3.453e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 3.959e-01 / 6.659e-01 | 1.485e-02 / 2.340e-02 | 3.261e-01 / 2.987e-01 | 0.333 | -0.092 |
| RF-SUF+VelOC-like-15D | 2.914e-01 / 7.402e-01 | 9.032e-02 / 2.297e-02 | 2.738e-01 / 2.325e-01 | 0.183 | -0.178 |
| CKF+VelOC-like-15D | 6.448e-01 / 6.448e-01 | 2.390e-02 / 2.390e-02 | 3.158e-01 / 3.158e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 3.749e-01 / 7.424e-01 | 1.081e-02 / 2.550e-02 | 2.982e-01 / 3.213e-01 | 0.267 | 0.072 |
| CKF+WeakVelOC-15D | 6.067e-01 / 6.067e-01 | 2.207e-02 / 2.207e-02 | 3.649e-01 / 3.649e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 3.179e-01 / 7.500e-01 | 3.514e-02 / 2.809e-02 | 2.741e-01 / 2.794e-01 | 0.200 | 0.019 |
| CKF+IndirectOC-15D | 5.976e-01 / 5.976e-01 | 2.319e-02 / 2.319e-02 | 3.594e-01 / 3.594e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 3.070e-01 / 7.615e-01 | 5.509e-02 / 3.040e-02 | 2.617e-01 / 2.473e-01 | 0.233 | -0.058 |
| RF-SUF+GeomOC-15D | 2.948e-01 / 7.350e-01 | 6.181e-02 / 2.801e-02 | 2.671e-01 / 2.447e-01 | 0.233 | -0.092 |
| RF-SUF+PaperPVOC-15D | 4.303e-01 / 6.908e-01 | 1.535e-02 / 2.538e-02 | 2.411e-01 / 2.512e-01 | 0.517 | 0.040 |
| CKF+PaperPVOC-15D | 6.447e-01 / 6.447e-01 | 2.519e-02 / 2.519e-02 | 2.930e-01 / 2.930e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 2.936e-01 / 7.371e-01 | 6.784e-02 / 3.080e-02 | 2.655e-01 / 2.504e-01 | 0.200 | -0.060 |
| CKF+NonPVOC-15D | 5.929e-01 / 5.929e-01 | 2.440e-02 / 2.440e-02 | 3.853e-01 / 3.853e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 1.522e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 8.705e-02 | 6.994e-02 | 9.421e-02 | 1.167e-02 | 1.310e-01 |
| RF-SUF+VelOC-like-15D | 2.072e-01 | 1.970e-01 | 1.642e-01 | 1.099e-01 | 1.942e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 9.112e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.360e-01 | 1.213e-01 | 1.250e-01 | 2.523e-02 | 1.565e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.178e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 2.519e-01 | 2.414e-01 | 1.538e-01 | 5.827e-02 | 1.979e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.257e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 2.687e-01 | 2.638e-01 | 1.643e-01 | 8.277e-02 | 2.164e-01 |
| RF-SUF+GeomOC-15D | 1.965e-01 | 1.888e-01 | 1.650e-01 | 8.655e-02 | 1.962e-01 |
| RF-SUF+PaperPVOC-15D | 1.340e-01 | 4.474e-02 | 9.245e-02 | 2.372e-02 | 9.794e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 9.325e-17 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 2.622e-01 | 2.468e-01 | 1.632e-01 | 9.787e-02 | 2.085e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 1.171e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 1.436e-02 | 1.064e+01 | 3.525e+03 | 9.417e-02 |
| RF-SUF-only-15D | 2.000 | 1.000 | 1.435e-02 | 1.065e+01 | 3.544e+03 | 9.412e-02 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 1.431e-02 | 1.067e+01 | 3.741e+03 | 9.388e-02 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 1.432e-02 | 1.067e+01 | 3.744e+03 | 9.394e-02 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 1.433e-02 | 1.066e+01 | 3.671e+03 | 9.397e-02 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 1.435e-02 | 1.065e+01 | 3.567e+03 | 9.411e-02 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 1.433e-02 | 1.066e+01 | 3.595e+03 | 9.399e-02 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 1.436e-02 | 1.064e+01 | 3.493e+03 | 9.418e-02 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 1.432e-02 | 1.067e+01 | 3.640e+03 | 9.393e-02 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 1.432e-02 | 1.067e+01 | 3.627e+03 | 9.394e-02 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 1.432e-02 | 1.067e+01 | 3.714e+03 | 9.395e-02 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 1.432e-02 | 1.067e+01 | 3.749e+03 | 9.391e-02 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 1.433e-02 | 1.066e+01 | 3.561e+03 | 9.399e-02 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 1.437e-02 | 1.064e+01 | 3.453e+03 | 9.421e-02 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `SAR range+Hz-Doppler` measurements.
- RF13-B tests full SAR statistics necessity: Hz Doppler and landmark-std equivalent R are enabled, while the RF-SUF/OC algorithm body is unchanged.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
