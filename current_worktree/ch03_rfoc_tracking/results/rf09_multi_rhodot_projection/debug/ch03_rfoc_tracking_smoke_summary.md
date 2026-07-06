# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 01:54:10`
- Scenario: `rf09_multi_rhodot_projection` - RF09 multi-view rhodot projection
- Phase: `debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: S-turn truth with primary rho/theta/phi plus three rhodot projections
- Measurement: primary radar plus multi-view rhodot stations `rho/theta/phi+3rhodot`
- Radar position: `[0.000, 0.000, 0.000]^T`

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
| CKF-15D | 6.804e-02 / 6.804e-02 | 1.072e-01 / 1.072e-01 | 1.009e-01 / 1.009e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 6.805e-02 / 6.804e-02 | 1.072e-01 / 1.072e-01 | 1.009e-01 / 1.009e-01 | 0.557 | -0.000 |
| RF-SUF+VelOC-like-15D | 7.099e-02 / 7.097e-02 | 1.162e-01 / 1.162e-01 | 8.834e-02 / 8.833e-02 | 0.475 | -0.000 |
| CKF+VelOC-like-15D | 7.098e-02 / 7.098e-02 | 1.162e-01 / 1.162e-01 | 8.834e-02 / 8.834e-02 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 6.856e-02 / 6.854e-02 | 1.084e-01 / 1.084e-01 | 9.892e-02 / 9.895e-02 | 0.475 | 0.000 |
| CKF+WeakVelOC-15D | 6.854e-02 / 6.854e-02 | 1.084e-01 / 1.084e-01 | 9.895e-02 / 9.895e-02 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 6.847e-02 / 6.845e-02 | 1.077e-01 / 1.077e-01 | 9.979e-02 / 9.981e-02 | 0.557 | 0.000 |
| CKF+IndirectOC-15D | 6.845e-02 / 6.845e-02 | 1.077e-01 / 1.077e-01 | 9.981e-02 / 9.981e-02 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 6.751e-02 / 6.750e-02 | 9.851e-02 / 9.849e-02 | 9.843e-02 / 9.845e-02 | 0.590 | 0.000 |
| RF-SUF+GeomOC-15D | 6.741e-02 / 6.741e-02 | 1.062e-01 / 1.062e-01 | 9.666e-02 / 9.670e-02 | 0.443 | 0.000 |
| RF-SUF+PaperPVOC-15D | 6.780e-02 / 6.779e-02 | 1.043e-01 / 1.043e-01 | 8.624e-02 / 8.628e-02 | 0.492 | 0.000 |
| CKF+PaperPVOC-15D | 6.779e-02 / 6.779e-02 | 1.043e-01 / 1.043e-01 | 8.628e-02 / 8.628e-02 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 6.942e-02 / 6.938e-02 | 1.102e-01 / 1.102e-01 | 9.666e-02 / 9.664e-02 | 0.475 | -0.000 |
| CKF+NonPVOC-15D | 6.938e-02 / 6.938e-02 | 1.102e-01 / 1.102e-01 | 9.665e-02 / 9.665e-02 | 0.000 | 0.000 |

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
