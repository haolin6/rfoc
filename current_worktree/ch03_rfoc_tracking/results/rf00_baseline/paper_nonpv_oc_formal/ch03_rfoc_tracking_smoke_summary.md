# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-03 17:10:04`
- Scenario: `rf00_baseline` - RF00 current baseline
- Phase: `paper_nonpv_oc_formal`
- MC runs: `50`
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
| CKF-15D | 50 | 49.4749 | 4.70606 | 3.0034 | 0.950 | 7.227e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 50 | 49.4749 | 4.70605 | 3.0034 | 0.950 | 3.674e-08 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 50 | 50.2168 | 5.09467 | 2.87842 | 0.957 | 3.674e-08 | 3.000e-18 | 3.825e+00 |
| CKF+VelOC-like-15D | 50 | 50.2168 | 5.09467 | 2.87841 | 0.957 | 6.138e-15 | 3.000e-18 | 3.825e+00 |
| RF-SUF+WeakVelOC-15D | 50 | 49.4485 | 4.70857 | 2.97693 | 0.951 | 3.674e-08 | 3.000e-18 | 2.940e-01 |
| CKF+WeakVelOC-15D | 50 | 49.4485 | 4.70858 | 2.97693 | 0.951 | 7.964e-15 | 3.000e-18 | 2.939e-01 |
| RF-SUF+IndirectOC-15D | 50 | 49.4486 | 4.70857 | 2.97342 | 0.952 | 6.999e-08 | 3.000e-18 | 2.970e-01 |
| CKF+IndirectOC-15D | 50 | 49.4486 | 4.70858 | 2.97342 | 0.952 | 6.777e-15 | 3.000e-18 | 2.970e-01 |
| RF-SUF+PosOC-15D | 50 | 51.2134 | 5.31354 | 2.62877 | 0.971 | 3.212e-08 | 3.686e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 50 | 49.7528 | 4.92283 | 2.8007 | 0.962 | 4.587e-08 | 1.058e+02 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 50 | 52.4981 | 5.0675 | 2.50579 | 0.978 | 4.185e-08 | 4.987e+02 | 2.982e+00 |
| CKF+PaperPVOC-15D | 50 | 52.4981 | 5.06752 | 2.50578 | 0.978 | 6.924e-15 | 4.987e+02 | 2.982e+00 |
| RF-SUF+NonPVOC-15D | 50 | 49.4694 | 4.70531 | 2.99393 | 0.951 | 6.503e-08 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 50 | 49.4694 | 4.70531 | 2.99394 | 0.951 | 7.429e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 49.4749 | 4.70606 |
| RF-SUF-only-15D | 49.4749 | 4.70605 |
| RF-SUF+VelOC-like-15D | 50.2168 | 5.09467 |
| CKF+VelOC-like-15D | 50.2168 | 5.09467 |
| RF-SUF+WeakVelOC-15D | 49.4485 | 4.70857 |
| CKF+WeakVelOC-15D | 49.4485 | 4.70858 |
| RF-SUF+IndirectOC-15D | 49.4486 | 4.70857 |
| CKF+IndirectOC-15D | 49.4486 | 4.70858 |
| RF-SUF+PosOC-15D | 51.2134 | 5.31354 |
| RF-SUF+GeomOC-15D | 49.7528 | 4.92283 |
| RF-SUF+PaperPVOC-15D | 52.4981 | 5.0675 |
| CKF+PaperPVOC-15D | 52.4981 | 5.06752 |
| RF-SUF+NonPVOC-15D | 49.4694 | 4.70531 |
| CKF+NonPVOC-15D | 49.4694 | 4.70531 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 3.28576 | 3.41811 | 0.930 | 0.930 |
| RF-SUF-only-15D | 3.28578 | 3.41784 | 0.930 | 0.930 |
| RF-SUF+VelOC-like-15D | 2.59788 | 1.39315 | 0.964 | 0.995 |
| CKF+VelOC-like-15D | 2.59786 | 1.39317 | 0.964 | 0.995 |
| RF-SUF+WeakVelOC-15D | 3.07524 | 2.60963 | 0.942 | 0.971 |
| CKF+WeakVelOC-15D | 3.07522 | 2.60985 | 0.942 | 0.971 |
| RF-SUF+IndirectOC-15D | 3.05958 | 2.56301 | 0.943 | 0.973 |
| CKF+IndirectOC-15D | 3.05956 | 2.56317 | 0.943 | 0.973 |
| RF-SUF+PosOC-15D | 1.7385 | 1.85557 | 0.992 | 0.993 |
| RF-SUF+GeomOC-15D | 2.38412 | 2.26819 | 0.970 | 0.986 |
| RF-SUF+PaperPVOC-15D | 1.58661 | 2.27232 | 0.996 | 0.989 |
| CKF+PaperPVOC-15D | 1.58659 | 2.27249 | 0.996 | 0.989 |
| RF-SUF+NonPVOC-15D | 3.22895 | 3.20123 | 0.935 | 0.941 |
| CKF+NonPVOC-15D | 3.22892 | 3.20134 | 0.935 | 0.941 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.124e-02 / 7.124e-02 | 1.761e-01 / 1.761e-01 | 8.840e-02 / 8.840e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.124e-02 / 7.124e-02 | 1.761e-01 / 1.761e-01 | 8.840e-02 / 8.840e-02 | 0.491 | -0.000 |
| RF-SUF+VelOC-like-15D | 7.120e-02 / 7.120e-02 | 1.760e-01 / 1.760e-01 | 8.567e-02 / 8.567e-02 | 0.477 | -0.000 |
| CKF+VelOC-like-15D | 7.120e-02 / 7.120e-02 | 1.760e-01 / 1.760e-01 | 8.567e-02 / 8.567e-02 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 7.123e-02 / 7.124e-02 | 1.766e-01 / 1.766e-01 | 8.819e-02 / 8.819e-02 | 0.488 | -0.000 |
| CKF+WeakVelOC-15D | 7.124e-02 / 7.124e-02 | 1.766e-01 / 1.766e-01 | 8.819e-02 / 8.819e-02 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 7.123e-02 / 7.124e-02 | 1.748e-01 / 1.748e-01 | 8.823e-02 / 8.823e-02 | 0.488 | -0.000 |
| CKF+IndirectOC-15D | 7.124e-02 / 7.124e-02 | 1.748e-01 / 1.748e-01 | 8.823e-02 / 8.823e-02 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 7.109e-02 / 7.110e-02 | 1.821e-01 / 1.821e-01 | 7.685e-02 / 7.685e-02 | 0.467 | -0.000 |
| RF-SUF+GeomOC-15D | 7.127e-02 / 7.127e-02 | 1.416e-01 / 1.416e-01 | 8.723e-02 / 8.723e-02 | 0.486 | -0.000 |
| RF-SUF+PaperPVOC-15D | 7.114e-02 / 7.115e-02 | 1.836e-01 / 1.836e-01 | 7.065e-02 / 7.065e-02 | 0.473 | -0.000 |
| CKF+PaperPVOC-15D | 7.115e-02 / 7.115e-02 | 1.836e-01 / 1.836e-01 | 7.065e-02 / 7.065e-02 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 7.117e-02 / 7.117e-02 | 1.740e-01 / 1.740e-01 | 8.836e-02 / 8.836e-02 | 0.490 | -0.000 |
| CKF+NonPVOC-15D | 7.117e-02 / 7.117e-02 | 1.740e-01 / 1.740e-01 | 8.836e-02 / 8.836e-02 | 0.000 | 0.000 |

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
