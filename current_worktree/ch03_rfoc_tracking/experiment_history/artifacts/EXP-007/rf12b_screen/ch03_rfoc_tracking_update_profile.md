# CH03 RF-OC Update-Level Profile

- Scenario: `rf12b_tight_positive_kernel` - RF12-b tight positive range+Doppler kernel
- Phase: `screen`
- Focus algorithm: `RF-SUF-only-15D`

- Global reference diagnostic: `K_better_fraction=0.429`, `K_gain=0.099`

## Group Means

| Group | updates | mean K better fraction | mean per-update K gain | K used/std diff | range / m | abs rhodot / m/s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| all updates | 7 | 0.429 | 0.057 | 6.932e-02 | 1751.224 | 90.968 |
| stress window | 7 | 0.429 | 0.057 | 6.932e-02 | 1751.224 | 90.968 |
| outage recovery | 0 | NaN | NaN | NaN | NaN | NaN |

## Top K-Gain Updates

| update | time / s | stress | recovery | range / m | rhodot / m/s | K better fraction | K gain | K diff |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7 | 5.60 | 1 | 0 | 1553.885 | -46.108 | 0.300 | 0.289 | 1.344e-01 |
| 6 | 4.80 | 1 | 0 | 1599.127 | -66.481 | 0.500 | 0.101 | 1.128e-01 |
| 5 | 4.00 | 1 | 0 | 1659.357 | -83.507 | 0.500 | 0.093 | 9.890e-02 |
| 1 | 0.80 | 1 | 0 | 1997.587 | -120.993 | 0.900 | 0.008 | 8.869e-04 |
| 2 | 1.60 | 1 | 0 | 1903.003 | -115.196 | 0.300 | -0.010 | 8.560e-03 |
| 4 | 3.20 | 1 | 0 | 1731.808 | -97.056 | 0.300 | -0.040 | 7.347e-02 |
| 3 | 2.40 | 1 | 0 | 1813.798 | -107.434 | 0.200 | -0.044 | 5.625e-02 |

## Bottom K-Gain Updates

| update | time / s | stress | recovery | range / m | rhodot / m/s | K better fraction | K gain | K diff |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3 | 2.40 | 1 | 0 | 1813.798 | -107.434 | 0.200 | -0.044 | 5.625e-02 |
| 4 | 3.20 | 1 | 0 | 1731.808 | -97.056 | 0.300 | -0.040 | 7.347e-02 |
| 2 | 1.60 | 1 | 0 | 1903.003 | -115.196 | 0.300 | -0.010 | 8.560e-03 |
| 1 | 0.80 | 1 | 0 | 1997.587 | -120.993 | 0.900 | 0.008 | 8.869e-04 |
| 5 | 4.00 | 1 | 0 | 1659.357 | -83.507 | 0.500 | 0.093 | 9.890e-02 |
| 6 | 4.80 | 1 | 0 | 1599.127 | -66.481 | 0.500 | 0.101 | 1.128e-01 |
| 7 | 5.60 | 1 | 0 | 1553.885 | -46.108 | 0.300 | 0.289 | 1.344e-01 |
