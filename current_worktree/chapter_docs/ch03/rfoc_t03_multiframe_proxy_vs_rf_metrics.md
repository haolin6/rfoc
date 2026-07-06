# T03 多帧可观性 proxy 与 RF 机制指标对照

更新时间：2026-07-05

本文档补强 T03“动力学耦合与多帧可观性边界”的证据链。核心目的不是新增正向实验，而是把“多帧 Fisher / pseudo-CRLB proxy 显示可观性增强”和“RF-SUF / RFOC 是否真正被激活”分开判定，避免在论文中把可观性 proxy 过度解释为 RFOC 性能优势。

## 1. 判定问题

需要回答的问题是：

```text
多帧动态传播能够让速度信息在累计 Fisher proxy 中出现，
但这是否足以让 RF-SUF 的点云传播形状转化为更好的 Pzz/Pxz/K 和稳定 RMSE/NEES 收益？
```

当前证据给出的回答是：不能。多帧可观性 proxy 可以解释“信息理论上进入了速度子空间”，但 RF 激活还需要该信息通过当前量测非线性统计结构转化为更好的 Kalman gain。RF09 与 RF10 的对照尤其关键：RF09 已经达到速度 rank 3，但 RF 机制指标转负；RF10 的速度 rank 较低，却出现更强的 `Pzz/Pxz/K` 响应和正 `K_gain` 苗头。

## 2. 多帧 proxy 本身的含义

来源：`thesis_workflow/experiments/ch03_rfoc_tracking/results/observability_proxy/ch03_multiframe_observability_proxy_report.md`

| proxy 条件 | 位置 rank | 速度 rank | pseudo-CRLB 位置 | pseudo-CRLB 速度 | 可支持结论 | 不可支持结论 |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| 单帧 `rho/theta/phi` | 3 | 0 | 未作为最终曲线结论使用 | Inf | 单帧位置型量测不直接观测速度 | 不能说明 RF-SUF 一定失败 |
| 多帧累计 `rho/theta/phi` proxy | 3 | 第 2 帧起可到 3 | 60 帧约 10.227 | 60 帧约 0.342 | 动力学传播可以让速度信息在累计 Fisher proxy 中出现 | 不能证明 RF-SUF / RFOC 优于 CKF |

解释：这个 proxy 只说明“从量测和动力学角度，速度方向不是永远不可观”。它不是滤波器性能实验，也不包含 RF 点云 reference、`Pzz/Pxz/K` 统计或 OC 约束，因此不能直接作为 RFOC 有效性的证据。

## 3. 场景对照表

| 场景 | 信息/动力学变化 | proxy rank | pseudo-CRLB | RF 机制指标 | 性能/一致性现象 | T03 判定 |
| --- | --- | --- | --- | --- | --- | --- |
| RF03 low-rate + INS drift | 降低雷达更新率并增加惯导漂移压力 | pos 3 / vel 0 | pos `5.228e3` / vel `Inf` | `K_better_fraction=0.497`，`K_gain≈0` | RF-SUF-only 与 CKF 基本重合 | 动力学压力本身不足 |
| RF04 S-turn | 引入普通 S-turn 机动 | pos 3 / vel 0 | pos `2.404e3` / vel `Inf` | `K_better_fraction=0.506`，`K_gain≈0` | RMSE/NEES 未形成 RF 可归因收益 | 普通机动不足 |
| RF08 single `rhodot` | 增加单站径向速度通道 | pos 3 / vel 1 | pos `7.159e2` / vel `0.640` | `K_better_fraction=0.484`，`K_gain≈0` | 速度 rank 提升但 RF-SUF-only 未通过 | 一条速度投影不足 |
| RF09 3 `rhodot` whitened | 增加多视线径向速度，使速度 rank 满秩 | pos 3 / vel 3 | pos `6.053e2` / vel `53.60` | `K_better_fraction=0.031`，`K_gain=-0.355` | 白化 reference 后负结果更明确 | 速度 rank 满秩仍非充分条件 |
| RF10 `range+Doppler` | 改为 SAR-like `range+Doppler` 量测统计 | pos 2 / vel 1 | pos `5.454e3` / vel `0.640` | `K_better_fraction=0.566`，`K_gain=0.116` | stress-window RMSE 仅小幅改善，仍未过 screen 线 | 量测统计结构比 rank 更接近关键瓶颈 |
| RF12-b tight-positive-kernel | 裁剪/重复 RF10 局部正响应窗口 | pos 2 / vel 1 | pos `5.105e2` / vel `0.640` | 10MC `K_better_fraction=0.429`，`K_gain=0.099` | debug 单次过线但 screen 回落，RMSE 基本不动 | 局部正响应不能稳定复现正例 |

## 4. 关键解释

1. 多帧 Fisher / pseudo-CRLB proxy 可以作为“可观性背景证据”，说明 `rho/theta/phi` 量测在动态传播后并非完全没有速度信息。
2. RF09 是 T03 的关键反例：速度 Fisher rank 已经达到 3，但 RF-SUF-only 在白化 reference 下变为明确负结果，说明 rank 满秩不是 RF 激活的充分条件。
3. RF10 是 T03 与 T01/T05 的交叉证据：它的速度 rank 低于 RF09，却出现更强 `Pzz/Pxz/K` used-vs-std 差异和正 `K_gain` 苗头，说明量测非线性统计结构是否利用 RF 点云形状，比 rank 数值本身更关键。
4. RF12-b 说明局部 positive update 不能直接拼接成稳定正例；T03 不应继续通过缩短窗口或重复局部片段来制造正结果。

## 5. 论文使用口径

可以写：

```text
多帧 Fisher proxy 表明，纯位置型量测在动态传播下可以逐步向速度子空间传递信息；
但 RF03、RF04、RF08 和 RF09 的负结果说明，可观性增强并不等价于 RF-SUF 机制激活。
只有当后验点云传播形状能够经量测非线性统计结构转化为更优 Pzz/Pxz/K 时，
RFOC 才可能表现出可观测的机制收益。
```

不应写：

```text
多帧 CRLB 曲线证明 RFOC 有效。
速度 Fisher rank 满秩即可激活 RF-SUF。
RF10 或 RF12-b 已经构成第 3 章 tracking 场景的稳定正例。
```

## 6. 对 T03 完成状态的影响

补充本表后，T03 可以从“缺正式对照表”更新为“证据已补强，但仍不是正向充分验证”。更准确的状态是：

```text
T03 已足够支撑 T08-B 能力边界结论；
但没有完成强机动独立 formal，也不能支撑动力学路线的正向有效性声明。
```

因此，除非导师明确要求“强机动三档 formal”来补完整性，当前不建议继续沿普通机动、rank 满秩或 RF10 局部窗口方向追加实验。若问题转向解释北京 SAR/INS 正例差异，应另立更高保真北京链条复核，而不是回到 RF13 tracking proxy。
