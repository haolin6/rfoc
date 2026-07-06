# 第 3 章 RFOC 能力边界表述草案

更新时间：2026-07-06

本文档是 EXP-010 之后的回撤/缩圆产物，用于把 RF09-RF14 的实验碎片整理成第 3 章可使用的边界逻辑。它不是最终论文正文，但可以作为后续 `writing_brief` 或论文草稿的直接输入。

## 1. 当前结论类型

当前更适合采用任务文档 T08 的结果 B：

> 尚未找到可作为第 3 章正向性能优势的 RFOC tracking 场景，但已经形成较清楚的能力边界：RFOC 的 RF 点云继承能否起作用，关键不在于状态是否名义可观，也不在于点云是否发生形状变化，而在于当前量测统计结构能否把这种点云形状转化为更接近 reference 的 `Pzz/Pxz/K`。

因此，当前不宜写成“RFOC 在第 3 章 tracking 场景中已经有效”。更稳妥的写法是：第 3 章实验揭示了 RFOC 在不同量测结构下的适用边界，并说明为什么当前 `rho/theta/phi` 及其简单扩展不足以稳定复现北京 SAR/INS 正例。

## 2. 可以支撑的机制链

当前证据支持的机制链是：

```text
上一拍后验点云传播形状
  -> 量测非线性统计响应 Pzz / Pxz / K
  -> 相对 high-sample reference 的 Kalman gain 误差变化
  -> stress-window RMSE / NEES / coverage 是否跟随改善
```

其中真正的分界点在第二步：RF 点云形状必须被量测模型“看见”，并转化为更好的 `Pzz/Pxz/K`。如果只是在状态空间里形成不同点云，但量测统计几乎不变，RF-SUF 不能形成稳定收益。

## 3. 证据索引

| 证据 | 实验现象 | 支撑的边界判断 |
| --- | --- | --- |
| RF09 多视线 `rhodot` | 速度 Fisher rank 提升到 `3` 后，RF-SUF-only 仍未通过；白化 reference 后为 `K_better_fraction=0.031`、`K_gain=-0.355` | 速度子空间直接满秩可观不是充分条件 |
| RF09 shape 诊断 | `sigma_gram_diff=0.164`、`pair_symmetry_err=0.157`，但 `Pzz/Pxz/K` diff 只有 `1e-4` 量级 | RF 点云形状变化本身不是充分条件 |
| SAR 正例对照 | clean SAR `range+Doppler` 中 `Pzz/Pxz/K` diff 为 `1e-2` 量级，`K_better_fraction=0.983`、`K_gain=0.587` | `range+Doppler` 的量测统计结构能把 RF 点云形状转成正收益 |
| RF09 postprop reference | postprop reference 将 RF09 从 `0.031 / -0.355` 缓和到 `0.318 / -0.030`，但仍不过线 | Gaussian reference 不是 RF09 失败的主因 |
| RF10 `range+Doppler` | RF-SUF-only 达到 `K_better_fraction=0.566`、`K_gain=0.116`，`Pzz/Pxz/K` diff 到 `1e-1` 量级 | 把 tracking runner 改成 `range+Doppler` 会显著接近 RF 激活条件 |
| RF11 switching | 任意 reference station switching 后 `K_better_fraction=0.164`、`Pzz/Pxz/K` diff 降到 `1e-3` 量级 | 任意切换不是北京 SAR 匹配区演化的等价替代 |
| RF10 R 尺度复核 | `R x0.5` screen 仍未过线，`R x2` debug 的 RMSE 单次改善不伴随 RF 机制 | RF10 缺口不是简单 R 标量问题 |
| RF10 update profile | 正响应集中在 `9.6-14.4 s` 接近段和 `46.4 s` 恢复点，负响应集中在 `20.8-30.4 s` | `range+Doppler` 是入口，但正响应依赖局部几何/时段 |
| RF12/RF12-b | RF12-b debug 曾过线，10 次 screen 回落到 `K_better_fraction=0.429`、`K_gain=0.099`，RMSE 基本不动 | 裁剪局部正响应不能稳定构造正例 |
| RF13-A matching-area schedule | schedule 连通：252 candidates、50 preloaded、14 active unique landmarks、switch fraction=`0.627`；10MC screen 中 RF-SUF-only 为 `K_better_fraction=0.225`、`K_gain=-0.062` | 地面 matching-area schedule 形式和较高切换比例仍不是充分条件 |
| RF13-B full SAR statistics | `sar_rd + R_eq` 让 `Pzz/Pxz/K` diff 恢复到 `1.238e-01 / 4.640e-02 / 1.520e-01`，但 RF-SUF-only 为 `K_better_fraction=0.167`、`K_gain=-0.136` | 量测统计响应幅度不是充分条件；响应方向必须朝 high-sample reference 改善 |
| RF14-A multi-frame information OC | `RF-SUF+MultiFrameOC` screen 为 `K_better_fraction=0.487`、`K_gain=0.020`，stress RMSE 相对 `CKF+MultiFrameOC-like` 无收益 | 低成本多帧 OC 权重不能把 RF10 苗头转成 RF 可归因性能优势 |

## 4. 当前可写的论文逻辑

可以写成如下逻辑：

1. 在纯 `rho/theta/phi` tracking 场景下，量测直接约束位置，RF-SUF 与 CKF 的统计积分结果几乎重合，因此难以体现 RF 点云继承优势。
2. 加入单站或多视线 `rhodot` 后，速度方向的名义可观性增强，但 RF-SUF-only 仍不能稳定优于 high-sample reference，说明“速度可观”不是充分条件。
3. 通过 shape 诊断可以看到 RF 点云确实不同于 CKF 标准点云，因此失败位置不是点云没有变化，而是该变化没有被当前量测统计结构有效利用。
4. SAR `range+Doppler` 正例和 RF10 tracking `range+Doppler` 对照说明，量测统计结构是关键入口：当量测模型能放大 RF 点云在 `Pzz/Pxz/K` 上的差异时，RFOC 才出现机制苗头。
5. RF11、R 尺度复核、RF12 局部窗口复核、RF13-A matching-area schedule、RF13-B full SAR statistics 和 RF14-A multi-frame information OC 进一步说明，这个机制苗头不能靠任意几何切换、简单调 R、挑选局部窗口、最小地面匹配区 schedule、单独补齐 SAR 量测统计或低成本多帧 OC 权重来稳定放大。
6. 因此，第 3 章当前最诚实的结论是能力边界：RFOC 适用于量测统计能稳定利用后验点云传播形状的场景；在当前 `rho/theta/phi` 及简单 `rhodot` 扩展下，不适合作为正向性能优势主线。

## 5. 不能写成的结论

- 不能写“第 3 章已经证明 RFOC 提升了 tracking 性能”，因为目前没有 10MC screen 同时通过机制和性能标准。
- 不能写“有 Doppler 或 range-rate 就足够”，因为 RF08/RF09 失败，RF10 也只是机制苗头。
- 不能写“匹配区切换是充分条件”，因为 SAR 量测替换消融、RF11 任意 switching 和 RF13-A 最小 matching-area schedule 都没有支持这个说法。
- 不能把 OC-only、CKF+OC-like 或协方差保守化产生的一致性变化归因于 RF-SUF。
- 不能把 RF14-A debug 单次苗头写成新 OC 正例；必须引用 10MC screen 中 `RF-SUF+MultiFrameOC` 相对 `CKF+MultiFrameOC-like` 无收益的结果。
- 不能把 RF12-b debug 单次过线写成稳定正例；必须引用 10MC screen 的失败结果。
- 不能把 RF13-A 或 RF13-B 写成 SAR 正例；RF13-A 没有 full SAR statistics，RF13-B 虽补入 `sar_rd + R_eq`，但 10MC screen 方向为负。

## 6. 后续分叉

如果继续做一轮最终验证，应换维度，而不是继续裁剪 RF10 局部窗口：

1. 更高保真北京链条复核：若导师要求继续解释北京正例，需要迁移完整 INS/SAR 动力学、candidate selection 和误差结构，而不是继续 RF13/RF14 tracking proxy 小修。
2. 论文收口路线：若不再跑实验，直接进入 T08-B，把当前材料写成“能力边界 + 算法适用条件 + 切换算法必要性”的章节逻辑。

推荐优先级是先走第 2 条，把已有证据整理成可写口径；只有当论文还需要解释北京正例内部差异时，再启动第 1 条，并把它明确写成高保真链条复核，而不是把 RF13-A/RF13-B/RF14-A 直接 formal 化。
