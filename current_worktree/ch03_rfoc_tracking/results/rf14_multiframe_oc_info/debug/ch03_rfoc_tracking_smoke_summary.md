# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-06 14:25:10`
- Scenario: `rf14_multiframe_oc_info` - RF14-A multi-frame information OC on RF10
- Phase: `debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: RF10 S-turn range+Doppler with multi-frame information OC variants
- Measurement: single range+Doppler radar `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[18.00, 52.00] s`

- Radar outage windows: `[22 29;42 46] s`

Design: Start from RF10 range+Doppler, but add RF-SUF+MultiFrameOC and CKF+MultiFrameOC-like controls whose OC weights use a sliding memory of Fisher information and update energy instead of a single-update H/R/K snapshot.

Hypothesis: If RF10 has a real RF-SUF point-cloud mechanism but the existing OC weights are too local, a conservative multi-frame information OC may turn the RF10 K-statistics clue into a separable RMSE or consistency signal.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 182.513 | 10.8195 | 0.96743 | 1.000 | 5.455e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 168.76 | 9.38572 | 1.04251 | 1.000 | 6.028e-06 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 169.326 | 9.22148 | 0.667374 | 1.000 | 5.527e-06 | 3.000e-18 | 3.143e+00 |
| CKF+VelOC-like-15D | 1 | 197.544 | 10.0878 | 0.757022 | 1.000 | 4.334e-15 | 3.000e-18 | 3.982e+00 |
| RF-SUF+WeakVelOC-15D | 1 | 167.972 | 9.06656 | 0.737385 | 1.000 | 6.344e-06 | 3.000e-18 | 6.077e-01 |
| CKF+WeakVelOC-15D | 1 | 196.847 | 10.6226 | 0.870971 | 1.000 | 5.672e-15 | 3.000e-18 | 6.958e-01 |
| RF-SUF+IndirectOC-15D | 1 | 171.481 | 8.93257 | 0.742148 | 1.000 | 6.068e-06 | 3.000e-18 | 6.746e-01 |
| CKF+IndirectOC-15D | 1 | 188.449 | 10.4668 | 0.870395 | 1.000 | 6.276e-15 | 3.000e-18 | 7.223e-01 |
| RF-SUF+PosOC-15D | 1 | 161.321 | 9.47069 | 0.520852 | 1.000 | 4.421e-06 | 1.944e+03 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 196.224 | 11.0842 | 0.49928 | 1.000 | 4.732e-06 | 1.679e+03 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 1 | 175.268 | 9.4952 | 0.602956 | 1.000 | 4.643e-06 | 2.277e+03 | 4.130e+00 |
| CKF+PaperPVOC-15D | 1 | 210.83 | 10.6809 | 0.677969 | 1.000 | 4.986e-15 | 2.437e+03 | 4.779e+00 |
| RF-SUF+NonPVOC-15D | 1 | 190.508 | 9.2559 | 0.743327 | 1.000 | 5.861e-06 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 210.228 | 11.6978 | 0.876643 | 1.000 | 4.865e-15 | 3.000e-18 | 3.000e-18 |
| RF-SUF+MultiFrameOC-15D | 1 | 166.641 | 9.25519 | 0.666428 | 1.000 | 6.016e-06 | 3.000e-18 | 1.062e+00 |
| CKF+MultiFrameOC-like-15D | 1 | 187.732 | 10.2367 | 0.804827 | 1.000 | 6.403e-15 | 3.000e-18 | 1.181e+00 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 180.35 | 11.3557 |
| RF-SUF-only-15D | 163.267 | 9.33828 |
| RF-SUF+VelOC-like-15D | 157.071 | 8.35392 |
| CKF+VelOC-like-15D | 199.412 | 10.0324 |
| RF-SUF+WeakVelOC-15D | 154.784 | 8.23571 |
| CKF+WeakVelOC-15D | 192.238 | 10.8422 |
| RF-SUF+IndirectOC-15D | 159.637 | 8.17997 |
| CKF+IndirectOC-15D | 184.814 | 10.7046 |
| RF-SUF+PosOC-15D | 144.511 | 8.681 |
| RF-SUF+GeomOC-15D | 164.107 | 9.93314 |
| RF-SUF+PaperPVOC-15D | 157.974 | 8.71035 |
| CKF+PaperPVOC-15D | 200.971 | 10.6898 |
| RF-SUF+NonPVOC-15D | 174.148 | 8.63631 |
| CKF+NonPVOC-15D | 206.448 | 12.3519 |
| RF-SUF+MultiFrameOC-15D | 150.398 | 8.22279 |
| CKF+MultiFrameOC-like-15D | 182.581 | 10.251 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 1.18858 | 1.51305 | 1.000 | 1.000 |
| RF-SUF-only-15D | 1.30019 | 1.27452 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 1.5892 | 1.12672 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 1.10084 | 1.14273 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 1.55523 | 1.22657 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | 1.13605 | 1.39066 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 1.46301 | 1.12254 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | 1.05137 | 1.26178 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 1.22767 | 1.04799 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 1.25676 | 1.21317 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 1.43023 | 1.24945 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 1.1882 | 1.35533 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 1.48696 | 1.26649 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 1.27391 | 1.68648 | 1.000 | 1.000 |
| RF-SUF+MultiFrameOC-15D | 1.39194 | 1.18297 | 1.000 | 1.000 |
| CKF+MultiFrameOC-like-15D | 1.05765 | 1.21963 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1.221e+00 / 1.221e+00 | 4.149e-02 / 4.149e-02 | 2.450e-01 / 2.450e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 7.280e-01 / 1.366e+00 | 1.738e-01 / 3.602e-02 | 2.000e-01 / 2.504e-01 | 0.557 | 0.201 |
| RF-SUF+VelOC-like-15D | 8.256e-01 / 1.407e+00 | 2.143e-01 / 3.031e-02 | 3.493e-01 / 2.354e-01 | 0.344 | -0.484 |
| CKF+VelOC-like-15D | 1.316e+00 / 1.316e+00 | 4.343e-02 / 4.343e-02 | 2.470e-01 / 2.470e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 7.976e-01 / 1.357e+00 | 2.275e-01 / 2.863e-02 | 4.019e-01 / 2.769e-01 | 0.361 | -0.451 |
| CKF+WeakVelOC-15D | 1.279e+00 / 1.279e+00 | 4.276e-02 / 4.276e-02 | 2.394e-01 / 2.394e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 9.021e-01 / 1.376e+00 | 2.057e-01 / 2.936e-02 | 3.719e-01 / 2.768e-01 | 0.361 | -0.344 |
| CKF+IndirectOC-15D | 1.291e+00 / 1.291e+00 | 4.251e-02 / 4.251e-02 | 2.467e-01 / 2.467e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 1.087e+00 / 1.337e+00 | 5.570e-02 / 3.247e-02 | 1.699e-01 / 1.778e-01 | 0.525 | 0.045 |
| RF-SUF+GeomOC-15D | 1.031e+00 / 1.254e+00 | 5.944e-02 / 3.081e-02 | 2.133e-01 / 2.169e-01 | 0.443 | 0.017 |
| RF-SUF+PaperPVOC-15D | 7.281e-01 / 1.234e+00 | 2.040e-01 / 2.938e-02 | 4.258e-01 / 2.757e-01 | 0.279 | -0.545 |
| CKF+PaperPVOC-15D | 1.212e+00 / 1.212e+00 | 3.715e-02 / 3.715e-02 | 2.083e-01 / 2.083e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 8.297e-01 / 1.320e+00 | 2.767e-01 / 2.910e-02 | 4.852e-01 / 2.730e-01 | 0.393 | -0.777 |
| CKF+NonPVOC-15D | 1.248e+00 / 1.248e+00 | 4.271e-02 / 4.271e-02 | 2.567e-01 / 2.567e-01 | 0.000 | 0.000 |
| RF-SUF+MultiFrameOC-15D | 1.030e+00 / 1.376e+00 | 6.574e-02 / 2.917e-02 | 2.147e-01 / 2.563e-01 | 0.590 | 0.162 |
| CKF+MultiFrameOC-like-15D | 1.317e+00 / 1.317e+00 | 4.074e-02 / 4.074e-02 | 2.415e-01 / 2.415e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 2.981e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 2.124e-01 | 1.813e-01 | 2.669e-01 | 1.469e-01 | 2.583e-01 |
| RF-SUF+VelOC-like-15D | 9.898e-02 | 9.500e-02 | 2.311e-01 | 2.123e-01 | 3.005e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.187e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 1.327e-01 | 1.307e-01 | 2.255e-01 | 2.296e-01 | 4.658e-01 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.428e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 1.353e-01 | 1.272e-01 | 1.920e-01 | 2.006e-01 | 3.573e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 1.702e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 2.855e-01 | 8.107e-02 | 1.053e-01 | 4.577e-02 | 2.035e-01 |
| RF-SUF+GeomOC-15D | 7.653e-02 | 6.838e-02 | 9.517e-02 | 5.312e-02 | 1.618e-01 |
| RF-SUF+PaperPVOC-15D | 1.904e-01 | 1.841e-01 | 2.150e-01 | 2.049e-01 | 3.276e-01 |
| CKF+PaperPVOC-15D | 0.000e+00 | 2.155e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 1.853e-01 | 1.786e-01 | 2.031e-01 | 2.736e-01 | 5.709e-01 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.022e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+MultiFrameOC-15D | 1.074e-01 | 1.030e-01 | 1.421e-01 | 6.273e-02 | 2.133e-01 |
| CKF+MultiFrameOC-like-15D | 0.000e+00 | 1.402e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 6.953e-03 | 1.562e+00 | 4.492e+03 | 6.400e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 6.950e-03 | 1.562e+00 | 4.630e+03 | 6.400e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 6.961e-03 | 1.562e+00 | 4.622e+03 | 6.400e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 6.957e-03 | 1.562e+00 | 4.638e+03 | 6.400e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 6.952e-03 | 1.562e+00 | 4.613e+03 | 6.400e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 6.951e-03 | 1.562e+00 | 4.588e+03 | 6.400e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 6.945e-03 | 1.562e+00 | 4.622e+03 | 6.400e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 6.954e-03 | 1.562e+00 | 4.521e+03 | 6.400e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 7.002e-03 | 1.562e+00 | 4.459e+03 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 6.993e-03 | 1.562e+00 | 4.081e+03 | 6.400e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 7.001e-03 | 1.562e+00 | 4.459e+03 | 6.400e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 6.990e-03 | 1.562e+00 | 4.508e+03 | 6.400e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 6.948e-03 | 1.562e+00 | 4.878e+03 | 6.400e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 6.964e-03 | 1.562e+00 | 4.524e+03 | 6.400e-01 |
| RF-SUF+MultiFrameOC-15D | 2.000 | 1.000 | 6.961e-03 | 1.562e+00 | 4.480e+03 | 6.400e-01 |
| CKF+MultiFrameOC-like-15D | 2.000 | 1.000 | 6.960e-03 | 1.562e+00 | 4.545e+03 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- RF14-A adds MultiFrameOC variants: OC weights use a sliding memory of Fisher information and update energy, with CKF+MultiFrameOC-like retained as the attribution control.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
