# 第 3 章 RFOC 实验设计决策缺口

更新时间：2026-07-04

## 1. 先澄清当前状态

本章目前不能写成“RFOC 正式实验已完成”。

当前已经完成的是：

- 已把旧 SAR `range + Doppler` 场景中的 RF-SUF / RF-OC 思路迁移到单雷达 `rho/theta/phi` tracking smoke 场景。
- 已实现 15 维 INS 误差状态骨架 `[dp,dv,dtheta,dbg,dba]`。
- 已接入 CKF-15D、RF-SUF-only、RF-SUF+PosOC、RF-SUF+GeomOC 对照。
- 已输出 RMSE、NIS、NEES、coverage、reference 诊断、单帧 Fisher / pseudo-CRLB 代理。
- 已进行 RF00-RF08 机制探索，其中 RF00 formal 50 MC 证明“RF-SUF-only 与 CKF 几乎重合”不是 5 MC 偶然。
- 已补一版多帧 pseudo-CRLB / 可观性代理曲线，用于说明速度信息主要通过多帧动态传播间接累积。

当前尚未完成的是：

- 尚未找到一个同时满足“RF 机制激活 + 性能改善”的正式正向场景。
- 中期 PPT 已采用“`rho/theta/phi` 场景下 RF/OC 机制边界与可观性一致性修正”口径；毕业论文最终是否追求“RF-OC 性能优势章”仍需后续实验再定。
- 正式 CRLB 递推仍待论文阶段完善。
- 如果坚持原始 `rho/theta/phi` 边界，目前没有证据支持直接声称 RF-SUF / RF-OC 优于 CKF。

## 2. 已有负结果说明了什么

| 实验 | 设计假设 | 当前结论 | 对 PPT 的影响 |
| --- | --- | --- | --- |
| RF00 baseline formal | 平滑 tracking 场景中 RF 可能有轻微优势 | 50 MC 下 RF-SUF-only 与 CKF 几乎重合 | 不能写成“RF 机制已生效” |
| RF01-RF04 | 弱几何、近距离高速、低更新率、机动可能激活 RF | 均未通过机制指标 | 不能继续无依据堆压力场景 |
| RF07 / RF07-b | 角度分支边界、非线性误差传播可能激活 RF | 仍未形成稳定 reference 优势 | 单纯角度非线性不足 |
| RF08 | 加 `rhodot` 与 S-turn/outage 可能激活速度信息 | velocity Fisher rank 从 0 到 1，但 RF 仍未通过 | 即使放宽到一维径向速度，也不能直接得出 RF 优势 |
| Position-observable OC formal | 位置近全可观时，OC 应避开位置块 | 弱非位置 OC 可改善一致性，几乎不改善 RMSE | 可以作为“OC 一致性修正”证据，不是 RF 优势证据 |

## 3. 关键决策点

### 决策 1：第 3 章的目标到底是什么？

候选 A：坚持写“RF-OC 在新 tracking 场景中的性能优势”。

- 风险：当前证据不足。
- 需要：重新定义能激活 RF 的场景或机制，并通过 screen + formal MC。

候选 B：改写成“`rho/theta/phi` 场景下 RF-OC 迁移、可观性边界与一致性修正”。

- 优点：与现有负结果一致，不需要硬凑正向优势。
- 需要：把 WeakVelOC / IndirectOC 与多帧 Fisher / CRLB 组织成理论与一致性证据。

### 决策 2：量测边界是否允许放宽？

如果必须保持单雷达 `rho/theta/phi`：

- 单帧 Fisher 结果是位置 rank=3、速度 rank=0。
- 不能用旧 SAR 的 `VelOC` 口径。
- 更合理的方向是多帧可观性权重、非位置弱 OC、一致性修正。

如果允许加入 `rhodot` 或多雷达速度投影：

- 可以重新测试位置-速度联合 OC。
- 但 RF08 已说明“单站一维 Doppler”仍不足以形成 RF 优势，需要更明确的机制假设。

### 决策 3：reference 诊断是否需要改？

当前 reference 以 Gaussian `P_pred` 高采样为基准，可能天然偏向 CKF 的高斯重采样假设。后续可考虑：

- 上一拍后验粒子 / sigma 点传播 reference。
- 多帧后验形状保持能力指标。
- 不只看 `K_better_fraction`，还看应力窗口内 NIS/NEES 与 RMSE。

### 决策 4：OC 应补偿哪个状态子空间？

当前证据表明：

- `rho/theta/phi` 位置近全可观时，不应主要补位置块。
- `PosOC` 和当前 `GeomOC` 会让滤波过保守，并恶化 RMSE。
- `WeakVelOC` / `IndirectOC` 只适合作为一致性修正候选，不能作为 RF 精度优势证据。

## 4. 中期采用的实验路线

### 路线 A：中期交付路线

主题：`rho/theta/phi` 单雷达场景下的 RF-OC 迁移与可观性边界。

当前状态：

1. RF00 formal 50 MC、Position-observable OC formal 和 RF08 边界放宽结果已整理为中期负结果 / 一致性修正证据。
2. 多帧 pseudo-CRLB / 可观性代理曲线已补一版，用于说明速度信息来自多帧动态传播。
3. WeakVelOC / IndirectOC 定位为一致性修正，而不是性能提升。
4. PPT 中明确写“当前未找到 RF-SUF-only 正向激活场景”。

### 路线 B：后续探索路线

主题：重新设计能激活 RF 后验继承的场景。

必须先定：

1. 是否允许 `rhodot`、多雷达、多帧速度投影或更强机动。
2. reference 诊断是否改为上一拍后验传播。
3. OC 是否从单帧几何权重改为多帧可观性权重。
4. screen 通过标准：机制指标和性能指标同时通过，再进入 50 MC formal。

## 5. PPT 生成规则

在最终中期 PPT 中，第 3 章只能按以下口径写：

- 可以写：已完成 `rho/theta/phi` tracking smoke 迁移，已接入 RMSE/NIS/NEES/reference/Fisher 诊断。
- 可以写：当前证据显示单帧 `rho/theta/phi` 直接约束位置，速度子空间主要依靠多帧动态传播间接累积。
- 可以写：已有 RF00-RF08 探索均未找到稳定 RF 正向激活场景，因此中期采用“可观性边界与一致性修正”路线。
- 不能写：RFOC 在第 3 章场景中已经证明优于 CKF。
- 不能写：旧 SAR `range + Doppler` 结论可以直接迁移到 INS + `rho/theta/phi`。

## 6. 我这次生成 PPT 时应修正的点

此前我把“第 3 章已有 smoke 图表”放进 PPT，容易让人误解为第三章实验已经完成。后续应改为：

- 第 3 章结果页标题从“结果”改成“迁移与诊断状态”。
- 增加一页“RF00-RF08 负结果与中期路线选择”。
- 后续计划中把“按路线 A 完善可观性 / 一致性证据；路线 B 另行探索正向 RF 激活”列为优先任务。
