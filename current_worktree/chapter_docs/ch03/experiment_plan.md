# Chapter 03 Experiment Plan

## 1. 实验目标

验证 INS + 雷达 `r/theta/phi` 场景下 RFOC 的效果，并用 CRLB / Fisher 信息类指标支撑可观性或信息贡献分析。

> 2026-07-04 修正：本章目前不能写成“RFOC 正式实验已完成”。RF00-RF08 已经说明，在当前单雷达 `rho/theta/phi` 边界、当前 RF 后验重构方式和当前 reference 定义下，尚未找到同时满足“RF 机制激活 + 性能改善”的正向场景。因此中期 PPT 采用保守口径：展示迁移链路、诊断体系、已有负结果和下一步决策缺口，而不是声称 RFOC 已优于 CKF。

## 2. 待设计内容

| 项目 | 内容 |
| --- | --- |
| 状态定义 | 已完成 smoke 迁移：15 维 INS 误差状态 `[dp,dv,dtheta,dbg,dba]` |
| INS 误差模型 | smoke 版已接回名义 INS 机械编排、姿态/零偏反馈和 15 维误差转移；真值轨迹仍为 CV，用于隔离验证量测链路和 RF-OC 机制 |
| 雷达量测模型 | 已实现单雷达 `rho/theta/phi`，其中 `theta` 为方位角，`phi` 为俯仰角；创新中已处理角度 wrap；已新增边界放宽分支 `rho/theta/phi/rhodot` 用于测试 Doppler/range-rate 是否激活 RF |
| RFOC 约束形式 | 已实现 RF-SUF 点云继承、固定位置 OC (`PosOC`) 和基于 `rho/theta/phi` 雅可比的几何 OC (`GeomOC`) |
| 对照方法 | smoke 版包含 CKF-15D、RF-SUF-only-15D、RF-SUF+PosOC-15D、RF-SUF+GeomOC-15D |
| CRLB / Fisher 信息计算 | smoke 版已加入单帧 Fisher / pseudo-CRLB 代理；已补一版多帧 pseudo-CRLB / 可观性代理曲线；正式 CRLB 递推仍待补 |
| 评价指标 | 已输出位置/速度 RMSE、mean NIS、NIS 95% coverage、位置/速度 NEES 与 coverage、RF reference 诊断、Fisher / pseudo-CRLB、RF 后验协方差重构误差、OC 位置补偿 trace |

## 3. 已完成 smoke 迁移

| 项目 | 内容 |
| --- | --- |
| 代码入口 | `experiments/ch03_rfoc_tracking/code/run_ch03_rfoc_tracking_smoke.m` |
| 输出目录 | `experiments/ch03_rfoc_tracking/results/latest/` |
| Monte Carlo | 5 次 smoke，用于验证迁移链路，不作为正式结论 |
| 结果摘要 | `ch03_rfoc_tracking_smoke_summary.md` |
| RMSE 图 | `ch03_rfoc_tracking_smoke_rmse.png` |
| 诊断图 | `ch03_rfoc_tracking_smoke_diagnostics.png` |

5 次 smoke 结果：

| 算法 | 位置 RMSE / m | 速度 RMSE / m/s | mean NIS | 说明 |
| --- | ---: | ---: | ---: | --- |
| CKF-15D | 61.7974 | 4.2002 | 3.0392 | 基线 |
| RF-SUF-only-15D | 61.7974 | 4.2002 | 3.0392 | full-INS smoke 下仍几乎与 CKF 重合 |
| RF-SUF+PosOC-15D | 62.7125 | 4.3042 | 2.5804 | 固定位置 OC 更保守，暂不写成优势 |
| RF-SUF+GeomOC-15D | 61.8355 | 4.1587 | 2.7845 | 速度略优于 CKF，但位置接近，不足以形成正式优势结论 |

新增机制诊断：

| 算法 | K gain vs reference | K better fraction | 位置 NEES | 速度 NEES | Fisher rank pos/vel |
| --- | ---: | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 0.000 | 4.3627 | 4.3550 | 3 / 0 |
| RF-SUF-only-15D | -0.000 | 0.4867 | 4.3627 | 4.3550 | 3 / 0 |
| RF-SUF+PosOC-15D | -0.000 | 0.4633 | 2.0099 | 1.3550 | 3 / 0 |
| RF-SUF+GeomOC-15D | -0.000 | 0.4833 | 3.0694 | 2.2422 | 3 / 0 |

## 4. 注意事项

- 不能直接沿用旧 SAR `range + Doppler` 场景。
- 需要说明场景变化后可观性结论是否变化。
- 本次 smoke 只证明 RF-SUF / RF-OC 可迁移到 `r/theta/phi` 量测链路；不能写成 RF-OC 在新场景中已经优于 CKF。
- 旧 SAR 的 `VelOC` 不适合原样搬到 `r/theta/phi`，因为新量测没有 Doppler / range-rate 通道；当前先改为 `PosOC` 和 `GeomOC`。
- smoke 层已补名义 INS 机械编排、reference、NEES / coverage、单帧 Fisher 代理和多帧 pseudo-CRLB / 可观性代理；下一步不应直接继续堆复杂机动或弱几何场景，而应按路线 A 整理一致性修正证据。若后续转向路线 B，先重定义 reference、OC 权重和量测边界，再判断是否进入 formal MC。

## 5. RF 激活探索阶段结论

已新增 RF00-RF07-b 场景探索，见：

- `rf_activation_experiment_plan.md`
- `rf_activation_findings.md`
- `rf06_principle_rethink.md`
- `experiments/ch03_rfoc_tracking/scenario_registry.md`

当前结论：在现有 RF 后验重构、当前 Gaussian `P_pred` reference 诊断、单雷达 `rho/theta/phi` 量测边界下，尚未找到让 RF-SUF-only 同时通过机制和性能验收的场景。RF00 formal 50 MC 证明基线负结果不是小样本偶然；RF01-RF04、RF07、RF07-b 均未让 `K_better_fraction` 和 `K_gain` 达到筛选阈值。

边界放宽验证：RF08 将量测扩展为单雷达 `rho/theta/phi/rhodot`，并加入 S-turn 和短时 radar outage。10 MC screen 中 velocity Fisher rank 从 `0` 提升到 `1`，说明 Doppler 确实提供一维径向速度信息；但 RF-SUF-only 的 `K_better_fraction=0.484`、`K_gain≈0`，stress-window RMSE 也略差于 CKF，因此仍不能作为 RF 正向有效场景。

后续若继续推进第 3 章，不建议继续无依据堆场景压力；应转向机制定义：多帧可观性权重 OC、位置-速度联合 OC，或将 reference 诊断改为上一拍后验粒子传播 reference。若允许继续放宽传感器边界，下一类更接近原论文 GNSS 位置/速度辅助的实验应是多站/多雷达速度投影，而不是单站一维 Doppler。

## 6. 中期采用的实验路线

### 路线 A：中期保守路线，作为当前 PPT 口径

主题：`rho/theta/phi` 单雷达场景下的 RF-OC 迁移、可观性边界与一致性修正。

当前可展示：

- `rho/theta/phi` tracking smoke 链路已跑通。
- RMSE、NIS、NEES、coverage、reference、单帧 Fisher / pseudo-CRLB 诊断和多帧可观性代理已接入。
- RF00 formal 50 MC 和 RF01-RF08 机制探索没有找到 RF-SUF-only 正向激活场景。
- Position-observable OC formal 支持“位置近全可观时，OC 不应主要补位置块；弱非位置 OC 更像一致性修正”。

还需补齐：

1. 将 RF00 formal 50 MC、Position-observable OC formal、RF08 边界放宽验证整理成一页对照表。
2. 将已补的多帧 pseudo-CRLB / 可观性代理曲线写入路线 A 证据链，用于说明位置、速度和非位置状态的信息传播路径。
3. 明确 WeakVelOC / IndirectOC 只能作为一致性修正候选，不作为 RMSE 优势结论。

### 路线 B：待决策的正向 RF 激活路线

如果后续仍希望第 3 章形成“RFOC 性能优势”结论，必须先重新定义机制，而不是直接扩大 MC：

1. 重新定义 reference：从 Gaussian `P_pred` 高采样 reference 改为上一拍后验粒子 / sigma 点传播 reference。
2. 重新定义 OC 权重：从单帧几何权重改为多帧可观性权重，允许 `rho/theta/phi` 经动态传播间接作用速度、姿态和零偏。
3. 重新定义量测边界：若允许加入 `rhodot`、多站雷达或速度投影，必须说明这不是原 `rho/theta/phi` 场景的直接结论。
4. 先通过 screen 标准：`K_better_fraction`、`K_gain`、stress-window RMSE 或 NEES 至少同时出现机制和性能证据，再进入 50 MC formal。

### PPT 口径

中期 PPT 中第 3 章只写路线 A；路线 B 作为后续待决策方向。不能写“RFOC 已经完成正式实验”，也不能写“RFOC 在新场景已优于 CKF”。
