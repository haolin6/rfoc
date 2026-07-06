# Offline Matching Interval Comparison

- Created: 2026-05-07 00:22:15
- Monte Carlo runs: 10
- Loaded matching areas: 50
- Candidates after `first_select`: 1012

## Selected Set Difference

| Item | Value |
|---|---:|
| overlap | 2 / 50 |
| only dt=0.01s | 48 |
| only dt=0.6s | 48 |
| selection time dt=0.01s | 26.68 s |
| selection time dt=0.6s | 29.25 s |

## Offline Evaluation

| Selected set | Evaluation F | coverage | mean pos trace | final pos trace | mean p/v trace | final p/v trace |
|---|---|---:|---:|---:|---:|---:|
| dt=0.01s | 0.01s | 1.000 | 80.409 | 9.75377 | 81.1134 | 9.81638 |
| dt=0.01s | 0.6s | 1.000 | 80.1822 | 16.5518 | 80.7617 | 16.5838 |
| dt=0.6s | 0.01s | 1.000 | 89.0536 | 12.7793 | 89.7087 | 12.8435 |
| dt=0.6s | 0.6s | 1.000 | 92.8656 | 15.4699 | 93.421 | 15.5043 |

## Online MC RMSE

| Selected set | valid runs | mean updates | mean skips | whole pos RMSE/m | final pos RMSE/m | whole vel RMSE/(m/s) | final vel RMSE/(m/s) |
|---|---:|---:|---:|---:|---:|---:|---:|
| dt=0.01s | 10 | 60.0 | 0.0 | 177.902 | 36.398 | 6.70476 | 11.0311 |
| dt=0.6s | 10 | 60.0 | 0.0 | 175.656 | 56.9866 | 6.26333 | 9.90596 |
