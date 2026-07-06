# 第 3 章 RFOC 能力边界探索 Task 文档

更新时间：2026-07-05

## 1. 总目标与范围

本阶段只研究 RF-SUF / OC / RFOC 本身，不纳入 VB、credGate、Student-t、Huber 或其他鲁棒门控模块。当前目标不是预设 RFOC 一定有效，而是找清楚：

1. RFOC 在什么量测、几何、动力学和噪声条件下会体现作用。
2. 如果能找到有效场景，要形成“机制指标 + 性能指标 + 一致性指标”共同支撑的算法逻辑。
3. 如果找不到有效场景，要形成明确的能力边界，说明为什么在当前第 3 章量测条件下不适合继续以 RFOC 作为主算法。

已有事实锚点：

- 正例锚点：北京项目 clean SAR/INS `range + Doppler` 场景中，匹配区频繁切换，RF-SUF 在高采样 reference 诊断中明显优于标准 CKF 点云，VelOC 对速度一致性和速度 RMSE 有明显帮助。
- 负例锚点 A：第 3 章 tracking smoke 的单雷达 `rho/theta/phi` 场景中，RF-SUF-only 与 CKF 基本重合。
- 负例锚点 B：保留原 SAR/INS 轨迹和匹配区切换，只把量测从 `range + Doppler` 改为 `rho/theta/phi` 后，RF-SUF-only 仍未通过机制验收。

## 2. 全局判定口径

每个实验任务都必须同时记录以下四类指标，不允许只看 RMSE：

| 指标类型 | 主要指标 | 用途 |
| --- | --- | --- |
| RF 机制 | `K_better_fraction`、`K_gain`、`Pzz/Pxz/K` 相对 high-sample reference 的误差 | 判断 RF 点云继承是否真的改善非线性统计积分 |
| 性能 | 全时段 RMSE、stress-window RMSE、位置/速度分块 RMSE | 判断机制变化是否转化为估计收益 |
| 一致性 | NIS、NEES、95% coverage、active/Pkk 对比 | 判断 OC 是否改善后验协方差覆盖，而不是只把协方差放大 |
| 可观性/几何 | 单帧 Fisher rank、trace info、pseudo-CRLB、多帧可观性代理 | 判断量测是否直接或间接约束相关状态子空间 |

筛选阶段默认使用 10 次 MC；正式阶段默认使用 50 次 MC。只有筛选阶段同时出现机制证据和性能/一致性证据，才进入正式阶段。

筛选通过建议标准：

- RF 机制：`K_better_fraction >= 0.60` 且 `K_gain >= 0.02`，或 `Pzz/Pxz/K` 三者中至少两个对 reference 明显改善。
- 性能：stress-window 位置或速度 RMSE 至少优于 CKF `3%`，且全时段 RMSE 不明显恶化。
- 一致性：NEES 更接近自由度 3，coverage 更接近 0.95；若 RMSE 不改善，则必须有清楚的一致性收益和理论解释。

正式通过建议标准：

- RF 机制：`K_better_fraction >= 0.65` 且 `K_gain >= 0.05`。
- 性能：stress-window 位置或速度 RMSE 至少优于 CKF `5%`；全时段 RMSE 恶化不超过 `2%`。
- 一致性：目标子空间 NEES 明显接近 3，coverage 明显接近 0.95。
- 归因：必须能区分 RF-SUF 贡献、OC 贡献、RF+OC 共同贡献；必要时加入 `CKF+OC-like` 控制。

## 3. 实验记录规则

后续每轮实验都按 Monte Carlo lab-notes 的思路记录，但记录位置使用本论文 worktree 的实验目录：

1. 实验前写清楚：要验证的假设、改动的因素、对照组、通过标准。
2. 实验后归档：图、表、`.mat` 结果、summary markdown 和中文结论。
3. 每轮都要写入推理链：这个实验排除了什么、保留了什么、下一步为什么这样设计。
4. 负结果也必须记录，不能只保留成功结果。

建议记录位置：

- tracking 场景：`thesis_workflow/experiments/ch03_rfoc_tracking/results/<scenario>/<phase>/`
- SAR 量测消融场景：`thesis_workflow/experiments/ch03_rfoc_measurement_ablation/.../experiment_history/artifacts/EXP-XXX/`
- 总结文档：`thesis_workflow/chapters/ch03/rf_activation_findings.md`

## 4. 任务安排

### T00：整理正负锚点和变量差异

研究方面：先把“北京正例”和“第三章负例”拆成变量表，明确到底差在哪些维度。

要整理的维度：

- 量测：`range + Doppler`、`rho/theta/phi`、`rho/theta/phi/rhodot`。
- 几何：匹配区切换、固定单雷达、多视线变化、角度分支变化。
- 动力学：CV、S-turn、低更新率、INS drift、outage。
- 噪声：过程噪声 Q、range/angle/Doppler 噪声 R、匹配区/landmark 不确定性。
- 算法：RF 预测方式、后验重构分母、OC 子空间、reference 诊断定义。

完成判定：

- 输出一张“正例 vs 负例变量矩阵”。
- 每个变量标注为：已验证有效、已验证无效、待验证、混合证据。
- 明确下一步最优先探索的 3 个变量。

迭代机制：

- 最多 1 轮补充整理。
- 如果证据冲突，先回到原始实验报告核对数字，不进入新实验。

回撤/缩圆：

- 如果变量太多，优先保留三个主轴：量测速度通道、几何切换/视线多样性、Q/R 噪声尺度。

### T01：量测通道能力边界

研究方面：判断 RFOC 是否依赖直接速度量测通道，尤其是 Doppler / range-rate。

核心问题：

- `rho/theta/phi` 只有位置直接信息时，RF 是否天然难以激活？
- 单站 `rhodot` 是否足够，还是需要多方向速度投影？
- 旧 `range + Doppler` 的收益到底来自 Doppler 速度通道，还是来自 SAR 几何和匹配区共同作用？

建议实验层级：

1. 固定其他因素，只比较 `rho/theta/phi`、`rho/theta/phi/rhodot`、`range + Doppler`。
2. 对 `rhodot` / Doppler 噪声做 2-3 档尺度扫描，判断速度通道强弱是否影响 RF 激活。
3. 如单站 `rhodot` 仍不够，再考虑多站/多视线速度投影作为边界放宽实验。

完成判定：

- 能说明直接速度量测是否是 RFOC 激活的必要条件之一。
- 至少给出一个表：不同量测模型下的 Fisher rank、`K_gain`、stress RMSE 和 NEES/coverage。
- 如果 `range + Doppler` 有效而 `rho/theta/phi`、单站 `rhodot` 均无效，结论应写成“速度通道需要更强几何或多方向约束”，不能只说“有 Doppler 就够”。

迭代机制：

- 最多 3 轮。
- 第 1 轮：量测模型对照。
- 第 2 轮：Doppler / range-rate 噪声强度扫描。
- 第 3 轮：多视线速度投影或更接近 GNSS 位置速度辅助的诊断场景。

回撤/缩圆：

- 若 3 轮后没有机制指标通过，则固定结论为：在当前单雷达位置型量测边界下，RFOC 不应主打速度子空间性能优势；后续只保留一致性修正或切换算法。

### T02：几何变化与匹配区切换边界

研究方面：判断 RF 点云继承是否需要强几何变化、匹配区切换或视线方向突变。

核心问题：

- 北京正例中匹配区切换比例高，是否是 RF-SUF reference 优势的来源？
- 当前 tracking smoke 没有匹配区，是否过于平滑？
- 仅有匹配区切换但去掉 Doppler 时仍无效，说明匹配区切换是否只是辅助条件？

建议实验层级：

1. 固定 `range + Doppler`，比较固定匹配区、低频切换、高频切换。
2. 固定 `rho/theta/phi`，比较固定雷达、快速角度变化、角度分支边界、多视线/多站。
3. 分析切换帧和非切换帧的 `K_gain`、`Pzz/Pxz/K` 差异，而不是只看全局 RMSE。

完成判定：

- 能说明几何变化是否会放大 RF 点云与 CKF 重采样点云的差异。
- 必须单独报告切换帧 / stress window 指标。
- 如果几何变化只改变 RMSE 但不改变 reference 机制指标，不能写成 RF 激活。

迭代机制：

- 最多 3 轮。
- 第 1 轮：匹配区切换频率或视线变化强度。
- 第 2 轮：切换时刻局部窗口诊断。
- 第 3 轮：组合几何变化与速度量测通道。

回撤/缩圆：

- 若单独几何变化无效，则不继续堆更多几何压力，只把几何作为 T07 综合候选中的辅助条件。

### T03：动力学耦合与多帧可观性边界

研究方面：判断 RF-SUF 是否需要更强的状态传播耦合，才能把位置量测间接传到速度、姿态和 IMU 零偏。

核心问题：

- CV truth 是否太平滑，导致 RF 点云继承和 CKF 重采样几乎等价？
- S-turn、outage、低雷达频率、INS drift 是否能放大后验点云传播差异？
- 多帧可观性是否真的进入速度/姿态/零偏，而不只是图上 rank 变化？

建议实验层级：

1. CV、S-turn、强机动三档动力学对照。
2. 雷达更新率和 outage 对照，观察恢复段而不是只看全程。
3. 对多帧 Fisher / pseudo-CRLB 代理与实际 `K_gain`、NEES、RMSE 做对应检查。

完成判定：

- 能说明“多帧动态传播”是否能把 `rho/theta/phi` 的位置信息转化为 RFOC 可利用的状态耦合。
- 至少有一张恢复段或 stress-window 对照表。
- 若只提高多帧 rank，但 RF reference 不改善，不能写成 RFOC 已激活。

迭代机制：

- 最多 3 轮。
- 第 1 轮：机动强度。
- 第 2 轮：更新率 / outage。
- 第 3 轮：机动 + 速度量测通道组合。

回撤/缩圆：

- 若动力学压力只能导致误差变大而不能改善 RF 机制指标，则停止继续加压，转向 T05 检查 RF 诊断和实现口径。

### T04：Q/R 噪声尺度与一致性边界

研究方面：判断当前失败是否来自过程噪声或量测噪声设置不合适。

核心问题：

- Q 太小会不会让预测点云过紧，导致 RF 没有可继承的形状差异？
- R 太小或太大会不会分别导致过度相信量测或量测信息太弱？
- 角度噪声、距离噪声和匹配区不确定性哪个更敏感？

建议实验层级：

1. 粗粒度 Q scale：`0.5 / 1 / 2 / 4`。
2. 粗粒度 R scale：range、angle、Doppler/rhodot 分通道扫描，不做全组合爆炸。
3. 对有苗头的组合做局部细扫。

完成判定：

- 输出一张敏感性地图：哪些噪声尺度会改变 RF 机制指标，哪些只改变 RMSE 或一致性。
- 如果调参只能让 OC 或 CKF+OC-like 变好，而 RF reference 不变，应判为“参数影响一致性，不证明 RF 激活”。

迭代机制：

- 最多 2 轮。
- 第 1 轮：粗扫。
- 第 2 轮：只围绕有机制苗头的区域细扫。

回撤/缩圆：

- 若没有机制苗头，不继续调参；结论写成“当前失败不是简单 Q/R 标量问题”。

### T05：RF 实现与 reference 诊断口径

研究方面：判断当前 negative result 是否来自 RF 实现、后验重构方式或 reference 定义不合适。

核心问题：

- 当前 Gaussian `P_pred` high-sample reference 是否天然偏向 CKF 重采样？
- 是否应增加“上一拍后验点云传播 reference”作为 RF 自身机制的诊断？
- 线性 `Phi` 传播是否压制了 RF 点云形状，是否需要非线性误差 sigma propagation？
- `P_pred - Qd` 分母、样本协方差分母、fallback 机制是否影响结论？

建议实验层级：

1. 复核 RF 预测后点云是否与 `P_pred` 匹配，记录 covariance relative error 和 fallback。
2. 对比 Gaussian reference 与后验传播 reference。
3. 对比线性 RF propagation 与 nonlinear error sigma propagation。
4. 必要时对后验重构分母做最小消融。

完成判定：

- 能说明当前 `K_gain≈0` 或负值是算法真实现象，还是 reference 诊断口径造成的假阴性。
- 若改 reference 后 RF 通过，但 RMSE 不通过，应写成“机制有苗头，性能仍待场景匹配”。

迭代机制：

- 最多 2 轮。
- 第 1 轮：reference 口径复核。
- 第 2 轮：传播/分母消融。

回撤/缩圆：

- 若两轮后诊断仍稳定为负，则承认当前 RF 点云继承在该量测边界下没有被激活，停止继续怀疑实现细节。

### T06：OC 子空间与权重设计边界

研究方面：判断 OC 应该补偿哪个状态子空间，以及它是否能和 RF-SUF 形成共同作用。

核心问题：

- `rho/theta/phi` 下位置近全可观，继续补位置是否会过保守？
- 没有直接速度量测时，VelOC 是否只是协方差一致性修正？
- 多帧可观性权重、位置-速度联合权重、IndirectOC 是否比单帧几何权重更合理？

建议实验层级：

1. 固定位置 OC、VelOC、WeakVelOC、IndirectOC、PaperPVOC、NonPVOC 对照。
2. 每个 OC 都加 `CKF+OC-like` 控制，用来隔离 OC-alone 与 RF+OC。
3. 若前两步无效，再设计多帧可观性权重或位置-速度联合 OC。

完成判定：

- 能清楚区分：RF-SUF 贡献、OC-alone 贡献、RF+OC 共同贡献。
- 如果 `CKF+OC-like` 复现主要收益，则不能把结果写成 RFOC 的 RF 机制优势。
- 如果 OC 改善 NEES/coverage 但不改善 RMSE，可以写成一致性修正，但不能写成性能优势。

迭代机制：

- 最多 3 轮。
- 第 1 轮：已有 OC 子空间复核。
- 第 2 轮：加入 CKF+OC-like 隔离对照。
- 第 3 轮：多帧可观性权重或联合位置-速度 OC。

回撤/缩圆：

- 若 3 轮后只有 OC-alone 有效，则第三章不再写“RF 点云继承优势”，只保留“OC 一致性修正边界”；若连 OC 一致性也不稳定，则切换算法路线。

### T07：候选有效场景组合与正式验证

研究方面：把 T01-T06 中真正通过筛选的因素组合起来，形成最终候选场景。

组合原则：

- 只组合已经有机制苗头的因素。
- 不做无依据参数堆叠。
- 每个候选必须有明确机制假设，例如“多视线速度投影 + 匹配区切换 + 合理 Q/R 能恢复 RF reference 优势”。

完成判定：

- 至少形成 1 个候选有效场景，或明确说明所有候选都不满足机制通过标准。
- 候选场景必须先 10 次 MC screen，通过后再 50 次 MC formal。
- 正式结果必须能写出“为什么这个场景适合 RFOC”的机制链。

迭代机制：

- 最多 2 个候选场景。
- 每个候选最多 screen 一轮、formal 一轮。
- formal 失败后不继续调小参数补救，回到对应任务层面判断是哪一条机制断裂。

回撤/缩圆：

- 若两个候选均失败，停止正向性能优势路线；进入 T08 的边界结论或算法切换。

### T08：最终算法逻辑与论文表述收口

研究方面：把所有任务结果收敛成论文中可以诚实表述的算法逻辑。

当前执行状态：EXP-010 后已进入结果 B 的收口路线。初版边界表述已写入 `rfoc_capability_boundary_statement.md`，正文草稿已写入 `rfoc_boundary_writing_draft.md`，任务完成状态审计已写入 `rfoc_task_completion_audit.md`，公式/图表/证据路径索引已写入 `rfoc_writing_evidence_index.md`，公式落版草稿已写入 `rfoc_formula_landing_draft.md`，正式落版版正文节已写入 `rfoc_boundary_manuscript_section_v1.md`，关键引用核验和 BibTeX/citation 映射已写入 `literature_matrix.md`、`rfoc_reference_verification_notes.md`、`references.bib` 和 `rfoc_citation_landing_map.md`。RF13-A 最小 matching-area schedule proxy 已归档为 EXP-008，RF13-B full SAR statistics 必要性复核已归档为 EXP-009，RF14-A sliding multi-frame information OC 已归档为 EXP-010，三者均未通过 screen。后续若不新增实验，可基于这些材料转入第 3/正式第 4 章论文模板整合与最终参考文献编号替换；若还要补一轮验证，应先说明缺哪条证据，并转向更高保真北京链条复核，而不是继续裁剪 RF10 局部窗口、补 RF13 小变体或调 RF14-A 权重。

可能输出 A：找到 RFOC 适用场景。

可表述逻辑必须包括：

1. 场景条件：量测通道、几何变化、动力学、Q/R 条件。
2. RF 机制：RF 点云比标准 CKF 点云更接近 reference。
3. OC 机制：OC 改善目标子空间一致性。
4. 性能证据：stress-window 或正式 MC 中 RMSE 有收益。
5. 边界说明：哪些条件下失效，不能外推到纯 `rho/theta/phi`。

可能输出 B：未找到 RFOC 性能优势，但得到能力边界。

可表述逻辑必须包括：

1. 在纯单雷达 `rho/theta/phi` 下，单帧量测只直接约束位置，RF-SUF 难以激活。
2. 保留匹配区切换但去掉 Doppler 后，RF-SUF-only 仍不通过，说明匹配区切换不是充分条件。
3. 若 OC 有一致性收益，需要明确这是 OC 或 CKF+OC-like 的收益，不归因于 RF 点云继承。
4. 在该边界下，第 3 章应切换为可观性边界 / 一致性修正路线，或换用更适合当前量测的算法。

完成判定：

- 输出一份可直接进入 `writing_brief` 或论文草稿的结论框架。
- 每条结论都有对应实验编号、图表或 summary 支撑。
- 没有过度表述：不把 smoke 写成 formal，不把 OC-alone 写成 RF，不把局部 Fisher 写成严格全局可观性证明。

迭代机制：

- 最多 1 轮表述修订。
- 如果证据不足，不继续补写结论；回到缺证据的具体任务。

回撤/缩圆：

- 若正向证据不足，采用边界结论，不硬凑 RFOC 优势。

## 5. 总推进顺序

推荐顺序如下：

```text
T00 正负锚点整理
  -> T01 量测通道边界
  -> T02 几何/匹配区边界
  -> T03 动力学/多帧可观性边界
  -> T04 Q/R 噪声尺度边界
  -> T05 RF 实现与 reference 诊断
  -> T06 OC 子空间与权重设计
  -> T07 候选场景正式验证
  -> T08 论文逻辑收口
```

允许在 T01-T06 之间按证据回跳，但每次回跳必须说明原因，并且不能超过对应任务的迭代上限。

## 6. 最终验收标准

所有任务完成后，必须得到下面两类结果之一。

### 结果 A：RFOC 适用场景成立

最低验收：

- 至少一个 50 次 MC formal 场景通过机制和性能标准。
- RF-SUF-only 或 RF+OC 相对 CKF 有可解释收益。
- `CKF+OC-like` 不能完全复现 RF+OC 的主要收益；否则不能归因于 RFOC。
- 能写出“为什么这个场景适合 RFOC”的机制链。

### 结果 B：RFOC 当前量测边界下不成立

最低验收：

- 已排查量测通道、几何变化、动力学耦合、Q/R、reference 诊断和 OC 子空间。
- 每个失败方向都有实验或明确诊断支撑。
- 能写出“为什么纯 `rho/theta/phi` 下不适合作为 RFOC 性能优势场景”的边界逻辑。
- 能给出下一步算法切换或章节表述调整建议。

无论得到 A 还是 B，最终目标都是形成一个可以被论文使用的算法逻辑，而不是只得到一组零散实验图。
