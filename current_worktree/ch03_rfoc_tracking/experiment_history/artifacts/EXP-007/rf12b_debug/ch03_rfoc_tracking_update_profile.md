# CH03 RF-OC Update-Level Profile

- Scenario: `rf12b_tight_positive_kernel` - RF12-b tight positive range+Doppler kernel
- Phase: `debug`
- Focus algorithm: `RF-SUF-only-15D`

- Global reference diagnostic: `K_better_fraction=0.714`, `K_gain=0.157`

## Group Means

| Group | updates | mean K better fraction | mean per-update K gain | K used/std diff | range / m | abs rhodot / m/s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| all updates | 7 | 0.714 | 0.079 | 7.126e-02 | 1751.224 | 90.968 |
| stress window | 7 | 0.714 | 0.079 | 7.126e-02 | 1751.224 | 90.968 |
| outage recovery | 0 | NaN | NaN | NaN | NaN | NaN |

## Top K-Gain Updates

| update | time / s | stress | recovery | range / m | rhodot / m/s | K better fraction | K gain | K diff |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7 | 5.60 | 1 | 0 | 1553.885 | -46.108 | 1.000 | 0.348 | 1.576e-01 |
| 6 | 4.80 | 1 | 0 | 1599.127 | -66.481 | 1.000 | 0.166 | 8.992e-02 |
| 5 | 4.00 | 1 | 0 | 1659.357 | -83.507 | 1.000 | 0.149 | 1.021e-01 |
| 2 | 1.60 | 1 | 0 | 1903.003 | -115.196 | 1.000 | 0.026 | 9.547e-03 |
| 1 | 0.80 | 1 | 0 | 1997.587 | -120.993 | 1.000 | 0.001 | 3.222e-04 |
| 4 | 3.20 | 1 | 0 | 1731.808 | -97.056 | 0.000 | -0.036 | 7.548e-02 |
| 3 | 2.40 | 1 | 0 | 1813.798 | -107.434 | 0.000 | -0.103 | 6.385e-02 |

## Bottom K-Gain Updates

| update | time / s | stress | recovery | range / m | rhodot / m/s | K better fraction | K gain | K diff |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3 | 2.40 | 1 | 0 | 1813.798 | -107.434 | 0.000 | -0.103 | 6.385e-02 |
| 4 | 3.20 | 1 | 0 | 1731.808 | -97.056 | 0.000 | -0.036 | 7.548e-02 |
| 1 | 0.80 | 1 | 0 | 1997.587 | -120.993 | 1.000 | 0.001 | 3.222e-04 |
| 2 | 1.60 | 1 | 0 | 1903.003 | -115.196 | 1.000 | 0.026 | 9.547e-03 |
| 5 | 4.00 | 1 | 0 | 1659.357 | -83.507 | 1.000 | 0.149 | 1.021e-01 |
| 6 | 4.80 | 1 | 0 | 1599.127 | -66.481 | 1.000 | 0.166 | 8.992e-02 |
| 7 | 5.60 | 1 | 0 | 1553.885 | -46.108 | 1.000 | 0.348 | 1.576e-01 |
