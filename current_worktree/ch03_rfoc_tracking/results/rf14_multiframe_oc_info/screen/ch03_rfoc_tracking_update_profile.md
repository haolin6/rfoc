# CH03 RF-OC Update-Level Profile

- Scenario: `rf14_multiframe_oc_info` - RF14-A multi-frame information OC on RF10
- Phase: `screen`
- Focus algorithm: `RF-SUF-only-15D`

- Global reference diagnostic: `K_better_fraction=0.566`, `K_gain=0.116`

## Group Means

| Group | updates | mean K better fraction | mean per-update K gain | K used/std diff | range / m | abs rhodot / m/s | R trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| all updates | 61 | 0.566 | 0.069 | 2.819e-01 | 3707.551 | 137.815 | 4.006e+02 |
| stress window | 29 | 0.566 | 0.008 | 3.352e-01 | 3576.306 | 140.518 | 4.006e+02 |
| outage recovery | 12 | 0.567 | 0.032 | 3.422e-01 | 3984.898 | 161.061 | 4.006e+02 |

## Top K-Gain Updates

| update | time / s | stress | recovery | landmark idx | visible | switch | range / m | rhodot / m/s | fd / Hz | R trace | K better fraction | K gain | K diff |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 16 | 12.80 | 0 | 0 | NaN | NaN | 0 | 1997.587 | -120.993 | NaN | 4.006e+02 | 0.900 | 0.720 | 4.431e-01 |
| 14 | 11.20 | 0 | 0 | NaN | NaN | 0 | 2198.142 | -129.194 | NaN | 4.006e+02 | 0.800 | 0.669 | 3.050e-01 |
| 15 | 12.00 | 0 | 0 | NaN | NaN | 0 | 2096.241 | -125.472 | NaN | 4.006e+02 | 0.900 | 0.668 | 3.616e-01 |
| 13 | 10.40 | 0 | 0 | NaN | NaN | 0 | 2302.865 | -132.585 | NaN | 4.006e+02 | 0.900 | 0.643 | 2.559e-01 |
| 44 | 46.40 | 1 | 1 | NaN | NaN | 0 | 4997.411 | 179.783 | NaN | 4.006e+02 | 1.000 | 0.599 | 8.054e-01 |
| 17 | 13.60 | 0 | 0 | NaN | NaN | 0 | 1903.003 | -115.196 | NaN | 4.006e+02 | 0.700 | 0.579 | 3.389e-01 |
| 18 | 14.40 | 0 | 0 | NaN | NaN | 0 | 1813.798 | -107.434 | NaN | 4.006e+02 | 0.800 | 0.529 | 3.033e-01 |
| 12 | 9.60 | 0 | 0 | NaN | NaN | 0 | 2410.256 | -135.889 | NaN | 4.006e+02 | 0.600 | 0.510 | 2.252e-01 |

## Bottom K-Gain Updates

| update | time / s | stress | recovery | landmark idx | visible | switch | range / m | rhodot / m/s | fd / Hz | R trace | K better fraction | K gain | K diff |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 29 | 30.40 | 1 | 1 | NaN | NaN | 0 | 2434.721 | 123.486 | NaN | 4.006e+02 | 0.400 | -0.702 | 2.835e-01 |
| 27 | 21.60 | 1 | 0 | NaN | NaN | 0 | 1600.069 | 63.318 | NaN | 4.006e+02 | 0.200 | -0.698 | 4.549e-01 |
| 28 | 29.60 | 1 | 1 | NaN | NaN | 0 | 2339.705 | 114.256 | NaN | 4.006e+02 | 0.000 | -0.677 | 2.264e-01 |
| 26 | 20.80 | 1 | 0 | NaN | NaN | 0 | 1556.091 | 45.915 | NaN | 4.006e+02 | 0.200 | -0.606 | 4.381e-01 |
| 60 | 59.20 | 0 | 0 | NaN | NaN | 0 | 7135.145 | 164.722 | NaN | 4.006e+02 | 0.500 | -0.473 | 2.410e-01 |
| 51 | 52.00 | 1 | 0 | NaN | NaN | 0 | 6017.607 | 169.750 | NaN | 4.006e+02 | 0.500 | -0.317 | 4.478e-01 |
| 61 | 60.00 | 0 | 0 | NaN | NaN | 0 | 7269.640 | 171.528 | NaN | 4.006e+02 | 0.500 | -0.291 | 2.224e-01 |
| 58 | 57.60 | 0 | 0 | NaN | NaN | 0 | 6881.479 | 153.117 | NaN | 4.006e+02 | 0.400 | -0.288 | 3.018e-01 |
