# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-03 17:06:38`
- Scenario: `rf00_baseline` - RF00 current baseline
- Phase: `paper_nonpv_oc_postcheck`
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
| RF-SUF+WeakVelOC-15D | 1 | 36.3803 | 3.97697 | 3.37706 | 0.900 | 2.362e-14 | 3.000e-18 | 2.940e-01 |
| CKF+WeakVelOC-15D | 1 | 36.3805 | 3.977 | 3.37706 | 0.900 | 5.518e-15 | 3.000e-18 | 2.940e-01 |
| RF-SUF+IndirectOC-15D | 1 | 36.4167 | 3.98215 | 3.37467 | 0.900 | 2.336e-14 | 3.000e-18 | 2.968e-01 |
| CKF+IndirectOC-15D | 1 | 36.4168 | 3.98219 | 3.37466 | 0.900 | 5.436e-15 | 3.000e-18 | 2.968e-01 |
| RF-SUF+PosOC-15D | 1 | 41.4875 | 4.50104 | 2.88729 | 0.917 | 1.319e-14 | 3.703e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 37.5438 | 4.21228 | 3.12021 | 0.917 | 1.848e-14 | 1.056e+02 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 1 | 43.5796 | 4.44857 | 2.75695 | 0.933 | 1.324e-14 | 5.005e+02 | 2.982e+00 |
| CKF+PaperPVOC-15D | 1 | 43.5797 | 4.44859 | 2.75693 | 0.933 | 5.075e-15 | 5.005e+02 | 2.982e+00 |
| RF-SUF+NonPVOC-15D | 1 | 36.1471 | 3.94352 | 3.38372 | 0.900 | 2.340e-14 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 36.1472 | 3.94355 | 3.38371 | 0.900 | 6.379e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 36.0859 | 3.91907 |
| RF-SUF-only-15D | 36.0858 | 3.91903 |
| RF-SUF+VelOC-like-15D | 38.8071 | 4.75747 |
| CKF+VelOC-like-15D | 38.8072 | 4.75749 |
| RF-SUF+WeakVelOC-15D | 36.3803 | 3.97697 |
| CKF+WeakVelOC-15D | 36.3805 | 3.977 |
| RF-SUF+IndirectOC-15D | 36.4167 | 3.98215 |
| CKF+IndirectOC-15D | 36.4168 | 3.98219 |
| RF-SUF+PosOC-15D | 41.4875 | 4.50104 |
| RF-SUF+GeomOC-15D | 37.5438 | 4.21228 |
| RF-SUF+PaperPVOC-15D | 43.5796 | 4.44857 |
| CKF+PaperPVOC-15D | 43.5797 | 4.44859 |
| RF-SUF+NonPVOC-15D | 36.1471 | 3.94352 |
| CKF+NonPVOC-15D | 36.1472 | 3.94355 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 2.6503 | 1.57965 | 0.997 | 1.000 |
| RF-SUF-only-15D | 2.65027 | 1.57961 | 0.997 | 1.000 |
| RF-SUF+VelOC-like-15D | 2.6415 | 1.28982 | 0.997 | 1.000 |
| CKF+VelOC-like-15D | 2.64149 | 1.28983 | 0.997 | 1.000 |
| RF-SUF+WeakVelOC-15D | 2.60664 | 1.4491 | 0.997 | 1.000 |
| CKF+WeakVelOC-15D | 2.60666 | 1.44912 | 0.997 | 1.000 |
| RF-SUF+IndirectOC-15D | 2.63148 | 1.45282 | 0.997 | 1.000 |
| CKF+IndirectOC-15D | 2.6315 | 1.45284 | 0.997 | 1.000 |
| RF-SUF+PosOC-15D | 1.91094 | 1.28333 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 2.42878 | 1.4093 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 1.79341 | 1.69519 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 1.79339 | 1.69521 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 2.67048 | 1.57275 | 0.997 | 1.000 |
| CKF+NonPVOC-15D | 2.6705 | 1.57279 | 0.997 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.232e-02 / 7.232e-02 | 1.854e-01 / 1.854e-01 | 9.514e-02 / 9.514e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.232e-02 / 7.232e-02 | 1.854e-01 / 1.854e-01 | 9.514e-02 / 9.514e-02 | 0.500 | -0.000 |
| RF-SUF+VelOC-like-15D | 7.066e-02 / 7.067e-02 | 1.861e-01 / 1.861e-01 | 9.200e-02 / 9.200e-02 | 0.467 | -0.000 |
| CKF+VelOC-like-15D | 7.067e-02 / 7.067e-02 | 1.861e-01 / 1.861e-01 | 9.200e-02 / 9.200e-02 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 7.210e-02 / 7.210e-02 | 1.862e-01 / 1.862e-01 | 9.488e-02 / 9.488e-02 | 0.483 | -0.000 |
| CKF+WeakVelOC-15D | 7.210e-02 / 7.210e-02 | 1.862e-01 / 1.862e-01 | 9.488e-02 / 9.488e-02 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 7.198e-02 / 7.198e-02 | 1.841e-01 / 1.841e-01 | 9.495e-02 / 9.495e-02 | 0.483 | -0.000 |
| CKF+IndirectOC-15D | 7.198e-02 / 7.198e-02 | 1.841e-01 / 1.841e-01 | 9.495e-02 / 9.495e-02 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 7.265e-02 / 7.265e-02 | 1.908e-01 / 1.908e-01 | 8.208e-02 / 8.208e-02 | 0.467 | -0.000 |
| RF-SUF+GeomOC-15D | 7.266e-02 / 7.266e-02 | 1.484e-01 / 1.484e-01 | 9.353e-02 / 9.353e-02 | 0.483 | -0.000 |
| RF-SUF+PaperPVOC-15D | 7.251e-02 / 7.252e-02 | 1.935e-01 / 1.935e-01 | 7.574e-02 / 7.574e-02 | 0.450 | -0.000 |
| CKF+PaperPVOC-15D | 7.252e-02 / 7.252e-02 | 1.935e-01 / 1.935e-01 | 7.574e-02 / 7.574e-02 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 7.203e-02 / 7.203e-02 | 1.827e-01 / 1.827e-01 | 9.510e-02 / 9.510e-02 | 0.483 | -0.000 |
| CKF+NonPVOC-15D | 7.203e-02 / 7.203e-02 | 1.827e-01 / 1.827e-01 | 9.510e-02 / 9.510e-02 | 0.000 | 0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+VelOC-like-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| CKF+VelOC-like-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+WeakVelOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| CKF+WeakVelOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+IndirectOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| CKF+IndirectOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+PaperPVOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| CKF+PaperPVOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| RF-SUF+NonPVOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |
| CKF+NonPVOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.375e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `VelOC-like` is included only as a covariance-compensation control; `rho/theta/phi` has no direct Doppler/range-rate channel, so it is not original RF-OC evidence by itself.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
