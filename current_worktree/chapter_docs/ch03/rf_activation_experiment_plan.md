# 第 3 章 RF-SUF / RF-OC 有效场景探索计划

更新时间：2026-07-02

## 1. 目标

在固定 15 维 INS 误差状态 `[dp,dv,dtheta,dbg,dba]` 和单雷达 `rho/theta/phi` 量测的边界下，寻找一个能让 RF-SUF / RF-OC 体现能力的场景。

本轮探索不加入 Doppler 或 range-rate。允许改变目标轨迹、雷达几何、量测更新率、IMU 噪声、零偏漂移和机动形式。

## 2. 验收标准

### 2.1 筛选阶段

- `K_better_fraction >= 0.60`。
- `K_gain >= 0.02`。
- stress window 内 RF-SUF-only 或 RF-SUF+GeomOC 的 RMSE、NEES、coverage 至少一项优于 CKF。
- 如果只有 OC 变保守、RMSE 不改善、reference 不改善，则判为失败。

### 2.2 正式阶段

- 机制：`K_better_fraction >= 0.65` 且 `K_gain >= 0.05`。
- 性能：stress window 内位置或速度 RMSE 至少优于 CKF 5%。
- 全局：全时段 RMSE 不得比 CKF 恶化超过 2%。
- 一致性：NEES 更接近理论维度 3，coverage 更接近 0.95。
- 结论必须区分 RF-SUF 起作用、OC 起作用、RF+OC 共同起作用。

## 3. 实验阶梯

| ID | 阶段 | 场景 | 机制假设 | 文档 |
| --- | --- | --- | --- | --- |
| RF00 | formal 50 MC | 当前 CV truth + 名义 INS + 单雷达 `rho/theta/phi` | 确认当前 RF 近似 CKF 不是小样本偶然 | `rf00_baseline_formal_report.md` |
| RF01 | screen 10 MC | 中轴弱几何 | 某一角度维几何变差后，非线性可能让 RF 改变 `Pzz/Pxz/K` | `rf01_axis_weak_geometry_report.md` |
| RF02 | screen 10 MC | 近距离高速掠过 | `atan2` 曲率和角度快速变化可能放大 CKF 重采样损失 | `rf02_close_fast_pass_report.md` |
| RF03 | screen 10 MC | 低更新率 + INS 漂移 | 长预测段和零偏漂移可能放大后验点云传播差异 | `rf03_low_rate_ins_drift_report.md` |
| RF04 | screen 10 MC | S-turn 机动轨迹 | 机动增强位置、速度、姿态误差耦合，使 RF 有真实出口 | `rf04_maneuver_report.md` |
| RF05 | screen/formal | 组合压力候选 | 只组合前面已有机制苗头的因素，不做无依据堆参数 | `rf05_combined_candidate_report.md` |
| RF06 | rethink | 原理复盘 | 若 RF01-RF05 都失败，重新分析状态-量测-可观性关系 | `rf06_principle_rethink.md` |
| RF07 | screen/formal | 理论驱动新场景 | 基于 RF06 的新机制假设重新设计实验并验证 | `rf07_theory_driven_validation_report.md` |

## 4. 文档规则

每个实验必须在运行前写清楚设计动机、机制假设和预期证据；运行后写清楚机制指标、性能指标、是否通过和失败排除了什么。

所有负结果进入 `rf_activation_findings.md`。RF06 必须是原理复盘，不允许写成参数搜索；RF07 必须是 RF06 之后的新实验验证，不能停留在理论分析。

## 5. 已执行状态

截至 2026-07-02，RF00-RF04、RF07、RF07-b 已运行；RF05 因前置场景没有机制苗头而跳过；RF06 已完成原理复盘并在 RF07/RF07-b 后补充复盘。

当前没有找到满足“机制 + 性能”双验收的有效场景。已排除的路线包括：

- 当前平滑 CV 基线不是小样本偶然。
- 单纯中轴弱几何不够。
- 近距离高速角度变化不够。
- 低更新率 + INS 漂移不够。
- 普通 S-turn 机动不够。
- 角度分支边界 + 角度主导后验不够。
- 非线性误差 sigma 传播没有让当前 RF-SUF-only 通过 reference 机制验收。

下一步不建议继续堆场景参数，而应转向机制层面的重新定义：reference 应改为上一拍后验粒子传播 reference，或将 OC 从单帧位置几何权重改为多帧可观性权重 / 位置-速度联合 OC。
