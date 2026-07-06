# RF14-A Multi-Frame Information OC 设计记录

更新时间：2026-07-06

## 1. 立题边界

RF13-A / RF13-B 已把 SAR matching-area proxy 线关闭为负边界：schedule 形式、切换比例、Hz Doppler 和 landmark_std 等效 `R_eq` 都不足以在当前 tracking runner 中稳定复现北京 SAR/INS 正例。因此 RF14 不再继续调 RF13 的几何或量测参数，而是转向一个新的 OC 机制问题：

```text
现有 OC 权重只看单次 update 的 H/R/K，是否过于短视？
如果把最近若干次量测信息和更新能量累积成多帧信息权重，
能否把 RF10 range+Doppler 的 RF-SUF 机制苗头转成可归因的 RFOC 收益？
```

RF14-A 是新机制候选，不用于证明原始 RFOC 已经有效；如果它出现收益，也必须写成“多帧信息权重 OC 的新方向”，并保留 CKF+OC-like 控制。

## 2. 实验选择

基础场景选择 RF10，而不是 RF13：

- RF10 是 tracking runner 中最强 RF-SUF-only 机制苗头：`K_better_fraction=0.566`、`K_gain=0.116`；
- RF13-A/B 说明继续追 matching-area proxy 的边际价值低；
- RF14 的问题是 OC 权重机制，因此应先在已有 RF-SUF 机制苗头最强的 RF10 上验证。

新增 scenario：

```text
rf14_multiframe_oc_info
```

量测、轨迹、outage 和 RF 传播设置沿用 RF10：

- measurement：`range+Doppler`；
- motion：RF08/RF09/RF10 的 S-turn + short outages；
- RF predict：`nonlinear_error`；
- stress window：`18-52 s`。

## 3. 算法变体

新增两个控制组：

| 变体 | 作用 |
| --- | --- |
| `RF-SUF+MultiFrameOC-15D` | RF-SUF 后验点云继承 + 多帧信息权重 OC |
| `CKF+MultiFrameOC-like-15D` | 不使用 RF，只使用同样的多帧信息权重 OC，隔离 OC-only 收益 |

已有 `RF-SUF-only`、`RF-SUF+IndirectOC`、`CKF+IndirectOC`、`RF-SUF+WeakVelOC`、`CKF+WeakVelOC` 保留为对照。

## 4. 权重机制

RF14-A 不改变滤波均值更新，也不改变 RF-SUF 的点云传播。它只改变 OC 权重：

1. 每个 update 计算当前 Fisher 信息对角：

```text
I_k = diag(H_k^T R_k^{-1} H_k)
```

2. 计算当前量测噪声经 Kalman gain 注入后验的相对更新能量：

```text
E_k = diag(K_k R_k K_k^T) ./ diag(P_post,k)
```

3. 用指数记忆累积最近多帧信息：

```text
Ibar_k = decay * Ibar_{k-1} + I_k
Ebar_k = decay * Ebar_{k-1} + E_k
```

4. 用 `Ibar` 和 `Ebar` 的归一化混合分数生成 OC 权重。位置块默认不补偿，避免在位置直接可观方向上过度保守；速度块和间接状态块分别设置较低上限：

```text
w_pos = 0
w_vel <= 0.45
w_indirect <= 0.20
```

该机制的意图不是“更大 OC”，而是让 OC 权重从单帧瞬时几何变成一段时间内持续被量测影响的状态子空间。

## 5. 通过标准

debug 只检查链路，不作为结论：

- runner 能稳定输出 16 个算法变体；
- `RF-SUF+MultiFrameOC` 和 `CKF+MultiFrameOC-like` 的 OC trace 非零；
- 未出现明显数值发散；
- 若 debug 中 RF 版本相对 CKF control 有任一 RMSE 或一致性信号，再进入 10MC screen。

screen 通过标准：

- `RF-SUF+MultiFrameOC` 相对 CKF 的 stress-window 位置或速度 RMSE 至少改善 `3%`；
- `RF-SUF+MultiFrameOC` 相对 `CKF+MultiFrameOC-like` 也有正收益，否则只能写成 OC-only；
- `RF-SUF-only` 的 RF reference 机制仍应作为背景指标记录；
- 若只有 NEES/coverage 改善而 RMSE 不改善，结论写成一致性修正，不写成精度优势。

## 6. 回撤口径

若 RF14-A debug 或 screen 失败，回撤结论写为：

```text
在当前 tracking runner 中，把 OC 权重从单帧 H/R/K 扩展为滑动多帧信息记忆，
仍不足以把 RF10 的 RF-SUF 统计苗头转化为可交付 RFOC 性能优势。
现阶段第 3 章应继续采用能力边界结论，而不是转向新 OC 机制。
```

若 RF14-A screen 有收益但 CKF+MultiFrameOC-like 同样有收益，则写为：

```text
多帧信息 OC 可能改善一致性或 RMSE，但收益主要来自 OC/covariance compensation，
不能归因于 RF-SUF 点云继承。
```

## 7. 执行结果（EXP-010）

RF14-A 已完成 debug 1MC 和 screen 10MC：

- runner scenario：`rf14_multiframe_oc_info`；
- debug 归档：`thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-010/rf14_debug/`；
- screen 归档：`thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-010/rf14_screen/`。

### 7.1 Debug 结果

debug 中 16 个算法变体均正常输出，MultiFrameOC 的 OC trace 非零。`RF-SUF+MultiFrameOC-15D` 的单次结果为：

| 指标 | debug |
| --- | ---: |
| `K_better_fraction` | `0.590` |
| `K_gain` | `0.162` |
| stress pos gain vs CKF | `0.166` |
| stress vel gain vs CKF | `0.276` |

debug 满足“链路正常且有单次信号”的条件，因此继续 screen。

### 7.2 Screen 结果

screen 中 `RF-SUF+MultiFrameOC-15D` 未通过：

| 指标 | RF-SUF+MultiFrameOC | CKF+MultiFrameOC-like |
| --- | ---: | ---: |
| `K_better_fraction` | `0.487` | `0.000` |
| `K_gain` | `0.020` | `0.000` |
| stress pos RMSE / m | `416.075` | `407.202` |
| stress vel RMSE / m/s | `21.398` | `21.360` |
| pos NEES | `13.454` | `10.410` |
| vel NEES | `5.084` | `4.690` |

相对 CKF，RF-SUF+MultiFrameOC 的 stress position 增益为 `-4.2%`，stress velocity 只有 `0.1%`；相对 CKF+MultiFrameOC-like 控制也没有收益。它没有达到 `K_better_fraction >= 0.60` 的机制线，也没有通过 RF 归因控制。

### 7.3 结论

RF14-A 失败。多帧信息记忆可以让 OC trace 按预期工作，但不能把 RF10 的 RF-SUF-only 苗头稳定转化为 RFOC 性能优势。screen 中一致性/coverage 的变化更像 OC/covariance compensation，而且 CKF+MultiFrameOC-like 更稳。

后续不应继续微调 RF14-A 的 decay、velocity weight 或 indirect weight。若继续实验，应转向更高保真北京链条复核；若目标是论文交付，应回到 T08-B 能力边界写作。
