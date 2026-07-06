# RF13 真实 SAR 匹配区 proxy 设计

更新时间：2026-07-06

本文档把 `rfoc_next_experiment_decision_matrix.md` 中的 RF13 继续细化为可实现实验设计。RF13-A 已按本文档完成 1MC debug 和 10MC screen，并归档为 EXP-008；当前结论是最小 landmark schedule proxy 未通过机制筛选，不应直接进入 formal。

## 1. 设计动机

RF10 说明 `range+Doppler` 比 `rho/theta/phi+3rhodot` 更接近 RF-SUF 激活条件，但固定单站仍未过筛。RF11 尝试把 reference center 任意切换，结果反而削弱 RF10 的 `Pzz/Pxz/K` 响应。这说明 RF13 不能继续做“任意 switching reference centers”，而要从北京 SAR/INS 正例中抽取真实匹配区语义。

北京项目中的关键机制不是“雷达站在空间中切换”，而是：

```text
飞行器沿轨迹运动 -> 地面候选匹配区/landmark 可见性变化 -> 离线只搭载 50 个匹配区 -> 每个 SAR 更新只选一个当前可见且信息增益较好的匹配区 -> 对该地标形成 range + Doppler 量测。
```

因此 RF13 的目标是验证：

> 在 tracking runner 中，如果把 RF10 的固定 `range+Doppler` 观测改为“地面匹配区计划驱动的 `range+Doppler` 观测”，RF 点云 shape 是否能更稳定地转化为正的 `Pzz/Pxz/K` reference 响应。

## 2. 北京正例可迁移语义

从北京项目文档和代码读取到的可迁移语义如下。

| 维度 | 北京项目线索 | RF13 迁移方式 |
| --- | --- | --- |
| 更新频率 | SAR 步长 `0.6 s`，60 次 SAR 更新 | RF13 使用 `dt_radar=0.60 s`，总时长先不超过 36 s |
| 匹配区数量 | 2000 个候选网格，离线搭载 50 个 | RF13 先用较小候选集，保留“离线搭载/筛选”语义 |
| 可见性 | `range <= 40 km`，横向距离约束，look angle 45 deg，beam width 30 deg | RF13-A 可先用简化可见性；RF13-B 再按 SAR 视场约束 |
| 每帧选择 | 每个 SAR 更新只选一个匹配区 | RF13 必须每个 update 只有一个 active landmark |
| 选择策略 | `greedy_rec` 用 Fisher/协方差递推选择搭载匹配区；更新时用 trace/P_update 选择当前 best landmark | RF13 不随机切换，按预计算或在线信息增益生成 schedule |
| 量测 | `range + Doppler`，`fd=(2/lambda)*v^T u` | RF13 保留 `range+Doppler`；若做 RF13-B，采用 Hz Doppler 和 `lambda=0.03` |
| 匹配区误差 | landmark_std = 8 m，进入等效 R：`R_eq = diag([sigma_R^2,sigma_fd^2]) + landmark_std^2 * J_lm J_lm^T` | RF13-B 应加入 `landmark_std` 等效 R；RF13-A 可先固定 R，避免一次改动过大 |
| 正例机制指标 | clean SAR/INS 中匹配区切换比例约 0.800，RF-SUF-only `Kbetter≈0.980`、`Kgain≈0.854` | RF13 debug 至少报告 landmark 切换比例和 RF reference 指标 |

## 3. RF11 为什么不等价

RF11 的操作是把 `range+Doppler` 的 reference center 在几个空间点之间按周期切换。它缺少三件事：

1. 没有 ground landmark / matching-area 的“目标对地观测”语义；
2. 没有 SAR 可见性约束，也没有离线搭载 50 个匹配区；
3. 没有按 Fisher/协方差递推形成的每帧最佳匹配区 schedule。

因此 RF11 的失败只能说明“任意站位切换不足”，不能排除真实 SAR 匹配区语义。

## 4. 推荐实现分层

### RF13-A：最小 landmark schedule proxy

目的：用最小改动验证“地面 landmark schedule”是否比 RF11 任意 switching 更接近北京正例。

建议实现：

- 新增 scenario：`rf13_sar_matching_proxy`。
- 量测仍用 runner 现有 `rd` 两维模型和当前 m/s range-rate 口径，避免先引入 Hz Doppler 和 `R_eq` 改动。
- 新增 `measurement_station_mode='landmark_schedule'`，但语义改成“每个 update 的地面 landmark center”，不再写成 radar station。
- 在 `generate_tracking_scene` 中根据真值轨迹生成 candidate landmark grid，并预计算 `update_radar_positions` 或新的 `update_landmark_positions`。
- schedule 生成规则：
  1. candidate landmarks 放在轨迹附近一侧或两侧，z=0；
  2. 每个 update 计算可见候选和 `range/rhodot` 信息增益；
  3. 从预加载候选中选择当前 trace/Fisher gain 最大者；
  4. 目标切换比例控制在 `0.6-0.9`，优先接近北京正例的 `0.8`。
- 报告中必须输出：active landmark index、switch fraction、range、rhodot、top/bottom K-gain update。

RF13-A 的价值是低风险连通性检查；它还不能完全代表北京 SAR，因为没有 Hz Doppler、look-angle 视场和 landmark_std 等效 R。

### RF13-B：SAR measurement statistics proxy

目的：如果 RF13-A 的 debug 机制响应不差于 RF10，再加入更接近北京正例的 SAR 统计。

建议实现：

- 新增 measurement model：`sar_rd`。
- 量测定义：

```text
r = landmark - p
rho = ||r||
u = r / rho
fd = (2/lambda) * v' * u
z = [rho; fd]
```

- Jacobian 对应北京 `compute_sar_measurement_model.m`：

```text
H_R_p = -u'
H_fd_p = (2/(lambda*rho)) * (v_r*u' - v')
H_fd_v = (2/lambda) * u'
```

- 等效噪声：

```text
J_lm = [u'; -H_fd_p]
R_eq = diag([sigma_R^2, sigma_fd^2]) + landmark_std^2 * (J_lm * J_lm')
```

- 参数优先取北京正例：

| 参数 | 推荐值 |
| --- | ---: |
| `lambda` | `0.03 m` |
| `sigma_R` | `3 m`，debug 可先放宽到 `10-20 m` 观察稳定性 |
| `sigma_fd` | `20 Hz` |
| `landmark_std` | `8 m` |
| `dt_radar` | `0.60 s` |

RF13-B 才能用于回答“真实 SAR 统计是否能在 tracking runner 中复现正例机制”。

## 5. 实验阶段

| 阶段 | 命名 | MC | 目的 | 是否可作结论 |
| --- | --- | ---: | --- | --- |
| design | `rf13_sar_matching_proxy_design.md` | 0 | 明确实现边界、指标和回撤 | 否 |
| debug-A | `rf13_sar_matching_proxy_debug` | 1 | 检查 schedule、switch fraction、diagnostics 是否正常 | 否 |
| screen-A | `rf13_sar_matching_proxy_screen` | 10 | 判断 landmark schedule proxy 是否值得进入 SAR 统计增强 | 可作负/苗头证据 |
| debug-B | `rf13_sar_matching_stats_debug` | 1 | 检查 `sar_rd + R_eq` 的数值稳定性 | 否 |
| screen-B | `rf13_sar_matching_stats_screen` | 10 | 判断完整 SAR proxy 是否过筛 | 可作正/负边界证据 |
| formal | `rf13_sar_matching_proxy_formal` | 50 | 只有 screen 过线后才运行 | 可作正式结果 |

## 6. 通过与回撤标准

RF13 screen 通过标准沿用任务文档：

- RF-SUF-only `K_better_fraction >= 0.60`；
- RF-SUF-only `K_gain >= 0.02`；
- `Pzz/Pxz/K` 中至少两个统计响应保持 RF10 量级或更强；
- stress-window 位置或速度 RMSE 至少优于 CKF `3%`，且全时段 RMSE 不明显恶化；
- 若 OC 有收益，必须用 CKF+OC-like 控制隔离 RF 和 OC。

RF13-A debug 的最低连通标准：

- active landmark 切换比例在 `0.6-0.9` 之间；
- update geometry 中 range/rhodot 分布不退化为固定单站；
- RF-SUF-only 的 `Pzz/Pxz/K` used-vs-std diff 不低于 RF11 的 `1e-3` 量级；
- 若 debug 已明显低于 RF11，则不进入 10MC screen，先修 schedule。

若 RF13-B screen 仍失败，回撤结论写为：

```text
即使引入更真实的 SAR 匹配区 schedule、range+Doppler 统计和 landmark_std 等效 R，
当前 tracking runner 仍不能稳定复现北京 SAR/INS 中的 RF-SUF 机制优势。
因此第 4 章保持能力边界表述，不再继续追逐正向 RFOC tracking 场景。
```

## 7. 需要记录的额外诊断

RF13 不能只记录原有 RMSE / K 指标，还必须新增或导出以下几项：

| 诊断 | 用途 |
| --- | --- |
| `landmark_switch_fraction` | 判断是否真的形成匹配区切换 |
| `active_landmark_idx_update` | 追踪每帧匹配区选择 |
| `active_landmark_pos_update` | 画出地面匹配区和轨迹关系 |
| `visible_candidate_count_update` | 判断是否有真实可见性选择 |
| `selected_range_update` | 对比 RF10/RF11 的 range 分布 |
| `selected_doppler_update` 或 `selected_rhodot_update` | 对比正/负 K-gain 时段 |
| `R_eq_trace_update` | RF13-B 中判断 landmark_std 是否支配 R |
| `top/bottom K-gain grouped by switch/no-switch` | 判断收益是否来自切换帧 |

## 8. 实现顺序

建议代码实现顺序：

1. 在 cfg 中增加 RF13 scenario，但先不改变算法组。
2. 在 `generate_tracking_scene` 中增加 landmark candidate / schedule 生成，先复用 `rd` measurement。
3. 在 report 和 geometry plot 中把 `measurement_station_mode='landmark_schedule'` 写成 matching-area proxy，不再写成 switching station。
4. 跑 1MC debug，检查 schedule 和输出文件。
5. 归档 EXP-008，写中文实验记录。
6. 如果 RF13-A debug 正常，再做 10MC screen。
7. 只有 RF13-A screen 有机制苗头，才实现 RF13-B 的 `sar_rd + R_eq`。

## 9. 不应做的变体

当前不应做：

- 继续 RF11 的任意周期 switching；
- 只把 RF10 的 positive window 复制多次；
- 未看 schedule 质量就直接 50MC formal；
- 没有 CKF+OC-like 控制就解释 OC 收益；
- 把 RF13-A 当成完整 SAR 正例。

RF13-A 是“更真实 schedule 的最小 proxy”，RF13-B 才是“更真实 SAR 统计的 proxy”。两者都失败时，论文应保留能力边界结论。

## 10. RF13-A 执行结果（EXP-008）

RF13-A 已完成实现与运行：

- runner scenario：`rf13_sar_matching_proxy`；
- debug：1 次 MC；
- screen：10 次 MC；
- 归档目录：`thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-008/`。

### 10.1 连通性检查

RF13-A 的 schedule 连通性成立：

- candidate landmarks：252；
- preloaded landmarks：50；
- active unique landmarks：14；
- landmark switch fraction：`0.627`；
- update-level profile 已输出 active landmark index、visible count、switch flag、selected range/rhodot 和 top/bottom K-gain updates。

这说明 RF13-A 没有退化为固定单站；它确实形成了每帧 active matching area 的 schedule。

### 10.2 机制筛选结果

RF13-A 10MC screen 的 `RF-SUF-only` 结果为：

| 指标 | RF13-A screen |
| --- | ---: |
| `K_better_fraction` | `0.225` |
| `K_gain` | `-0.062` |
| `Pzz/Pxz/K` used-vs-std diff | `3.098e-03 / 2.434e-03 / 1.173e-02` |
| stress position gain vs CKF | 约 `0.0%` |
| stress velocity gain vs CKF | 约 `0.6%` |

该结果没有达到 screen 机制线 `K_better_fraction >= 0.60` 且 `K_gain >= 0.02`。它的 `Pzz/Pxz/K` 差异高于 RF11 的 `1e-3` 量级，但远低于 RF10 的 `1e-1` 量级。

### 10.3 结果解释

RF13-A 的负结果说明：

```text
地面 matching-area schedule 形式、较高切换比例、以及每帧单 active landmark，
并不能单独把 RF 点云 shape 稳定转化为更好的 Kalman gain。
```

这进一步排除了“RF11 失败只是因为没有真实匹配区 schedule 名字”的解释。当前更合理的判断是，北京 SAR 正例还依赖 RF13-A 尚未包含的统计细节，包括 full SAR Hz Doppler、look-angle / beam 可见性和 landmark_std 等效 R。

### 10.4 是否进入 RF13-B

按本文档原 gate：“只有 RF13-A screen 有机制苗头，才实现 RF13-B”。RF13-A screen 没有机制苗头，因此当前不应把 RF13-B 作为自然升级继续推进。

如果仍要做 RF13-B，需要把它重新定义为一个新问题：

```text
完整 SAR 统计（Hz Doppler + R_eq + SAR 视场可见性）是否是北京正例不可缺少的条件？
```

在这个定义下，RF13-B 可以作为“必要条件复核”运行，但不能再写成 RF13-A 已经支持的正向延伸。

### 10.5 RF13-B 后续执行记录

后续已按 10.4 的新问题定义执行 RF13-B，并另行形成 `rf13b_full_sar_statistics_design.md` 与 EXP-009 归档：

- runner scenario：`rf13b_sar_matching_stats`；
- 补入 `sar_rd`、Hz Doppler、`lambda=0.03` 和 landmark_std 等效 `R_eq`；
- debug 1MC 与 screen 10MC 均已完成；
- screen 中 RF-SUF-only `K_better_fraction=0.167`、`K_gain=-0.136`；
- `Pzz/Pxz/K` used-vs-std diff 为 `1.238e-01 / 4.640e-02 / 1.520e-01`。

这说明 RF13-B 恢复了 RF 点云到量测统计的响应幅度，但没有恢复正向 reference 优势。RF13 线当前应作为负边界关闭，不再继续 schedule、Doppler 尺度或 `R_eq` 的小修小补。
