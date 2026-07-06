# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 11:33:58`
- Scenario: `rf10_range_doppler_only` - RF10 SAR-like range+Doppler only / R x0.5
- Phase: `t04_rscale0p5_screen`
- MC runs: `10`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with SAR-like range+Doppler only and short outages
- Measurement: single range+Doppler radar `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[18.00, 52.00] s`

- Radar outage windows: `[22 29;42 46] s`

Design: Keep the RF08/RF09 S-turn, outage pressure, nonlinear RF propagation, and radar location, but remove angle measurements so the update is a SAR-like range+Doppler pair rather than rho/theta/phi/rhodot. Phase modifier: scale both range and Doppler noise by 0.5.

Hypothesis: If the SAR positive case is driven by the range+Doppler measurement-statistics structure rather than direct velocity rank alone, stripping angle channels should create stronger Pzz/Pxz/K response than RF08/RF09. This checks whether RF10 was limited by measurement noise being too loose.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 10 | 368.354 | 17.4885 | 1.23146 | 0.982 | 7.578e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 364.063 | 17.1367 | 1.04019 | 0.982 | 9.541e-06 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 10 | 420.927 | 18.9666 | 0.680529 | 0.995 | 7.219e-06 | 3.000e-18 | 1.727e+00 |
| CKF+VelOC-like-15D | 10 | 386.617 | 18.2782 | 0.803325 | 0.995 | 8.261e-15 | 3.000e-18 | 2.544e+00 |
| RF-SUF+WeakVelOC-15D | 10 | 381.505 | 17.7881 | 0.844031 | 0.992 | 7.988e-06 | 3.000e-18 | 3.762e-01 |
| CKF+WeakVelOC-15D | 10 | 371.471 | 17.7252 | 1.00835 | 0.990 | 6.874e-15 | 3.000e-18 | 4.882e-01 |
| RF-SUF+IndirectOC-15D | 10 | 377.496 | 17.5562 | 0.81595 | 0.993 | 7.870e-06 | 3.000e-18 | 3.681e-01 |
| CKF+IndirectOC-15D | 10 | 386.339 | 18.1673 | 0.995724 | 0.990 | 8.440e-15 | 3.000e-18 | 4.734e-01 |
| RF-SUF+PosOC-15D | 10 | 413.832 | 19.0182 | 0.587736 | 1.000 | 7.165e-06 | 9.774e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 10 | 365.899 | 17.3358 | 0.61013 | 1.000 | 6.417e-06 | 5.450e+02 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 10 | 383.898 | 17.9319 | 0.685579 | 0.997 | 6.898e-06 | 1.234e+03 | 2.272e+00 |
| CKF+PaperPVOC-15D | 10 | 372.097 | 17.775 | 0.784317 | 0.997 | 6.223e-15 | 1.396e+03 | 2.777e+00 |
| RF-SUF+NonPVOC-15D | 10 | 381.986 | 18.3628 | 0.888068 | 0.992 | 8.701e-06 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 10 | 412.962 | 19.4957 | 1.03116 | 0.992 | 7.820e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 357.972 | 19.3297 |
| RF-SUF-only-15D | 356.387 | 18.8225 |
| RF-SUF+VelOC-like-15D | 414.938 | 20.7888 |
| CKF+VelOC-like-15D | 383.329 | 20.1586 |
| RF-SUF+WeakVelOC-15D | 378.199 | 19.6918 |
| CKF+WeakVelOC-15D | 366.143 | 19.6279 |
| RF-SUF+IndirectOC-15D | 373.157 | 19.4452 |
| CKF+IndirectOC-15D | 381.288 | 20.1442 |
| RF-SUF+PosOC-15D | 398.558 | 20.4132 |
| RF-SUF+GeomOC-15D | 356.17 | 18.9361 |
| RF-SUF+PaperPVOC-15D | 375.826 | 19.7109 |
| CKF+PaperPVOC-15D | 364.728 | 19.5525 |
| RF-SUF+NonPVOC-15D | 372.55 | 20.2087 |
| CKF+NonPVOC-15D | 410.663 | 21.9345 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 34.3126 | 10.119 | 0.582 | 0.677 |
| RF-SUF-only-15D | 29.8545 | 8.86957 | 0.652 | 0.656 |
| RF-SUF+VelOC-like-15D | 28.0731 | 5.67207 | 0.740 | 0.780 |
| CKF+VelOC-like-15D | 12.3891 | 4.70102 | 0.826 | 0.866 |
| RF-SUF+WeakVelOC-15D | 21.8813 | 6.22675 | 0.714 | 0.771 |
| CKF+WeakVelOC-15D | 16.3724 | 6.21226 | 0.708 | 0.769 |
| RF-SUF+IndirectOC-15D | 20.2195 | 6.36863 | 0.713 | 0.756 |
| CKF+IndirectOC-15D | 21.4713 | 6.59353 | 0.713 | 0.753 |
| RF-SUF+PosOC-15D | 15.0322 | 5.90462 | 0.756 | 0.773 |
| RF-SUF+GeomOC-15D | 6.85196 | 4.80237 | 0.789 | 0.819 |
| RF-SUF+PaperPVOC-15D | 11.4067 | 5.78692 | 0.730 | 0.744 |
| CKF+PaperPVOC-15D | 9.87899 | 5.11335 | 0.789 | 0.815 |
| RF-SUF+NonPVOC-15D | 27.2723 | 7.34981 | 0.696 | 0.728 |
| CKF+NonPVOC-15D | 26.223 | 8.55567 | 0.658 | 0.743 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1.278e+00 / 1.278e+00 | 3.560e-02 / 3.560e-02 | 4.094e-01 / 4.094e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 8.786e-01 / 1.456e+00 | 1.305e-01 / 3.754e-02 | 3.312e-01 / 3.678e-01 | 0.543 | 0.100 |
| RF-SUF+VelOC-like-15D | 9.526e-01 / 1.580e+00 | 1.530e-01 / 4.510e-02 | 3.953e-01 / 3.510e-01 | 0.413 | -0.126 |
| CKF+VelOC-like-15D | 1.484e+00 / 1.484e+00 | 5.198e-02 / 5.198e-02 | 4.480e-01 / 4.480e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 9.275e-01 / 1.531e+00 | 1.579e-01 / 4.004e-02 | 3.882e-01 / 3.648e-01 | 0.456 | -0.064 |
| CKF+WeakVelOC-15D | 1.388e+00 / 1.388e+00 | 4.147e-02 / 4.147e-02 | 4.479e-01 / 4.479e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 9.581e-01 / 1.531e+00 | 1.646e-01 / 4.193e-02 | 3.878e-01 / 3.723e-01 | 0.472 | -0.042 |
| CKF+IndirectOC-15D | 1.399e+00 / 1.399e+00 | 4.308e-02 / 4.308e-02 | 4.548e-01 / 4.548e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 9.583e-01 / 1.511e+00 | 1.719e-01 / 4.334e-02 | 3.931e-01 / 3.262e-01 | 0.407 | -0.205 |
| RF-SUF+GeomOC-15D | 9.746e-01 / 1.478e+00 | 1.413e-01 / 4.635e-02 | 3.744e-01 / 3.506e-01 | 0.459 | -0.068 |
| RF-SUF+PaperPVOC-15D | 9.541e-01 / 1.452e+00 | 1.376e-01 / 4.123e-02 | 3.702e-01 / 3.664e-01 | 0.508 | -0.010 |
| CKF+PaperPVOC-15D | 1.360e+00 / 1.360e+00 | 4.190e-02 / 4.190e-02 | 3.904e-01 / 3.904e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 9.355e-01 / 1.551e+00 | 1.753e-01 / 3.974e-02 | 4.614e-01 / 3.938e-01 | 0.456 | -0.172 |
| CKF+NonPVOC-15D | 1.378e+00 / 1.378e+00 | 3.902e-02 / 3.902e-02 | 4.673e-01 / 4.673e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 3.873e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 7.528e-01 | 2.320e-01 | 2.340e-01 | 1.358e-01 | 2.816e-01 |
| RF-SUF+VelOC-like-15D | 1.237e-01 | 1.153e-01 | 2.373e-01 | 1.653e-01 | 3.526e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.877e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 2.007e-01 | 1.554e-01 | 2.322e-01 | 1.683e-01 | 3.277e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 2.128e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.654e+00 | 1.829e-01 | 2.188e-01 | 1.756e-01 | 3.439e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 2.484e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 1.337e-01 | 1.286e-01 | 2.123e-01 | 1.867e-01 | 3.508e-01 |
| RF-SUF+GeomOC-15D | 8.003e-01 | 1.316e-01 | 2.007e-01 | 1.488e-01 | 3.065e-01 |
| RF-SUF+PaperPVOC-15D | 1.964e-01 | 1.892e-01 | 2.048e-01 | 1.454e-01 | 3.152e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 2.909e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 2.199e-01 | 1.904e-01 | 2.373e-01 | 1.834e-01 | 3.791e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.830e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 2.755e-02 | 6.250e+00 | 1.331e+03 | 1.600e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 2.767e-02 | 6.250e+00 | 1.328e+03 | 1.600e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 2.780e-02 | 6.250e+00 | 1.380e+03 | 1.600e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 2.773e-02 | 6.250e+00 | 1.349e+03 | 1.600e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 2.774e-02 | 6.250e+00 | 1.350e+03 | 1.600e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 2.763e-02 | 6.250e+00 | 1.332e+03 | 1.600e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 2.775e-02 | 6.250e+00 | 1.340e+03 | 1.600e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 2.766e-02 | 6.250e+00 | 1.318e+03 | 1.600e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 2.789e-02 | 6.250e+00 | 1.385e+03 | 1.600e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 2.780e-02 | 6.250e+00 | 1.331e+03 | 1.600e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 2.776e-02 | 6.250e+00 | 1.386e+03 | 1.600e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 2.763e-02 | 6.250e+00 | 1.409e+03 | 1.600e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 2.769e-02 | 6.250e+00 | 1.403e+03 | 1.600e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 2.758e-02 | 6.250e+00 | 1.373e+03 | 1.600e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- `range+Doppler` removes the angle channels and is used here as a SAR-like measurement-statistics probe; it is not yet a full SAR matching-area scene.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
