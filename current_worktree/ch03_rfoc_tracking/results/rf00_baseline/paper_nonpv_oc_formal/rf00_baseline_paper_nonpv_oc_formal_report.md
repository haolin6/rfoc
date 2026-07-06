# rf00_baseline - paper_nonpv_oc_formal Report

- Created at: `2026-07-03 17:10:04`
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
| RF-SUF+PaperPVOC-15D | -0.061 | -0.077 | 0.473 | -0.000 | 1.587 | 2.272 | 0.996 | 0.989 |
| CKF+PaperPVOC-15D | -0.061 | -0.077 | 0.000 | 0.000 | 1.587 | 2.272 | 0.996 | 0.989 |
| RF-SUF+NonPVOC-15D | 0.000 | 0.000 | 0.490 | -0.000 | 3.229 | 3.201 | 0.935 | 0.941 |
| CKF+NonPVOC-15D | 0.000 | 0.000 | 0.000 | 0.000 | 3.229 | 3.201 | 0.935 | 0.941 |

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

### RF-SUF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.473`, `K_gain=-0.000`).
- Performance pass: `fail` (stress pos gain=-0.061, stress vel gain=-0.077, consistency gain=-0.019).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+PaperPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `fail` (stress pos gain=-0.061, stress vel gain=-0.077, consistency gain=-0.019).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### RF-SUF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.490`, `K_gain=-0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.000, consistency gain=0.217).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

### CKF+NonPVOC-15D

- Mechanism pass: `fail` (`K_better_fraction=0.000`, `K_gain=0.000`).
- Performance pass: `pass` (stress pos gain=0.000, stress vel gain=0.000, consistency gain=0.217).
- Overall: `fail`.
- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.

## What This Step Rules Out Or Keeps

- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.
- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.
- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.

## Manual Interpretation: PaperPVOC vs NonPVOC

本轮验证了两类 OC 权重：

- `PaperPVOC`：按 Cui 2023 原文的 GNSS/INS 设置迁移，position / velocity 权重为 `1.01`，attitude / bias 权重为 `0`。
- `NonPVOC`：按“位置速度不补，其余 INS 状态补偿”的反向假设设置，position / velocity 权重为 `0`，attitude / bias 权重为 `1.01`。

论文核对结论是：Cui 2023 原文并不是“不可观状态设 1.01、位置速度设 0”。原文 Section 2.3 和实验参数段均表明，GNSS/INS 中 position / velocity 对应 `eta_l` 取略大于 1，实验中取 `1.01`；sensor biases 和 attitude errors 对应 `eta_l` 取 `0`。

在当前单雷达 `rho/theta/phi` 场景中，`PaperPVOC` 不适合直接迁移：`RF-SUF+PaperPVOC` 相对 CKF 位置 RMSE 恶化约 `6.11%`，速度 RMSE 恶化约 `7.68%`，且 `RF-SUF+PaperPVOC` 与 `CKF+PaperPVOC` 几乎完全重合。这说明它主要是协方差补偿造成的过保守，并不是 RF 点云继承收益。

`NonPVOC` 的结果更温和：`RF-SUF+NonPVOC` 相对 CKF 位置 RMSE 变化约 `-0.011%`，速度 RMSE 变化约 `-0.016%`，基本可以视为 RMSE 不变；pos/vel NEES 从 `3.286/3.418` 调整到 `3.229/3.201`，coverage 从 `0.930` 提高到 `0.941`。但 `RF-SUF+NonPVOC` 与 `CKF+NonPVOC` 也几乎完全重合，因此该结果只能作为一致性修正，不能作为 RF-OC 激活证据。

最终判断：当前 `rho/theta/phi` 场景下，原论文的 `position/velocity=1.01` 权重不能照搬；反向 `NonPVOC` 不会明显伤害 RMSE，但收益也只停留在一致性层面。
