# CH03 RF-OC Tracking Smoke

- Created at: `2026-07-05 11:52:35`
- Scenario: `rf12_local_positive_window` - RF12 local positive range+Doppler window
- Phase: `debug`
- MC runs: `1`
- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`
- Motion: RF10 local positive approach window with SAR-like range+Doppler only
- Measurement: single range+Doppler radar `range+Doppler`
- Radar position: `[0.000, 0.000, 0.000]^T`

- Reference samples: `256` antithetic Gaussian pairs, sample-cov normalization `1`

- Stress window: `[0.00, 13.00] s`

Design: Start from the RF10 trajectory state at t=4.8 s and keep the same S-turn acceleration phase, so the shortened run emphasizes the RF10 9.6-14.4 s positive K-gain approach geometry while avoiding the later 20.8-30.4 s negative-response segment.

Hypothesis: If RF10 is limited by a mixture of positive and negative update geometries, isolating the positive approach window should push RF-SUF-only K_better_fraction beyond the 0.60 screen line.

## Summary Table

| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1 | 253.506 | 13.5986 | 1.06029 | 1.000 | 3.478e-15 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 1 | 254.838 | 13.5666 | 0.937408 | 1.000 | 2.374e-06 | 0.000e+00 | 0.000e+00 |
| RF-SUF+VelOC-like-15D | 1 | 259.908 | 13.9453 | 0.929901 | 1.000 | 2.281e-06 | 3.000e-18 | 2.773e+00 |
| CKF+VelOC-like-15D | 1 | 259.568 | 14.063 | 1.00359 | 1.000 | 5.940e-15 | 3.000e-18 | 3.315e+00 |
| RF-SUF+WeakVelOC-15D | 1 | 257.528 | 13.7175 | 1.02044 | 1.000 | 2.435e-06 | 3.000e-18 | 6.082e-01 |
| CKF+WeakVelOC-15D | 1 | 254.951 | 13.7032 | 1.04393 | 1.000 | 4.661e-15 | 3.000e-18 | 6.369e-01 |
| RF-SUF+IndirectOC-15D | 1 | 256.09 | 13.6793 | 0.852149 | 1.000 | 2.287e-06 | 3.000e-18 | 4.295e-01 |
| CKF+IndirectOC-15D | 1 | 255.403 | 13.7169 | 1.04034 | 1.000 | 4.545e-15 | 3.000e-18 | 6.165e-01 |
| RF-SUF+PosOC-15D | 1 | 257.613 | 13.9985 | 0.796456 | 1.000 | 2.369e-06 | 9.790e+02 | 3.000e-18 |
| RF-SUF+GeomOC-15D | 1 | 255.238 | 13.7916 | 0.832478 | 1.000 | 2.339e-06 | 6.113e+02 | 3.000e-18 |
| RF-SUF+PaperPVOC-15D | 1 | 262.32 | 14.3387 | 0.812717 | 1.000 | 2.054e-06 | 1.141e+03 | 2.881e+00 |
| CKF+PaperPVOC-15D | 1 | 263.486 | 14.3781 | 0.849624 | 1.000 | 5.602e-15 | 1.215e+03 | 3.088e+00 |
| RF-SUF+NonPVOC-15D | 1 | 252.567 | 13.41 | 1.03291 | 1.000 | 2.595e-06 | 3.000e-18 | 3.000e-18 |
| CKF+NonPVOC-15D | 1 | 251.818 | 13.5133 | 1.04616 | 1.000 | 6.393e-15 | 3.000e-18 | 3.000e-18 |

## Stress-Window RMSE

| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |
| --- | ---: | ---: |
| CKF-15D | 253.506 | 13.5986 |
| RF-SUF-only-15D | 254.838 | 13.5666 |
| RF-SUF+VelOC-like-15D | 259.908 | 13.9453 |
| CKF+VelOC-like-15D | 259.568 | 14.063 |
| RF-SUF+WeakVelOC-15D | 257.528 | 13.7175 |
| CKF+WeakVelOC-15D | 254.951 | 13.7032 |
| RF-SUF+IndirectOC-15D | 256.09 | 13.6793 |
| CKF+IndirectOC-15D | 255.403 | 13.7169 |
| RF-SUF+PosOC-15D | 257.613 | 13.9985 |
| RF-SUF+GeomOC-15D | 255.238 | 13.7916 |
| RF-SUF+PaperPVOC-15D | 262.32 | 14.3387 |
| CKF+PaperPVOC-15D | 263.486 | 14.3781 |
| RF-SUF+NonPVOC-15D | 252.567 | 13.41 |
| CKF+NonPVOC-15D | 251.818 | 13.5133 |

## NEES / Coverage

| Algorithm | pos NEES | vel NEES | pos 95% coverage | vel 95% coverage |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 3.00197 | 3.20935 | 1.000 | 1.000 |
| RF-SUF-only-15D | 3.10574 | 3.23379 | 1.000 | 1.000 |
| RF-SUF+VelOC-like-15D | 2.92534 | 3.00103 | 1.000 | 1.000 |
| CKF+VelOC-like-15D | 2.88869 | 3.01802 | 1.000 | 1.000 |
| RF-SUF+WeakVelOC-15D | 3.08072 | 3.13709 | 1.000 | 1.000 |
| CKF+WeakVelOC-15D | 2.95262 | 3.11066 | 1.000 | 1.000 |
| RF-SUF+IndirectOC-15D | 3.11087 | 3.16819 | 1.000 | 1.000 |
| CKF+IndirectOC-15D | 2.97225 | 3.124 | 1.000 | 1.000 |
| RF-SUF+PosOC-15D | 2.86501 | 3.10187 | 1.000 | 1.000 |
| RF-SUF+GeomOC-15D | 2.78961 | 3.03559 | 1.000 | 1.000 |
| RF-SUF+PaperPVOC-15D | 3.14802 | 3.38914 | 1.000 | 1.000 |
| CKF+PaperPVOC-15D | 3.0638 | 3.3645 | 1.000 | 1.000 |
| RF-SUF+NonPVOC-15D | 3.05305 | 3.10318 | 1.000 | 1.000 |
| CKF+NonPVOC-15D | 2.96938 | 3.13189 | 1.000 | 1.000 |

## RF Reference Diagnostic

| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 1.254e+00 / 1.254e+00 | 6.108e-02 / 6.108e-02 | 3.468e-01 / 3.468e-01 | 0.000 | 0.000 |
| RF-SUF-only-15D | 1.173e+00 / 1.301e+00 | 5.031e-02 / 5.313e-02 | 2.701e-01 / 4.628e-01 | 0.438 | 0.416 |
| RF-SUF+VelOC-like-15D | 1.282e+00 / 1.336e+00 | 6.024e-02 / 6.202e-02 | 2.660e-01 / 3.510e-01 | 0.375 | 0.242 |
| CKF+VelOC-like-15D | 1.315e+00 / 1.315e+00 | 6.701e-02 / 6.701e-02 | 2.793e-01 / 2.793e-01 | 0.000 | 0.000 |
| RF-SUF+WeakVelOC-15D | 1.283e+00 / 1.271e+00 | 5.750e-02 / 5.909e-02 | 3.543e-01 / 3.472e-01 | 0.250 | -0.020 |
| CKF+WeakVelOC-15D | 1.272e+00 / 1.272e+00 | 6.259e-02 / 6.259e-02 | 3.203e-01 / 3.203e-01 | 0.000 | 0.000 |
| RF-SUF+IndirectOC-15D | 1.129e+00 / 1.339e+00 | 4.816e-02 / 5.341e-02 | 2.205e-01 / 3.959e-01 | 0.562 | 0.443 |
| CKF+IndirectOC-15D | 1.275e+00 / 1.275e+00 | 6.272e-02 / 6.272e-02 | 3.135e-01 / 3.135e-01 | 0.000 | 0.000 |
| RF-SUF+PosOC-15D | 1.212e+00 / 1.243e+00 | 6.180e-02 / 6.413e-02 | 2.347e-01 / 2.885e-01 | 0.500 | 0.187 |
| RF-SUF+GeomOC-15D | 1.150e+00 / 1.180e+00 | 6.136e-02 / 6.467e-02 | 2.530e-01 / 3.246e-01 | 0.562 | 0.221 |
| RF-SUF+PaperPVOC-15D | 1.280e+00 / 1.287e+00 | 5.495e-02 / 6.133e-02 | 3.065e-01 / 2.917e-01 | 0.375 | -0.051 |
| CKF+PaperPVOC-15D | 1.249e+00 / 1.249e+00 | 6.860e-02 / 6.860e-02 | 2.647e-01 / 2.647e-01 | 0.000 | 0.000 |
| RF-SUF+NonPVOC-15D | 1.285e+00 / 1.271e+00 | 5.801e-02 / 5.924e-02 | 3.378e-01 / 3.778e-01 | 0.188 | 0.106 |
| CKF+NonPVOC-15D | 1.266e+00 / 1.266e+00 | 6.150e-02 / 6.150e-02 | 3.333e-01 / 3.333e-01 | 0.000 | 0.000 |

## RF Shape Diagnostic

| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000e+00 | 3.570e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF-only-15D | 9.754e-02 | 7.406e-02 | 5.476e-02 | 1.634e-02 | 2.534e-01 |
| RF-SUF+VelOC-like-15D | 7.272e-02 | 3.301e-02 | 2.645e-02 | 1.070e-02 | 1.824e-01 |
| CKF+VelOC-like-15D | 0.000e+00 | 1.478e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+WeakVelOC-15D | 6.430e-02 | 1.385e-02 | 9.004e-03 | 3.820e-03 | 9.476e-02 |
| CKF+WeakVelOC-15D | 0.000e+00 | 1.591e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+IndirectOC-15D | 7.883e-02 | 6.445e-02 | 8.507e-02 | 2.380e-02 | 2.525e-01 |
| CKF+IndirectOC-15D | 0.000e+00 | 2.011e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+PosOC-15D | 5.700e-02 | 2.187e-02 | 1.816e-02 | 8.540e-03 | 1.036e-01 |
| RF-SUF+GeomOC-15D | 1.671e+01 | 2.559e-02 | 1.836e-02 | 9.336e-03 | 1.266e-01 |
| RF-SUF+PaperPVOC-15D | 8.618e-02 | 1.884e-02 | 1.520e-02 | 8.835e-03 | 5.548e-02 |
| CKF+PaperPVOC-15D | 0.000e+00 | 1.945e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |
| RF-SUF+NonPVOC-15D | 4.805e-02 | 1.986e-02 | 8.921e-03 | 3.086e-03 | 8.526e-02 |
| CKF+NonPVOC-15D | 0.000e+00 | 2.388e-16 | 0.000e+00 | 0.000e+00 | 0.000e+00 |

## Fisher / pseudo-CRLB Proxy

| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 2.000 | 1.000 | 9.019e-03 | 1.562e+00 | 6.336e+02 | 6.400e-01 |
| RF-SUF-only-15D | 2.000 | 1.000 | 9.012e-03 | 1.562e+00 | 6.335e+02 | 6.400e-01 |
| RF-SUF+VelOC-like-15D | 2.000 | 1.000 | 8.939e-03 | 1.562e+00 | 6.351e+02 | 6.400e-01 |
| CKF+VelOC-like-15D | 2.000 | 1.000 | 8.905e-03 | 1.562e+00 | 6.354e+02 | 6.400e-01 |
| RF-SUF+WeakVelOC-15D | 2.000 | 1.000 | 8.992e-03 | 1.562e+00 | 6.337e+02 | 6.400e-01 |
| CKF+WeakVelOC-15D | 2.000 | 1.000 | 8.990e-03 | 1.562e+00 | 6.339e+02 | 6.400e-01 |
| RF-SUF+IndirectOC-15D | 2.000 | 1.000 | 8.984e-03 | 1.562e+00 | 6.335e+02 | 6.400e-01 |
| CKF+IndirectOC-15D | 2.000 | 1.000 | 8.985e-03 | 1.562e+00 | 6.341e+02 | 6.400e-01 |
| RF-SUF+PosOC-15D | 2.000 | 1.000 | 8.944e-03 | 1.562e+00 | 6.326e+02 | 6.400e-01 |
| RF-SUF+GeomOC-15D | 2.000 | 1.000 | 8.980e-03 | 1.562e+00 | 6.324e+02 | 6.400e-01 |
| RF-SUF+PaperPVOC-15D | 2.000 | 1.000 | 8.955e-03 | 1.562e+00 | 6.373e+02 | 6.400e-01 |
| CKF+PaperPVOC-15D | 2.000 | 1.000 | 8.948e-03 | 1.562e+00 | 6.375e+02 | 6.400e-01 |
| RF-SUF+NonPVOC-15D | 2.000 | 1.000 | 9.068e-03 | 1.562e+00 | 6.331e+02 | 6.400e-01 |
| CKF+NonPVOC-15D | 2.000 | 1.000 | 9.049e-03 | 1.562e+00 | 6.331e+02 | 6.400e-01 |

## Interpretation Boundary

- This run verifies that RF-SUF / RF-OC can be executed with radar `range+Doppler` measurements.
- `range+Doppler` removes the angle channels and is used here as a SAR-like measurement-statistics probe; it is not yet a full SAR matching-area scene.
- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.
