# 第 3 章 RF-OC 跟踪场景迁移说明

更新时间：2026-07-02

## 1. 本次迁移目标

把旧北京项目中 SAR `range + Doppler` 场景下的 RF-SUF / RF-OC 思想，先迁移到本论文第 3 章需要的单雷达跟踪背景：

```text
15 维 INS 误差状态骨架 + 单雷达 rho / theta / phi 量测
```

本次只做 smoke 迁移，目标是验证算法链路可运行，不把结果写成正式性能结论。

## 2. 已迁移内容

| 模块 | 旧 SAR 场景 | 当前 tracking smoke |
| --- | --- | --- |
| 状态 | 15D INS 误差状态 | 保留 15D 骨架 `[dp,dv,dtheta,dbg,dba]` |
| 运动 | SAR/INS 机械编排 | CV 真值轨迹 + 名义 INS 机械编排 + 15 维误差转移 |
| 量测 | range + Doppler | rho + azimuth theta + elevation phi |
| RF-SUF | 后验 sigma 点继承与协方差匹配 | 已迁移 |
| OC | VelOC / GeomOC | 改为 PosOC / GeomOC |
| 图表 | SAR RMSE / 机制诊断 | tracking RMSE、NIS、NEES/coverage、reference 诊断、Fisher 代理、OC trace |

旧 `VelOC` 没有原样保留，因为 `rho/theta/phi` 不含 Doppler 或 range-rate，单帧直接敏感的是位置子空间。若后续加入径向速度或多普勒量测，可再恢复速度 OC 或位置-速度联合 OC。

## 3. 新量测模型

雷达位置为 `p_r`，目标位置为 `p`：

```text
d = p - p_r
rho = ||d||
theta = atan2(d_y, d_x)
phi = atan2(d_z, sqrt(d_x^2 + d_y^2))
```

量测向量：

```text
z = [rho, theta, phi]^T
```

滤波更新中对 `theta` 和 `phi` 创新做了 `[-pi, pi]` wrap，避免角度跳变污染残差。

## 4. 对照算法

| 算法 | 说明 |
| --- | --- |
| CKF-15D | 每步重新生成 cubature 点 |
| RF-SUF-only-15D | 保留 RF 后验点云继承，不加 OC |
| RF-SUF+PosOC-15D | 在位置子空间施加固定 OC 补偿 |
| RF-SUF+GeomOC-15D | 根据 `rho/theta/phi` 雅可比的局部 Fisher 信息代理生成位置 OC 权重 |

## 5. Smoke 结果

入口：

```matlab
addpath('/Users/haolin6/Documents/paper/thesis_workflow/experiments/ch03_rfoc_tracking/code')
Results = run_ch03_rfoc_tracking_smoke(5);
```

输出：

- `/Users/haolin6/Documents/paper/thesis_workflow/experiments/ch03_rfoc_tracking/results/latest/ch03_rfoc_tracking_smoke_summary.md`
- `/Users/haolin6/Documents/paper/thesis_workflow/experiments/ch03_rfoc_tracking/results/latest/ch03_rfoc_tracking_smoke_summary.csv`
- `/Users/haolin6/Documents/paper/thesis_workflow/experiments/ch03_rfoc_tracking/results/latest/ch03_rfoc_tracking_smoke_rmse.png`
- `/Users/haolin6/Documents/paper/thesis_workflow/experiments/ch03_rfoc_tracking/results/latest/ch03_rfoc_tracking_smoke_diagnostics.png`
- `/Users/haolin6/Documents/paper/thesis_workflow/experiments/ch03_rfoc_tracking/results/latest/ch03_rfoc_tracking_smoke.mat`

5 次 smoke 摘要：

| 算法 | 位置 RMSE / m | 速度 RMSE / m/s | mean NIS | 当前解释 |
| --- | ---: | ---: | ---: | --- |
| CKF-15D | 61.7974 | 4.2002 | 3.0392 | 基线 |
| RF-SUF-only-15D | 61.7974 | 4.2002 | 3.0392 | 与 CKF 几乎重合 |
| RF-SUF+PosOC-15D | 62.7125 | 4.3042 | 2.5804 | 固定位置 OC 偏保守 |
| RF-SUF+GeomOC-15D | 61.8355 | 4.1587 | 2.7845 | 速度略优，但仍非正式优势结论 |

新增诊断摘要：

| 算法 | K gain vs reference | 位置 NEES | 速度 NEES | Fisher rank pos/vel |
| --- | ---: | ---: | ---: | ---: |
| CKF-15D | 0.000 | 4.3627 | 4.3550 | 3 / 0 |
| RF-SUF-only-15D | -0.000 | 4.3627 | 4.3550 | 3 / 0 |
| RF-SUF+PosOC-15D | -0.000 | 2.0099 | 1.3550 | 3 / 0 |
| RF-SUF+GeomOC-15D | -0.000 | 3.0694 | 2.2422 | 3 / 0 |

## 6. 结论边界

- 可以说：RF-SUF / RF-OC 已经从旧 SAR `range + Doppler` 场景移植到单雷达 `rho/theta/phi` 跟踪 smoke 场景，并且 CKF、RF-SUF、PosOC、GeomOC 四条链路均能在名义 INS 机械编排下跑通。
- 可以说：新场景下 OC 的对象需要重新定义，不能沿用旧 `VelOC` 口径。
- 不可以说：RF-OC 在 `rho/theta/phi` 场景已经优于 CKF。
- 可以说：smoke 层已加入单帧 Fisher 代理和 reference 诊断；它们说明当前简化场景中 RF 点云未明显优于标准 CKF 点云，且单帧 `rho/theta/phi` 不直接观测速度。
- 不可以说：本次结果已经完成正式多帧 CRLB / 可观性验证。

## 7. 下一步

2026-07-04 修正：不能把下一步简单写成“加正式 50 次 Monte Carlo”。当前应先做路线决策：

1. 中期采用保守路线：把当前结果定位为新量测场景迁移、诊断体系接入和负结果边界。
2. 若写“可观性边界与一致性修正”，使用已补的多帧 pseudo-CRLB / 可观性代理图，并整理 WeakVelOC / IndirectOC 的一致性修正证据。
3. 若写“RF-OC 正向性能优势”，先重定义 reference、OC 权重和量测边界；只有 screen 同时出现机制指标和性能指标后，才进入正式 50 次 Monte Carlo。
4. 后续若增加机动、弱几何、低更新率、`rhodot` 或多雷达速度投影，需要明确这是新的机制验证边界，不能直接包装成当前 `rho/theta/phi` 场景已经完成。
