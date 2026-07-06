# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 11:34:06`
- Scenario: `rf00_baseline` - RF00 current baseline
- Phase: `veloc_like_check`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: CV truth with nominal INS mechanization
- Measurement: single radar `rho/theta/phi`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Stress window: `[0.00, 36.00] s`

Design: Current CV truth, nominal INS mechanization, and one fixed radar at the origin.

Hypothesis: Formalize the current negative result: RF-SUF should remain close to CKF and K gain should remain near zero if the clean scene is not activating RF.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 36.0859 | 3.91907 | 3.39034 | 0.900 | 5.133e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 36.0858 | 3.91903 | 3.39035 | 0.900 | 2.383e-14 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 38.8071 | 4.75747 | 3.28605 | 0.900 | 2.353e-14 | 3.000e-18 | 3.825e+00 |
| CKF+VelOC-like-15D | 1 | 38.8072 | 4.75749 | 3.28604 | 0.900 | 4.689e-15 | 3.000e-18 | 3.825e+00 |
| RF-SUF+PosOC-15D | 1 | 41.4875 | 4.50104 | 2.88729 | 0.917 | 1.319e-14 | 3.703e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 37.5438 | 4.21228 | 3.12021 | 0.917 | 1.848e-14 | 1.056e+02 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 36.0859 | 3.91907 |
| RF-SUF-only-15D | 36.0858 | 3.91903 |
| RF-SUF+VelOC-like-15D | 38.8071 | 4.75747 |
| CKF+VelOC-like-15D | 38.8072 | 4.75749 |
| RF-SUF+PosOC-15D | 41.4875 | 4.50104 |
| RF-SUF+GeomOC-15D | 37.5438 | 4.21228 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.6503 | 1.57965 | 0.997 | 1.000 |
| RF-SUF-only-15D | 2.65027 | 1.57961 | 0.997 | 1.000 |
| RF-SUF+VelOC-like-15D | 2.6415 | 1.28982 | 0.997 | 1.000 |
| CKF+VelOC-like-15D | 2.64149 | 1.28983 | 0.997 | 1.000 |
| RF-SUF+PosOC-15D | 1.91094 | 1.28333 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 2.42878 | 1.4093 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.232e-02 / 7.232e-02 | 1.854e-01 / 1.854e-01 | 9.514e-02 / 9.514e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.232e-02 / 7.232e-02 | 1.854e-01 / 1.854e-01 | 9.514e-02 / 9.514e-02 | 0.500 | -0.000 |
| RF-SUF+VelOC-like-15D | 7.066e-02 / 7.067e-02 | 1.861e-01 / 1.861e-01 | 9.200e-02 / 9.200e-02 | 0.467 | -0.000 |
| CKF+VelOC-like-15D | 7.067e-02 / 7.067e-02 | 1.861e-01 / 1.861e-01 | 9.200e-02 / 9.200e-02 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 7.265e-02 / 7.265e-02 | 1.908e-01 / 1.908e-01 | 8.208e-02 / 8.208e-02 | 0.467 | -0.000 |
| RF-SUF+GeomOC-15D | 7.266e-02 / 7.266e-02 | 1.484e-01 / 1.484e-01 | 9.353e-02 / 9.353e-02 | 0.483 | -0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+VelOC-like-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| CKF+VelOC-like-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `VelOC-like` is included only as a covariance-compensation control; `rho/theta/phi` has no direct Doppler/range-rate channel, so it is not original RF-OC evidence by itself.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
