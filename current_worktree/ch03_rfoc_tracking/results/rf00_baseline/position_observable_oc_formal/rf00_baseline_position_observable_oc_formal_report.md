# rf00_baseline - position_observable_oc_formal Report

- Created at: `2026-07-02 11:47:17`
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
| RF-SUF+WeakVelOC-15D | 0.001 | -0.001 | 0.488 | -0.000 | 3.075 | 2.610 | 0.942 | 0.971 |
| CKF+WeakVelOC-15D | 0.001 | -0.001 | 0.000 | 0.000 | 3.075 | 2.610 | 0.942 | 0.971 |
| RF-SUF+IndirectOC-15D | 0.001 | -0.001 | 0.488 | -0.000 | 3.060 | 2.563 | 0.943 | 0.973 |
| CKF+IndirectOC-15D | 0.001 | -0.001 | 0.000 | 0.000 | 3.060 | 2.563 | 0.943 | 0.973 |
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

### RF-SUF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.488`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=-0.001, consistency gain=0.211).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+WeakVelOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=-0.001, consistency gain=0.211).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.488`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=-0.001, consistency gain=0.226).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+IndirectOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.001, stress vel gain=-0.001, consistency gain=0.226).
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

## Manual Interpretation: Position-Observable OC

本轮验证的问题是：在单雷达 `rho/theta/phi` 已经让位置块近全可观的场景下，OC 应该补偿哪里。

Fisher 诊断显示 position rank 为 `3`，velocity rank 为 `0`。因此，合理边界不是继续补偿位置，而是将位置权重置零；如果需要 OC，只对通过交叉协方差被量测残差间接更新的非位置状态做弱补偿。

实验新增了两个更符合该边界的分支：

- `WeakVelOC`：位置权重为 0，只对速度块使用 `0.20` 的固定弱权重。
- `IndirectOC`：位置权重为 0，对非位置状态按 `diag(K R K^T) / diag(P_plus)` 的相对更新能量自适应加权，最大权重 `0.25`。

50 次 MC 表明，弱补偿方向是合理的，但它不是 RF 激活证据。`RF-SUF+WeakVelOC` 与 `CKF+WeakVelOC` 几乎完全重合；`RF-SUF+IndirectOC` 与 `CKF+IndirectOC` 也几乎完全重合。这说明改善来自协方差补偿，不来自 RF 点云继承。

相对 CKF，`WeakVelOC` 和 `IndirectOC` 的位置 RMSE 约改善 `0.05%`，速度 RMSE 约恶化 `0.05%`，可以认为精度基本不变；但它们把速度 NEES 从 `3.418` 拉到 `2.610` / `2.563`，coverage 从 `0.930` 拉到 `0.971` / `0.973`。这说明弱 OC 的主要价值是改善一致性，而不是提升跟踪精度。

相比之下，`PosOC` 在位置块加入大补偿后，位置 RMSE 恶化约 `3.51%`，速度 RMSE 恶化约 `12.91%`；`GeomOC` 也分别恶化约 `0.56%` 和 `4.61%`。因此，在位置近全可观场景下，位置 OC 应判为不合适。

最终结论：当前 `rho/theta/phi` 场景中的 OC 应退化为“非位置弱一致性补偿”。它可以作为滤波一致性修正写进机制边界，但不能作为 RF-OC 性能优势或 RF 机制激活的正向结果。
