# rf00_baseline - veloc_like_formal Report

- Created at: `2026-07-02 11:35:40`
- Scenario title: RF00 current baseline
- MC runs: `50`
- Stress window: `[0.00, 36.00] s`
- Measurement boundary: single radar `rho/theta/phi`.

## Design Before Running

- Design: Current CV truth, nominal INS mechanization, and one fixed radar at the origin.
- Mechanism hypothesis: Formalize the current negative result: RF-SUF should remain close to CKF and K gain should remain near zero if the clean scene is not activating RF.
- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.

## Acceptance Rule

- Screen mechanism: `K_better_fraction >= 0.60` and `K_gain >= 0.02`.
- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.

## Metrics

| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.286 | 3.418 | 0.930 | 0.930 |
| RF-SUF-only-15D | -0.000 | 0.000 | 0.491 | -0.000 | 3.286 | 3.418 | 0.930 | 0.930 |
| RF-SUF+VelOC-like-15D | -0.015 | -0.083 | 0.477 | -0.000 | 2.598 | 1.393 | 0.964 | 0.995 |
| CKF+VelOC-like-15D | -0.015 | -0.083 | 0.000 | 0.000 | 2.598 | 1.393 | 0.964 | 0.995 |
| RF-SUF+PosOC-15D | -0.035 | -0.129 | 0.467 | -0.000 | 1.738 | 1.856 | 0.992 | 0.993 |
| RF-SUF+GeomOC-15D | -0.006 | -0.046 | 0.486 | -0.000 | 2.384 | 2.268 | 0.970 | 0.986 |

## Pass / Fail Judgement

### RF-SUF-only-15D

- Mechanism pass: `fail` (`K_better_fraction=0.491`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.000, stress vel gain=0.000, consistency gain=0.000).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.477`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.015, stress vel gain=-0.083, consistency gain=0.006).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+VelOC-like-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=-0.015, stress vel gain=-0.083, consistency gain=0.006).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+PosOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.467`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.035, stress vel gain=-0.129, consistency gain=-0.022).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+GeomOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.486`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=-0.006, stress vel gain=-0.046, consistency gain=0.001).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.

## Manual Interpretation After 50 MC

本次补跑回答的问题是：把原匹配区实验里的 VelOC-like 协方差补偿机制，直接放回单雷达 `rho/theta/phi` 量测场景，是否会产生可用效果。

结论是否定的。`RF-SUF+VelOC-like-15D` 与 `CKF+VelOC-like-15D` 的结果几乎完全重合：位置 RMSE 分别为 `50.2168242 m` 和 `50.2168184 m`，速度 RMSE 分别为 `5.09466943 m/s` 和 `5.09466560 m/s`，二者差异只有数值误差量级。这说明该变化主要来自后验速度协方差补偿，而不是 RF 点云继承机制。

相对 CKF，VelOC-like 使位置 RMSE 恶化约 `1.50%`，速度 RMSE 恶化约 `8.26%`。虽然速度 coverage 从 `0.930` 提升到 `0.995`，但速度 NEES 从 `3.418` 降到 `1.393`，表现为明显偏保守；不能把这种 coverage 提升单独解释为滤波性能提升。

因此，本轮排除的假设是：在没有 Doppler/range-rate 直接速度量测的 `rho/theta/phi` 场景中，单独加入 VelOC-like 协方差补偿即可让 RF-OC 生效。更谨慎的表述应是：这个 OC-like 机制可以改变一致性指标，但当前设置下不改善 RMSE，也不能作为 RF 起作用的证据。
