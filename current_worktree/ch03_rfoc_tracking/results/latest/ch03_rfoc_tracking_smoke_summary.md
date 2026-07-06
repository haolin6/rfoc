# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-02 02:07:57`
- MC runs: `5`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: CV truth with nominal INS mechanization
- Measurement: single radar `rho, theta, phi`
- Radar position: `[0.000, 0.000, 0.000]^T`

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 5 | 61.7974 | 4.20024 | 3.0392 | 0.940 | 2.700e-15 | 0.000e+00 |
| RF-SUF-only-15D | 5 | 61.7974 | 4.20022 | 3.03921 | 0.940 | 2.937e-14 | 0.000e+00 |
| RF-SUF+PosOC-15D | 5 | 62.7125 | 4.30419 | 2.58043 | 0.963 | 1.551e-14 | 3.708e+02 |
| RF-SUF+GeomOC-15D | 5 | 61.8355 | 4.15869 | 2.78447 | 0.960 | 2.051e-14 | 1.064e+02 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 4.3627 | 4.35498 | 0.832 | 0.829 |
| RF-SUF-only-15D | 4.36272 | 4.35498 | 0.832 | 0.829 |
| RF-SUF+PosOC-15D | 2.00991 | 1.355 | 0.993 | 1.000 |
| RF-SUF+GeomOC-15D | 3.06942 | 2.24216 | 0.917 | 0.967 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 7.303e-02 / 7.303e-02 | 1.764e-01 / 1.764e-01 | 9.069e-02 / 9.069e-02 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.303e-02 / 7.303e-02 | 1.764e-01 / 1.764e-01 | 9.069e-02 / 9.069e-02 | 0.487 | -0.000 |
| RF-SUF+PosOC-15D | 7.260e-02 / 7.261e-02 | 1.822e-01 / 1.822e-01 | 7.870e-02 / 7.870e-02 | 0.463 | -0.000 |
| RF-SUF+GeomOC-15D | 7.292e-02 / 7.292e-02 | 1.424e-01 / 1.424e-01 | 8.920e-02 / 8.920e-02 | 0.483 | -0.000 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| RF-SUF-only-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| RF-SUF+PosOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |
| RF-SUF+GeomOC-15D | 3.000 | 0.000 | 4.094e-03 | 0.000e+00 | 4.377e+03 | Inf |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `rho/theta/phi` measurements.
- `PosOC` replaces the old SAR `VelOC` because `rho/theta/phi` has no direct Doppler/range-rate channel.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
