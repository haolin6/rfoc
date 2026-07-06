# Cui 2023 OC 权重核对与当前场景验证

更新时间：2026-07-03

## 1. 核对对象

论文文件：

```text
/Users/haolin6/Desktop/北京项目/output/pdf/rf_suf_papers/Cui_2023_ROCRCKF_RemoteSensing.pdf
```

核对目标：确认 ROCRCKF 中 OC 权重 `Lambda_k` 对哪些状态赋权。

## 2. 原论文表述

Cui 2023 的 OC 后验重构使用：

```text
Delta E = Lambda_k K_k R_k K_k^T
```

其中 `Lambda_k = diag([eta_1, ..., eta_n]^T)`，用于区分不同状态的可观性权重。

PDF 文本抽取显示，论文 Section 2.3 的机制说明是：

- 对 GNSS/INS 信息融合，sensor biases 和 attitude errors 对应的 `eta_l` 设为 0，用于防止这些状态的后验点出现虚假不确定性收缩。
- position 和 velocity error 对应的 `eta_l` 设为略大于 1。

论文实验参数段进一步明确：RCKF 和 ROCRCKF 使用相同的 `Lambda_k`，position 和 velocity 的 `eta_l` 取 `1.01`，其余对角元素取 `0`。

因此，原论文不是“位置和速度设 0，其余惯导状态设 1.01”。原论文实际是：

```text
position / velocity: eta = 1.01
attitude / sensor biases: eta = 0
```

## 3. 对当前场景的两组验证

当前第 3 章场景状态顺序为：

```text
x = [dp, dv, dtheta, dbg, dba]
```

量测为单雷达：

```text
z = [rho, theta, phi]
```

本次加入两组权重：

### 3.1 PaperPVOC

按 Cui 2023 原论文的 position / velocity OC 设定迁移到当前状态顺序：

```text
W = diag([1.01*ones(6), zeros(9)])
```

对应算法：

- `RF-SUF+PaperPVOC-15D`
- `CKF+PaperPVOC-15D`

### 3.2 NonPVOC

按“位置和速度之外的其他惯导状态设 1.01，位置速度设 0”的反向假设：

```text
W = diag([zeros(6), 1.01*ones(9)])
```

对应算法：

- `RF-SUF+NonPVOC-15D`
- `CKF+NonPVOC-15D`

CKF 版本用于隔离判断：如果 RF 版本和 CKF 版本重合，则效果来自协方差补偿，而不是 RF 点云继承。

## 4. 50 次 MC 结果

输出目录：

```text
/Users/haolin6/Documents/paper/thesis_workflow/experiments/ch03_rfoc_tracking/results/rf00_baseline/paper_nonpv_oc_formal/
```

| 算法 | pos RMSE / m | vel RMSE / m/s | pos NEES | vel NEES | vel coverage | 相对 CKF 判断 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| CKF-15D | 49.4749 | 4.7061 | 3.2858 | 3.4181 | 0.9303 | 基线 |
| RF-SUF-only-15D | 49.4749 | 4.7061 | 3.2858 | 3.4178 | 0.9303 | 与 CKF 重合 |
| RF-SUF+PaperPVOC-15D | 52.4981 | 5.0675 | 1.5866 | 2.2723 | 0.9888 | 位置 RMSE 恶化 `6.11%`，速度 RMSE 恶化 `7.68%` |
| CKF+PaperPVOC-15D | 52.4981 | 5.0675 | 1.5866 | 2.2725 | 0.9888 | 与 RF 版本重合 |
| RF-SUF+NonPVOC-15D | 49.4694 | 4.7053 | 3.2289 | 3.2012 | 0.9411 | RMSE 基本不变，NEES 更接近 3 |
| CKF+NonPVOC-15D | 49.4694 | 4.7053 | 3.2289 | 3.2013 | 0.9411 | 与 RF 版本重合 |

## 5. 结论

1. 原论文设置与“非位置速度状态设 1.01”的说法相反。Cui 2023 的 GNSS/INS 设置是 position / velocity 为 `1.01`，attitude / sensor biases 为 `0`。

2. 原论文的 `PaperPVOC` 不能直接迁移到当前 `rho/theta/phi` 场景。当前场景中 position Fisher rank 为 `3`，position 已经近全可观；继续对 position / velocity 加 `1.01` 补偿，会导致后验过保守，并明显恶化 RMSE。

3. 反向 `NonPVOC` 在当前场景中没有明显坏处，但也没有明显收益。它让 pos/vel NEES 更接近理论维度 `3`，coverage 略升，但 RMSE 几乎不变。

4. `RF-SUF+NonPVOC` 与 `CKF+NonPVOC` 几乎重合，说明这不是 RF 点云继承机制被激活，而只是 OC-like 协方差补偿带来的一致性修正。

5. 对当前中期 PPT 的安全表述应是：在单雷达 `rho/theta/phi`、位置近全可观的场景下，原论文 GNSS/INS 的 `position/velocity=1.01` 权重不能直接照搬；若尝试补偿非位置速度状态，只能作为一致性修正，不能作为 RF-OC 精度优势证据。
