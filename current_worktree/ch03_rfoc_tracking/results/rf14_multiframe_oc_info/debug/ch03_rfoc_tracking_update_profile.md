# CH03 RF-OC Update-Level Profile

- Scenario: `rf14_multiframe_oc_info` - RF14-A multi-frame information OC on RF10
- Phase: `debug`
- Focus algorithm: `RF-SUF-only-15D`

- Global reference diagnostic: `K_better_fraction=0.557`, `K_gain=0.201`

## Group Means

| Group | updates | mean K better fraction | mean per-update K gain | K used/std diff | range / m | abs rhodot / m/s | R trace |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| all updates | 61 | 0.557 | 0.009 | 2.583e-01 | 3707.551 | 137.815 | 4.006e+02 |
| stress window | 29 | 0.828 | 0.209 | 4.356e-01 | 3576.306 | 140.518 | 4.006e+02 |
| outage recovery | 12 | 0.833 | 0.248 | 6.425e-01 | 3984.898 | 161.061 | 4.006e+02 |

## Top K-Gain Updates

| update | time / s | stress | recovery | landmark idx | visible | switch | range / m | rhodot / m/s | fd / Hz | R trace | K better fraction | K gain | K diff |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 34 | 34.40 | 1 | 0 | NaN | NaN | 0 | 3024.688 | 167.111 | NaN | 4.006e+02 | 1.000 | 0.885 | 2.669e-01 |
| 31 | 32.00 | 1 | 1 | NaN | NaN | 0 | 2648.475 | 143.762 | NaN | 4.006e+02 | 1.000 | 0.809 | 6.169e-01 |
| 42 | 40.80 | 1 | 0 | NaN | NaN | 0 | 4083.604 | 154.728 | NaN | 4.006e+02 | 1.000 | 0.717 | 4.462e-01 |
| 35 | 35.20 | 1 | 0 | NaN | NaN | 0 | 3159.956 | 170.649 | NaN | 4.006e+02 | 1.000 | 0.702 | 4.254e-01 |
| 22 | 17.60 | 0 | 0 | NaN | NaN | 0 | 1553.885 | -46.108 | NaN | 4.006e+02 | 1.000 | 0.621 | 1.430e-01 |
| 41 | 40.00 | 1 | 0 | NaN | NaN | 0 | 3959.069 | 156.859 | NaN | 4.006e+02 | 1.000 | 0.610 | 2.149e-01 |
| 61 | 60.00 | 0 | 0 | NaN | NaN | 0 | 7269.640 | 171.528 | NaN | 4.006e+02 | 1.000 | 0.559 | 4.086e-01 |
| 53 | 53.60 | 0 | 0 | NaN | NaN | 0 | 6278.783 | 157.052 | NaN | 4.006e+02 | 1.000 | 0.525 | 1.697e-01 |

## Bottom K-Gain Updates

| update | time / s | stress | recovery | landmark idx | visible | switch | range / m | rhodot / m/s | fd / Hz | R trace | K better fraction | K gain | K diff |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 27 | 21.60 | 1 | 0 | NaN | NaN | 0 | 1600.069 | 63.318 | NaN | 4.006e+02 | 0.000 | -2.482 | 2.260e-01 |
| 12 | 9.60 | 0 | 0 | NaN | NaN | 0 | 2410.256 | -135.889 | NaN | 4.006e+02 | 0.000 | -1.181 | 1.668e-01 |
| 21 | 16.80 | 0 | 0 | NaN | NaN | 0 | 1599.127 | -66.481 | NaN | 4.006e+02 | 0.000 | -1.001 | 1.189e-01 |
| 20 | 16.00 | 0 | 0 | NaN | NaN | 0 | 1659.357 | -83.507 | NaN | 4.006e+02 | 0.000 | -0.862 | 1.211e-01 |
| 54 | 54.40 | 0 | 0 | NaN | NaN | 0 | 6402.373 | 152.179 | NaN | 4.006e+02 | 0.000 | -0.830 | 9.308e-02 |
| 16 | 12.80 | 0 | 0 | NaN | NaN | 0 | 1997.587 | -120.993 | NaN | 4.006e+02 | 0.000 | -0.669 | 1.255e-01 |
| 19 | 15.20 | 0 | 0 | NaN | NaN | 0 | 1731.808 | -97.056 | NaN | 4.006e+02 | 0.000 | -0.658 | 1.110e-01 |
| 55 | 55.20 | 0 | 0 | NaN | NaN | 0 | 6522.755 | 149.114 | NaN | 4.006e+02 | 0.000 | -0.634 | 1.087e-01 |
