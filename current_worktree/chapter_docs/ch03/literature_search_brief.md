# Chapter 03 Literature Search Brief

## 1. 检索目标

支撑 INS + 雷达 `r/theta/phi` 场景下 RFOC 设计、可观性论述和 CRLB / Fisher 信息验证。

## 2. 必查主题

- INS / 雷达组合导航或目标跟踪。
- 距离、方位角、俯仰角量测模型。
- 可观性约束滤波。
- RFOC / OC / FEJ 类一致性滤波思想。
- CRLB、Fisher 信息矩阵与可观性验证。
- 雷达辅助惯导状态修正。

## 3. 中文关键词

- 惯导 雷达 组合导航
- 雷达量测 距离 方位角 俯仰角
- 可观性约束滤波
- 一致性滤波
- CRLB 可观性
- Fisher 信息矩阵 状态估计
- 雷达辅助惯性导航

## 4. 英文关键词组合

- "inertial navigation" "radar" "observability"
- "INS radar" "range azimuth elevation"
- "observability constrained filter" "state estimation"
- "first estimates Jacobian" "observability"
- "Cramer Rao lower bound" "target tracking" "radar"
- "Fisher information matrix" "observability" "navigation"

## 5. 纳入标准

- 涉及 INS、雷达、目标跟踪或导航状态估计。
- 明确讨论可观性、一致性、CRLB 或 Fisher 信息。
- 能帮助解释 RFOC 为什么需要放到新场景中重新验证。
- 公式、模型或实验设计可迁移到本章。

## 6. 排除标准

- 只讨论 SAR `range + Doppler`，且不能迁移到 `r/theta/phi` 跟踪场景。
- 只做传感器工程介绍，没有估计理论或可观性分析。
- 只谈 CRLB 但和状态估计 / 雷达跟踪无关。

## 7. 重点回答问题

- INS + 雷达 `r/theta/phi` 场景下哪些状态可观？
- OC / RFOC 类方法如何改善一致性？
- CRLB / Fisher 信息能如何支撑可观性论述？
- 从旧 SAR 场景迁移到新跟踪场景时，哪些结论不能直接沿用？

