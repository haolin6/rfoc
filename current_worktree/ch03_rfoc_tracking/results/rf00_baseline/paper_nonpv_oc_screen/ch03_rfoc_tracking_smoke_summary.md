# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-03 17:07:37`
- Scenario: `rf00_baseline` - RF00 current baseline
- Phase: `paper_nonpv_oc_screen`
- MC runs: `10`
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
| CKF-15D | 10 | 54.6819 | 4.42948 | 3.03928 | 0.948 | 7.227e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 10 | 54.6819 | 4.42948 | 3.03928 | 0.948 | 3.417e-08 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 10 | 55.296 | 4.90463 | 2.87157 | 0.960 | 3.417e-08 | 3.000e-18 | 3.825e+00 |
| CKF+VelOC-like-15D | 10 | 55.296 | 4.90463 | 2.87156 | 0.960 | 5.279e-15 | 3.000e-18 | 3.825e+00 |
| RF-SUF+WeakVelOC-15D | 10 | 54.6279 | 4.43463 | 3.00408 | 0.950 | 3.417e-08 | 3.000e-18 | 2.939e-01 |
| CKF+WeakVelOC-15D | 10 | 54.6279 | 4.43463 | 3.00407 | 0.950 | 6.627e-15 | 3.000e-18 | 2.939e-01 |
| RF-SUF+IndirectOC-15D | 10 | 54.6186 | 4.43469 | 2.99932 | 0.950 | 6.999e-08 | 3.000e-18 | 2.969e-01 |
| CKF+IndirectOC-15D | 10 | 54.6186 | 4.4347 | 2.99932 | 0.950 | 5.812e-15 | 3.000e-18 | 2.969e-01 |
| RF-SUF+PosOC-15D | 10 | 55.8786 | 4.62403 | 2.61322 | 0.972 | 1.771e-08 | 3.703e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 10 | 54.7856 | 4.48384 | 2.81292 | 0.962 | 2.471e-08 | 1.058e+02 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 10 | 57.1673 | 4.59824 | 2.4925 | 0.978 | 3.185e-08 | 5.004e+02 | 2.982e+00 |
| CKF+PaperPVOC-15D | 10 | 57.1673 | 4.59824 | 2.49248 | 0.978 | 6.829e-15 | 5.004e+02 | 2.982e+00 |
| RF-SUF+NonPVOC-15D | 10 | 54.6655 | 4.43066 | 3.02532 | 0.950 | 6.503e-08 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 10 | 54.6655 | 4.43066 | 3.02532 | 0.950 | 7.429e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 54.6819 | 4.42948 |
| RF-SUF-only-15D | 54.6819 | 4.42948 |
| RF-SUF+VelOC-like-15D | 55.296 | 4.90463 |
| CKF+VelOC-like-15D | 55.296 | 4.90463 |
| RF-SUF+WeakVelOC-15D | 54.6279 | 4.43463 |
| CKF+WeakVelOC-15D | 54.6279 | 4.43463 |
| RF-SUF+IndirectOC-15D | 54.6186 | 4.43469 |
| CKF+IndirectOC-15D | 54.6186 | 4.4347 |
| RF-SUF+PosOC-15D | 55.8786 | 4.62403 |
| RF-SUF+GeomOC-15D | 54.7856 | 4.48384 |
| RF-SUF+PaperPVOC-15D | 57.1673 | 4.59824 |
| CKF+PaperPVOC-15D | 57.1673 | 4.59824 |
| RF-SUF+NonPVOC-15D | 54.6655 | 4.43066 |
| CKF+NonPVOC-15D | 54.6655 | 4.43066 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 3.79256 | 4.16144 | 0.876 | 0.863 |
| RF-SUF-only-15D | 3.79258 | 4.16144 | 0.876 | 0.863 |
| RF-SUF+VelOC-like-15D | 2.86308 | 1.37938 | 0.955 | 1.000 |
| CKF+VelOC-like-15D | 2.86306 | 1.37938 | 0.955 | 1.000 |
| RF-SUF+WeakVelOC-15D | 3.51459 | 2.93742 | 0.897 | 0.942 |
| CKF+WeakVelOC-15D | 3.51457 | 2.93743 | 0.897 | 0.942 |
| RF-SUF+IndirectOC-15D | 3.49509 | 2.90071 | 0.899 | 0.945 |
| CKF+IndirectOC-15D | 3.49507 | 2.90072 | 0.899 | 0.945 |
| RF-SUF+PosOC-15D | 1.86162 | 1.5183 | 0.991 | 1.000 |
| RF-SUF+GeomOC-15D | 2.74432 | 2.40119 | 0.938 | 0.977 |
| RF-SUF+PaperPVOC-15D | 1.71199 | 2.17635 | 0.997 | 0.991 |
| CKF+PaperPVOC-15D | 1.71197 | 2.17635 | 0.997 | 0.991 |
| RF-SUF+NonPVOC-15D | 3.72938 | 3.94196 | 0.888 | 0.880 |
| CKF+NonPVOC-15D | 3.72936 | 3.94196 | 0.888 | 0.880 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.338e-02 / 7.338e-02 | 1.787e-01 / 1.787e-01 | 9.010e-02 / 9.010e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.338e-02 / 7.338e-02 | 1.787e-01 / 1.787e-01 | 9.010e-02 / 9.010e-02 | 0.478 | -0.000 |
| RF-SUF+VelOC-like-15D | 7.350e-02 / 7.350e-02 | 1.786e-01 / 1.786e-01 | 8.703e-02 / 8.703e-02 | 0.453 | -0.000 |
| CKF+VelOC-like-15D | 7.350e-02 / 7.350e-02 | 1.786e-01 / 1.786e-01 | 8.703e-02 / 8.703e-02 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 7.340e-02 / 7.340e-02 | 1.792e-01 / 1.792e-01 | 8.984e-02 / 8.984e-02 | 0.482 | -0.000 |
| CKF+WeakVelOC-15D | 7.340e-02 / 7.340e-02 | 1.792e-01 / 1.792e-01 | 8.984e-02 / 8.984e-02 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 7.342e-02 / 7.342e-02 | 1.773e-01 / 1.773e-01 | 8.988e-02 / 8.988e-02 | 0.480 | -0.000 |
| CKF+IndirectOC-15D | 7.342e-02 / 7.342e-02 | 1.773e-01 / 1.773e-01 | 8.988e-02 / 8.988e-02 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 7.307e-02 / 7.307e-02 | 1.846e-01 / 1.846e-01 | 7.830e-02 / 7.830e-02 | 0.475 | -0.000 |
| RF-SUF+GeomOC-15D | 7.334e-02 / 7.334e-02 | 1.441e-01 / 1.441e-01 | 8.869e-02 / 8.869e-02 | 0.493 | -0.000 |
| RF-SUF+PaperPVOC-15D | 7.321e-02 / 7.322e-02 | 1.862e-01 / 1.862e-01 | 7.201e-02 / 7.201e-02 | 0.462 | -0.000 |
| CKF+PaperPVOC-15D | 7.322e-02 / 7.322e-02 | 1.862e-01 / 1.862e-01 | 7.201e-02 / 7.201e-02 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 7.331e-02 / 7.331e-02 | 1.765e-01 / 1.765e-01 | 9.006e-02 / 9.006e-02 | 0.467 | -0.000 |
| CKF+NonPVOC-15D | 7.331e-02 / 7.331e-02 | 1.765e-01 / 1.765e-01 | 9.006e-02 / 9.006e-02 | 0.000 | 0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.376e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.376e+03 | Inf |
| RF-SUF+VelOC-like-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| CKF+VelOC-like-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| RF-SUF+WeakVelOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| CKF+WeakVelOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| RF-SUF+IndirectOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| CKF+IndirectOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.376e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| RF-SUF+PaperPVOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| CKF+PaperPVOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| RF-SUF+NonPVOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.376e+03 | Inf |
| CKF+NonPVOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.376e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `VelOC-like` is included only as a covariance-compensation control; `rho/theta/phi` has no direct Doppler/range-rate channel, so it is not original RF-OC evidence by itself.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
