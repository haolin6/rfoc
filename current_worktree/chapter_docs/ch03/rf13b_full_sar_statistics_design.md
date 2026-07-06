# RF13-B full SAR statistics 必要性复核设计

更新时间：2026-07-06

本文档记录 RF13-A EXP-008 失败后的下一轮实验定义。RF13-B 不再被视为 RF13-A 的自然升级，而是一个重新立题的必要性复核：

```text
北京 SAR/INS 正例中的 RF-SUF 优势，是否依赖 RF13-A 尚未包含的 full SAR statistics？
```

## 1. 立题原因

RF13-A 已经证明：

- 地面 matching-area schedule 可以在 tracking runner 中连通；
- 每帧单 active landmark 和 `0.627` 的切换比例并不会自动激活 RF-SUF；
- RF13-A 10MC screen 的 `RF-SUF-only` 为 `K_better_fraction=0.225`、`K_gain=-0.062`。

因此，不能继续把“匹配区 schedule 形式”当成充分条件。若还要解释北京正例，就必须检查 RF13-A 没有包含的统计因素：

- SAR Doppler 是 Hz 单位：`fd=(2/lambda)*v^T u`，而 RF13-A 仍是 m/s range-rate；
- SAR 匹配区位置误差进入等效量测协方差：`R_eq = R + landmark_std^2 J_lm J_lm^T`；
- SAR 视场/可见性约束会改变可选 matching-area 分布。

## 2. RF13-B 最小实现范围

本轮只做 full SAR statistics 的最小必要性复核，不再修改 RF-SUF / OC 主体算法。

必须实现：

- 新增 measurement model：`sar_rd`；
- 新增 scenario：`rf13b_sar_matching_stats`；
- 沿用 RF13-A 的 landmark schedule 生成方式，先不重新实现北京 `first_select/greedy_rec` 完整流程；
- 量测定义：

```text
r = landmark - p
rho = ||r||
u = r / rho
fd = (2/lambda) * v^T u
z = [rho; fd]
```

- Jacobian：

```text
H_rho_p = -u^T
H_fd_p = (2/(lambda*rho)) * (v_r u^T - v^T)
H_fd_v = (2/lambda) * u^T
```

- 等效噪声：

```text
J_lm = [u^T; -H_fd_p]
R_eq = diag([sigma_R^2, sigma_fd^2]) + landmark_std^2 * (J_lm * J_lm^T)
```

默认参数取北京正例：

| 参数 | 值 |
| --- | ---: |
| `lambda` | `0.03 m` |
| `sigma_R` | `3 m` |
| `sigma_fd` | `20 Hz` |
| `landmark_std` | `8 m` |
| `dt_radar` | `0.60 s` |

## 3. 需要新增的诊断

RF13-B 必须额外记录：

- `R_eq_trace_update`；
- `R_eq_diag_update`；
- `fd_hz_update`；
- `equiv_range_rate_update = lambda/2 * fd`；
- top/bottom K-gain update 中的 `R_eq` 尺度。

如果 `R_eq` 过大导致更新退化，RF13-B 负结果应解释为“landmark uncertainty 支配量测，不再是 RF 点云统计问题”。

## 4. 运行阶段

| 阶段 | phase | MC | 目的 |
| --- | --- | ---: | --- |
| debug | `debug` | 1 | 检查 `sar_rd`、`R_eq`、Hz Doppler 和 report 是否数值稳定 |
| screen | `screen` | 10 | 判断 full SAR statistics 是否恢复 RF 机制苗头 |
| formal | `formal` | 50 | 只有 screen 通过才运行 |

## 5. 通过与回撤标准

RF13-B screen 通过标准：

- RF-SUF-only `K_better_fraction >= 0.60`；
- RF-SUF-only `K_gain >= 0.02`；
- `Pzz/Pxz/K` used-vs-std diff 至少达到 RF10 的 `1e-1` 量级；
- stress-window 位置或速度 RMSE 优于 CKF 至少 `3%`；
- 若 OC 变体有收益，必须用 CKF+OC-like 控制隔离。

若 RF13-B debug 已经出现数值不稳定、`R_eq` 支配更新或 RF-SUF-only 明显负响应，则不进入 screen，先把结果作为 full SAR statistics 的 debug 负证据记录。

若 RF13-B screen 仍失败，回撤表述为：

```text
即使补入 SAR Hz Doppler 和 landmark_std 等效 R，当前 tracking runner 仍不能复现北京 SAR/INS 中的 RF-SUF 机制优势。
因此北京正例很可能还依赖完整 INS/SAR 动力学、候选匹配区选择流程或其它场景耦合；第 4 章保持能力边界结论。
```

## 6. 不应做的事

- 不直接 50MC formal；
- 不把 RF13-B debug 单次正结果写成正例；
- 不同时改 RF-SUF 后验重构、OC 权重或过程噪声；
- 不把 RF13-B 和 RF14 多帧 OC 混在同一次实验里。

## 7. 执行结果（EXP-009）

RF13-B 已完成 debug 和 screen：

- runner scenario：`rf13b_sar_matching_stats`；
- debug：1 次 MC；
- screen：10 次 MC；
- 归档目录：`thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-009/`。

### 7.1 连通性和统计尺度

RF13-B 数值稳定，没有出现 `R_eq` 奇异或更新崩溃：

- candidate landmarks：252；
- preloaded landmarks：50；
- active unique landmarks：8；
- landmark switch fraction：`1.000`；
- 平均 `R trace` 约 `4.968e+02`；
- top/bottom update 的 `fd` 约为 `1.0e4-1.25e4 Hz`，等效 range-rate 约 `150-190 m/s`。

`R_eq` 没有把更新完全压没，反而让量测统计响应幅度明显恢复。

### 7.2 Screen 结果

RF13-B 10MC screen 的 `RF-SUF-only` 结果为：

| 指标 | RF13-B screen |
| --- | ---: |
| `K_better_fraction` | `0.167` |
| `K_gain` | `-0.136` |
| `Pzz/Pxz/K` used-vs-std diff | `1.238e-01 / 4.640e-02 / 1.520e-01` |
| stress position gain vs CKF | 约 `-1.5%` |
| stress velocity gain vs CKF | 约 `-0.6%` |

该结果没有达到 screen 机制线，也没有性能收益。与 RF13-A 相比，full SAR statistics 把 `Pzz/K` 响应幅度从 `1e-2` 提高到 `1e-1`，但方向仍然是负的。

### 7.3 结论

RF13-B 给出的边界比 RF13-A 更细：

```text
full SAR statistics 能恢复 RF 点云到量测统计的响应幅度，
但在当前 tracking runner 中不能保证响应方向朝 high-sample reference 改善。
```

因此，当前不能把北京 SAR/INS 正例解释为“schedule + Hz Doppler + R_eq”三者的简单组合。北京正例很可能还依赖完整 INS/SAR 动力学、候选匹配区选择流程、轨迹/误差结构或其它场景耦合。

### 7.4 后续决策

RF13-B 不进入 formal，也不继续做 R 标量扫描或 schedule 微调。后续已转向 RF14-A 多帧信息 OC 并完成 EXP-010，结论仍为负；因此当前若目标是论文交付，应回到能力边界写作，若继续实验则只能重新立题更高保真北京链条复核。
