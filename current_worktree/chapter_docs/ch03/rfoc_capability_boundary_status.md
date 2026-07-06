# 第 3 章 RFOC 能力边界探索状态文档

更新时间：2026-07-06

本文档是当前长程探索的恢复入口。恢复时先读本文档，再读同目录下的 `rfoc_capability_boundary_tasks.md`，然后按需回看历史实验计划和结果文档。

## 1. 工作目录与分支

- 当前工作目录：`/Users/haolin6/Documents/paper-rfoc-explore`
- 当前分支：`explore/ch03-rfoc-new-mechanism`
- 禁止修改：`/Users/haolin6/Documents/paper`
- 注意：部分旧文档里可能仍保留 `/Users/haolin6/Documents/paper/...` 的绝对路径。后续运行实验或写新文档时，应以当前 worktree 路径为准。

## 2. 当前阶段

当前处在第 3 章 RFOC 能力边界探索的 EXP-010 后回撤/缩圆阶段。T01/T02/T04/T05/T07 的关键实验均已给出负结果或机制苗头，RF13-A 最小 SAR matching-area landmark schedule proxy、RF13-B full SAR statistics 必要性复核与 RF14-A sliding multi-frame information OC 也已完成 debug/screen 并未通过。T08-C 正式模板前静态核验已完成：正式第 4 章 Markdown/LaTeX 正文源已清理可见工作流说明，核心图路径和 citation key 已通过静态检查。T08-F 最终质量门已补充：恢复时不应把入口停在“扩展 RF09 runner”“实现 RF13-A”“补 RF13-B”“调 RF14-A 权重”或“清理正文源过程说明”，也不应继续裁剪 RF10/RF12 局部窗口；若继续实验，只能重新立题做更高保真北京 INS/SAR 链条复核。

已完成：

- 任务拆解文档 `rfoc_capability_boundary_tasks.md`。
- T00 正负锚点变量矩阵 `rfoc_t00_anchor_variable_matrix.md`。
- T01 首轮关键放宽实验 RF09：多视线 `rho/theta/phi+3rhodot` 投影 screen。
- T05 第一轮 reference 复核：tracking runner 的 high-sample Gaussian reference 已改为和 SAR 正例一致的“反对称样本 + 样本协方差白化”口径，并完成 RF09 `t05_ref_whitened_screen`。
- T05 第二轮 shape 诊断已完成：runner 已补充 `SigmaUsed` 与 `SigmaStd` 的白化点云 Gram 差异、pair symmetry error，以及 `Pzz/Pxz/K` used-vs-std 差异字段，并完成 RF09 `t05_shape_debug` 和 `t05_shape_screen`。
- T05 第三轮正负对照已完成：用当前 worktree 的 shadow runner 读取北京 SAR 正例 `SigmaPred`，完成 SAR `range+Doppler` 正例 vs RF09 tracking 负例的 `Pzz/Pxz/K` shape 链条对照。
- T05 第四轮 reference 口径复核已完成：RF09 新增上一拍后验传播 reference 诊断，并完成 `t05_postprop_ref_debug` 与 `t05_postprop_ref_screen`。postprop reference 让 RF-SUF-only 负结果变缓，但仍未通过机制筛选。
- T01/T05 联动的 SAR-like 量测 screen 已完成 RF10：将 RF08/RF09 的角距量测改为单站 `range+Doppler`。RF10 未通过筛选线，但形成目前最强的第 3 章机制苗头。
- T02/T04 快速迭代已完成 EXP-005：RF11 任意 switching reference centers 未通过且削弱 RF10 的统计响应；RF10 `R x0.5` screen 未能稳定把机制指标推过筛选线。
- T07 局部贡献分析已完成 EXP-006：RF10 update-level profile 显示正响应主要来自 `9.6-14.4 s` 接近段和 `46.4 s` 第二次 outage 恢复点，负响应集中在 `20.8-30.4 s`。
- T07 后续 RF12 局部窗口复核已完成 EXP-007：RF12-b debug 一度过线，但 10 次 screen 未通过，说明局部正响应不能稳定复现为第 3 章正例。
- T08-B 边界结论草案已开始整理：`rfoc_capability_boundary_statement.md` 记录当前可写成论文口径的能力边界、证据索引和不能过度表述的结论。
- T08-B 正文草稿已开始整理：`rfoc_boundary_writing_draft.md` 将能力边界结论改写为可放入第 3 章实验结果与分析部分的段落形式。
- 任务完成审计已补充：`rfoc_task_completion_audit.md` 明确 T00-T08 的完成、边界关闭和部分完成状态，避免把 T03/T04/T08 误判为全部完成。
- T03 低成本证据补强已补充：`rfoc_t03_multiframe_proxy_vs_rf_metrics.md` 将多帧 Fisher / pseudo-CRLB proxy 与 RF03、RF04、RF08、RF09、RF10、RF12-b 的 RF 机制指标放入同一张对照表，明确可观性增强不等于 RF-SUF 机制激活。
- T04 低成本证据补强已补充：`rfoc_t04_noise_scale_boundary.md` 将 RF10 baseline、`R x0.5` 10MC screen 与 `R x2` debug 放入同一张对照表，明确 RF10 卡线不是简单 R 标量过大或过小造成。
- T06 低成本证据补强已补充：`rfoc_t06_oc_isolation_boundary.md` 将 VelOC-like、WeakVelOC、IndirectOC、PaperPVOC、NonPVOC 与 CKF+OC-like 控制放入同一张归因隔离表，明确 OC 一致性收益不能写成 RF-SUF 精度优势。
- 写作证据索引已补充：`rfoc_writing_evidence_index.md` 给出正文草稿所需的公式、表格、图件路径和段落证据映射。
- 公式落版草稿已补充：`rfoc_formula_landing_draft.md` 将状态量、量测模型、RF-SUF/CKF 点云统计、reference 指标、OC 补偿和 Fisher/pseudo-CRLB 代理整理为可进入正文的公式组。
- 最小正文文献矩阵已补充并完成一轮关键引用核验：`literature_matrix.md` 已覆盖 RFOC/RF-SUF、CKF、OC/FEJ、Fisher/CRLB 和雷达跟踪量测五类候选文献；`rfoc_reference_verification_notes.md` 已记录 OC/FEJ、tracking 教材、range-azimuth-elevation 和 range-rate 场景文献的 DOI 元数据。
- 整合版正文节草稿已补充：`rfoc_boundary_integrated_section_v1.md` 将正文段落、公式引用、图表建议和文献占位合并到一份可继续搬入论文模板的草稿中。
- 正式落版版正文节草稿已补充：`rfoc_boundary_manuscript_section_v1.md` 已固定式 (3-1) 到式 (3-15)、图 3-1 到图 3-8，并形成可搬入第 3 章模板的正文版本。
- 最终落版核验清单已补充：`rfoc_finalization_checklist.md` 记录图件存在性、文献核验缺口和不能过度表述的边界。
- 图表落版清单已补充：`rfoc_figure_table_manifest.md` 登记图 3-1 到图 3-8、表 3-1 到表 3-4 的图注草案、源路径、论证用途和篇幅压缩建议；图件也已写入 `thesis_workflow/experiments/figures_index.md`。
- 核心 BibTeX 条目已补入 `thesis_workflow/assets/bib/references.bib`，覆盖 CH03-L001/L002/L003/L005/L006/L007/L008/L009/L010/L011/L012；Cui 2019 卷期页与 Kay 1993 ISBN/出版地已核，后续主要是按学校格式统一参考文献编号和大小写。
- 引用落版映射已补充：`rfoc_citation_landing_map.md` 将正文中的 `CH03-Lxxx` 证据占位映射到 BibTeX key，并说明每类引用的落版口径。
- 正式章节整合包已补充：`rfoc_formal_chapter_integration_pack.md` 说明当前工作流 ch03 与正式论文第 4 章编号之间的关系，并给出正文搬运、引用替换、图件命名和本章小结。
- 正式第 4 章正文节已补充：`rfoc_formal_ch04_section_v1.md` 已将工作流正文改为式 (4-1) 到式 (4-15)、图 4-1 到图 4-8，并把 `CH03-Lxxx` 占位替换为 BibTeX citation key。
- 正式第 4 章图表落版包已补充：`rfoc_formal_ch04_figure_table_pack.md` 已将图 4-1 到图 4-8、表 4-1 到表 4-4 的源路径、推荐文件名、图注、正文/附录取舍和过度表述边界整理完成。
- 正式第 4 章 Markdown 正文载体已补充并同步 EXP-010：`chapter04_rfoc_formal_manuscript_v1.md` 已采用 4.1 到 4.7 小节、式 (4-1) 到式 (4-15)、正文核心图表和 BibTeX citation key，并已纳入 RF13-A/RF13-B/RF14-A 的负边界结论，可作为进入最终 Word/LaTeX 模板前的主稿。
- 正式第 4 章 LaTeX 正文片段已补充并同步 EXP-010：`chapter04_rfoc_formal_manuscript_v1.tex` 已采用 `\chapter`、`\section`、`\label`、`\includegraphics`、`longtable` 和 BibTeX citation key，并已纳入 RF13-A/RF13-B/RF14-A 的负边界结论，可作为最终 LaTeX 模板的章节片段。
- 正式第 4 章图件交付包已补充：图 4-1 到图 4-8 已复制到 `thesis_workflow/assets/figures/ch04_rfoc/`，`chapter04_rfoc_formal_manuscript_v1.md` / `.tex` 的核心图路径已切换到该稳定资产目录，并已在 `asset_register.md` 登记。
- LaTeX standalone 检查入口已补充：`chapter04_rfoc_standalone_check.tex` 可在有 XeLaTeX 环境时用于章节级编译检查；当前本机未发现 `xelatex` / `latexmk` / `tectonic`。
- 最终模板迁移包已补充：`rfoc_final_template_migration_packet.md` 将 T08-B 剩余的“最终 Word/LaTeX 模板整合”拆成 LaTeX/Word 两条可执行路径，并明确当前 worktree 内未发现最终学校模板，因此不能标记最终交付完成。
- 后续实验决策矩阵已补充并同步 EXP-010：`rfoc_next_experiment_decision_matrix.md` 明确 RF13-A/RF13-B/RF14-A 均已关闭为负边界；不再启动 RF10/RF12 局部裁剪、RF11 任意 switching、RF13 小变体、RF14-A 权重扫参或简单 R 标量扫描。
- RF13 真实 SAR 匹配区 proxy 设计已补充：`rf13_sar_matching_proxy_design.md` 已读取北京项目 `RF-OC机制补充与实验验证.md`、`src/main.m`、`first_select.m`、`greedy_rec.m`、`select_optimal_landmark_sar.m`、`simulate_sar_measurement.m` 和 `compute_sar_measurement_model.m`，明确 RF13 要迁移的是“地面匹配区 schedule”，不是 RF11 的任意站位切换。
- RF13-A 最小 landmark schedule proxy 已完成 EXP-008：runner 已新增 `rf13_sar_matching_proxy` 和 `measurement_station_mode='landmark_schedule'`，完成 1MC debug 与 10MC screen。schedule 连通性成立，但 RF-SUF-only 机制指标为负，不能进入 formal。
- RF13-B full SAR statistics 必要性复核已完成 EXP-009：runner 已新增 `sar_rd`、动态 `R_eq` 和 `rf13b_sar_matching_stats`。full SAR statistics 让 `Pzz/Pxz/K` 响应恢复到 `1e-1` 量级，但 RF-SUF-only `K_better_fraction=0.167`、`K_gain=-0.136`，方向稳定为负，不能进入 formal。
- RF14-A sliding multi-frame information OC 已完成 EXP-010：runner 已新增 `rf14_multiframe_oc_info`、`RF-SUF+MultiFrameOC-15D` 和 `CKF+MultiFrameOC-like-15D`。debug 有单次苗头，但 screen 中 `RF-SUF+MultiFrameOC` 为 `K_better_fraction=0.487`、`K_gain=0.020`，且相对 CKF+control 无 RMSE/一致性优势，不能进入 formal。
- T08-B 正式交付审计已补充：`rfoc_t08_formal_delivery_audit.md` 逐项说明当前已满足、未满足和不应继续补做的内容，明确当前仍未完成最终 Word/LaTeX 模板整合。
- T08-C 正式模板前静态核验已补充并同步正文状态：`rfoc_t08_static_landing_check.md` 记录当前 worktree 未发现最终学校模板，`论文解析填写模板.md` 只是阅读解析模板；`chapter04_rfoc_formal_manuscript_v1.md` 和 `.tex` 已清理可见工作流说明，并已吸收 RF13-A/RF13-B/RF14-A 的 EXP-010 后负边界口径；LaTeX 片段的核心图路径、citation key 与旧占位均通过静态检查。
- 导师沟通备忘录已补充：`rfoc_advisor_briefing_memo.md` 将 EXP-010 后的最终主张、证据链、不能写的表述、导师可能追问和后续分叉压缩成一页式口径，方便后续讨论和快速恢复。
- T08-F 最终质量门已补充：`rfoc_t08_final_quality_gate.md` 将 RF10/RF12、RF11、RF13-A/B、RF14-A 和单独 R 标量扫描全部标记为已关闭入口，明确默认下一步是最终模板整合，若继续实验则只能高保真复核北京 INS/SAR 链条。

当前只关注 RF-SUF / OC / RFOC 本身。VB、credGate、Student-t、Huber 等鲁棒门控或厚尾模块暂时不纳入解释和实验设计，避免把“鲁棒门控收益”和“RFOC 自身收益”混在一起。

## 3. 核心问题

当前困难是：在第 3 章现有的三维位置类量测条件下，暂时无法稳定复现 RFOC 的优势。

需要判断失败原因主要来自哪里：

- 几何变化或匹配区切换不够强；
- 量测通道只有距离 / 方位 / 俯仰，缺少 Doppler 或速度相关信息；
- 过程噪声、量测噪声、初始协方差或滤波器参数不合适；
- RF 参考点、统计量或实现细节没有真正被激活；
- OC 约束子空间、权重或触发方式不适合当前场景；
- 算法本身只在原北京场景中偶然有效。

这些只是当前候选原因，后续任务不能被这个列表限制。

## 4. 已知正负锚点

### 正锚点：北京项目 SAR/INS 场景

北京项目 `zhu_INS_15d_filter_package` 中，干净 SAR/INS 的 `range + Doppler` 场景里 RFOC/RF-SUF 曾表现出作用。

当前记住的现象包括：

- SAR/INS 场景中存在频繁匹配区切换；
- RF-SUF 的参考点质量明显更好；
- 先前记录中 RF-SUF 的 `K better` 约为 0.980，`K gain` 约为 0.854；
- RF-only 位置收益约 4.186%；
- VelOC 速度改善约 17.452%。

这个场景是后续寻找能力边界的正样本，不能直接把它的机制移植成结论，但要用它和第 3 章失败场景做变量对照。

### 负锚点 A：当前第 3 章单雷达 rho/theta/phi 跟踪 smoke

当前第 3 章跟踪 smoke 场景中，量测为单雷达 `rho/theta/phi`，匹配区没有发生实质切换。

当前记住的现象包括：

- RF-SUF-only 与 CKF 几乎相同；
- `K gain` 接近 0；
- 单帧位置可观测秩为 3；
- 速度方向可观测秩为 0。

这个现象说明：纯位置型三维量测在当前设置下没有明显激活 RF-SUF 的优势。

### 负锚点 B：SAR 测量通道替换消融

已有消融保留了原 SAR/INS 的轨迹和匹配区切换，但把原始 `range + Doppler` 量测替换为 `rho/theta/phi`。

当前记住的现象是：RF-SUF-only 仍然没有明显收益。

这说明“匹配区切换”本身可能不是充分条件，量测通道和可观测方向很可能是更关键的边界。

### 边界现象：rho/theta/phi/rhodot

RF08 一类 `rho/theta/phi/rhodot` 尝试给出了速度方向秩 1，但仍没有稳定复现收益。

当前暂定理解是：单一径向速度信息可能仍不足以复制北京 SAR/INS 中 Doppler 与几何变化共同带来的 RF/OC 激活条件。

### 新边界现象：rho/theta/phi+3rhodot

RF09 在 RF08 基础上加入三个分离站位的 `rhodot` 投影，使速度 Fisher rank 从 `1` 提升到 `3`。

10 次 screen 结果：

- `RF-SUF-only`：`K_better_fraction=0.495`，`K_gain≈0`；
- stress-window 位置/速度 RMSE 与 CKF 基本重合；
- 多个 OC 变体没有形成可归因于 RF 的机制收益，CKF+OC-like 控制仍能复现主要变化。

该结果排除了一个重要假设：速度子空间直接满秩可观并不足以自动激活 RF-SUF 点云继承优势。

T05 reference 复核后，结论更强：

- 对齐 SAR 正例 reference 口径后，RF09 `RF-SUF-only` 变为 `K_better_fraction=0.031`，`K_gain=-0.355`；
- 这说明原 RF09 `K_better_fraction≈0.5` 更像未白化 high-sample reference 的采样噪声，而不是 RF 机制苗头；
- 后续 RF09 机制判定应优先引用 `t05_ref_whitened_screen`，不是原 `screen`。

T05 shape 诊断进一步定位失败层面：

- RF09 `RF-SUF-only` 的 `sigma_gram_diff=0.164`、`pair_symmetry_err=0.157`，说明 RF 点云确实形成了不同于 CKF 的传播形状；
- 但 `Pzz/Pxz/K` used-vs-std 差异只有 `1.55e-4 / 1.49e-4 / 1.98e-4`，且 `K_better_fraction=0.031`、`K_gain=-0.355`；
- 因此 RF09 失败不是“RF 点云没动”，而是“当前 RF 点云变形没有被 `rho/theta/phi+3rhodot` 量测统计转化为更好的 Kalman gain”。

SAR 正例对照给出相反现象：

- SAR `range+Doppler` 正例中，`RF-SUF-only` 的 `Pzz/Pxz/K` used-vs-std 差异为 `1.432e-02 / 5.093e-03 / 1.885e-02`；
- SAR `RF-SUF-only` 的 `K_better_fraction=0.983`、`K_gain=0.587`，而 RF09 为 `0.031 / -0.355`；
- 因此当前最强的正负对照结论是：RF 点云形状本身不是充分条件，量测统计结构是否能利用该形状才是关键边界。

Postprop reference 复核进一步排除 reference 口径主因：

- RF09 `RF-SUF-only` 在 Gaussian reference 下为 `K_better_fraction=0.031`、`K_gain=-0.355`；
- 换成上一拍后验传播 reference 后变为 `K_better_fraction=0.318`、`K_gain=-0.030`，`ESS fraction=0.651`；
- 该结果说明 Gaussian reference 确实让 RF09 负结果更尖锐，但不是主要原因，因为 postprop reference 仍未达到筛选线 `0.60 / 0.02`。

RF10 `range+Doppler` screen 给出新的机制苗头：

- RF10 `RF-SUF-only` 的 `K_better_fraction=0.566`、`K_gain=0.116`，接近但未达到 screen 机制线 `0.60 / 0.02`；
- `Pzz/Pxz/K` used-vs-std diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01`，远强于 RF09 的 `1e-4` 量级；
- stress-window 位置/速度 RMSE 相对 CKF 小幅改善约 `0.4% / 2.8%`，一致性也有改善；
- 这说明 `range+Doppler` 量测统计结构确实能放大 RF 点云作用，但单一固定雷达还不足以形成可交付正例。

RF11 与 T04 复核把 RF10 后续方向进一步收窄：

- RF11 switching `range+Doppler` debug 中，RF-SUF-only 只有 `K_better_fraction=0.164`、`K_gain=0.039`，`Pzz/Pxz/K` used-vs-std diff 降到 `5.424e-04 / 4.990e-04 / 3.711e-03`；
- RF10 `R x0.5` 10 次 screen 中，RF-SUF-only 为 `K_better_fraction=0.543`、`K_gain=0.100`，仍未达到机制线；
- RF10 `R x2` debug 的 RMSE 单次改善不伴随 RF 机制，`K_gain=-0.254`。

因此当前不能把“加入任意 switching”或“简单调 R”作为正向路线。该判断随后已由 EXP-006/EXP-007 继续收窄：RF10 的局部正响应已经定位，但局部窗口裁剪不能稳定通过 screen；后续不应再回到 RF10 做同类窗口裁剪。

EXP-006 已完成该局部贡献分析，结果显示：

- RF10 全局 `K_better_fraction=0.566`、`K_gain=0.116` 仍未过线；
- top K-gain updates 主要在 `9.6-14.4 s` 接近段，`range≈1814-2410 m`、`rhodot≈-136 到 -107 m/s`；
- `46.4 s` 的第二次 outage 后恢复点也有强正响应，`K_better_fraction=1.000`、per-update `K_gain=0.599`；
- 负响应集中在 `20.8-30.4 s`，第一次 outage 后恢复段 `29.6-30.4 s` 的 per-update `K_gain≈-0.68 到 -0.70`；
- stress window 和 outage recovery 的整体均值不强，说明不能按大窗口直接归因。

因此此前进入 RF12 local-positive-window：把 RF10 的正响应几何拉长或重复，验证局部窗口能否把全局 `K_better_fraction` 推过 `0.60`，再看 RMSE/一致性是否跟随。该方向已由 EXP-007 复核，未能稳定通过 screen。

EXP-007 已完成 RF12 复核：

- RF12 粗局部窗口 debug：RF-SUF-only `K_better_fraction=0.438`、`K_gain=0.416`；
- RF12-b tight-positive-kernel debug：RF-SUF-only `K_better_fraction=0.714`、`K_gain=0.157`，单次过线；
- RF12-b 10 次 screen：RF-SUF-only 回落到 `K_better_fraction=0.429`、`K_gain=0.099`，stress-window 位置/速度 RMSE 基本不动。

因此，不能继续靠缩短/挑选 RF10 局部窗口来构造正例。当前更合理的状态是回撤/缩圆：把 RF10-RF12 作为能力边界证据，表述为“`range+Doppler` 和局部几何能产生正 `K_gain`，但 `K_better_fraction` 与性能收益不稳定”。

EXP-008 已完成 RF13-A 最小 matching-area landmark schedule proxy：

- RF13-A 迁移的是地面 landmark / matching-area schedule，不是 RF11 任意站位切换；
- schedule 连通性成立：252 个候选、50 个预加载、14 个 active unique landmarks，landmark switch fraction=`0.627`；
- RF13-A 10 次 screen 未通过：RF-SUF-only `K_better_fraction=0.225`、`K_gain=-0.062`；
- `Pzz/Pxz/K` used-vs-std diff 为 `3.098e-03 / 2.434e-03 / 1.173e-02`，高于 RF11 但远低于 RF10；
- stress-window 位置 RMSE 基本不动，速度 RMSE 只有约 `0.6%` 小幅改善。

因此，matching-area schedule 形式和较高切换比例仍不是充分条件。RF13-A 不能作为正例，也不应进入 formal；EXP-009 随后已把 RF13-B 重新定义为“full SAR statistics 是否是必要条件”的复核，而不是 RF13-A 的自然升级。

EXP-009 已完成 RF13-B full SAR statistics 必要性复核：

- RF13-B 补入 `sar_rd`：`rho=||landmark-p||`、`fd=(2/lambda)v^Tu`；
- filter 和仿真均按 update 使用 `R_eq=diag([sigma_R^2,sigma_fd^2])+landmark_std^2 J_lmJ_lm^T`；
- schedule 连通且更激进：8 个 active unique landmarks，switch fraction=`1.000`；
- RF-SUF-only 的 `Pzz/Pxz/K` used-vs-std diff 为 `1.238e-01 / 4.640e-02 / 1.520e-01`，恢复到 RF10 的 `1e-1` 量级；
- 但 RF-SUF-only 10MC screen 仍失败：`K_better_fraction=0.167`、`K_gain=-0.136`；
- stress-window 位置/速度 RMSE 相对 CKF 约为 `-1.5% / -0.6%`，NEES/coverage 也无 RF-SUF-only 优势。

因此，full SAR statistics 能恢复响应幅度，但不能保证响应方向。北京 SAR/INS 正例不能被简化解释为“schedule + Hz Doppler + R_eq”的直接组合；当前 tracking runner 中继续追逐 RF13 变体的边际价值已经很低。

EXP-010 已完成 RF14-A sliding multi-frame information OC 复核：

- RF14-A 在 RF10 `range+Doppler` 基础上新增 `RF-SUF+MultiFrameOC` 和 `CKF+MultiFrameOC-like`；
- OC 权重由滑动多帧 Fisher 信息和 Kalman 更新能量记忆生成，位置块默认不补偿，速度/间接状态低上限补偿；
- debug 1MC 中 `RF-SUF+MultiFrameOC` 曾有苗头：`K_better_fraction=0.590`、`K_gain=0.162`；
- 但 10MC screen 回落为 `K_better_fraction=0.487`、`K_gain=0.020`；
- stress-window 位置/速度 RMSE 相对 CKF 为 `-4.2% / 0.1%`；
- 相对 `CKF+MultiFrameOC-like` 控制也没有收益。

因此，低成本多帧信息 OC 不能把 RF10 的 RF-SUF 统计苗头转化为可归因 RFOC 性能优势。后续不应继续调 RF14-A 的 decay、velocity weight 或 indirect weight。

## 5. 当前主假设

最需要优先验证的假设是：

RFOC 的优势不只是依赖速度子空间是否直接可观。RF09 已经显示，即使通过多视线 `rhodot` 把速度 Fisher rank 提升到 `3`，当前 RF-SUF-only 仍没有比 CKF 更接近 high-sample reference。T05 reference 白化复核进一步说明，对齐 SAR 正例的 Gaussian reference 口径后，这一负结果不是采样噪声造成的假阴性，而是更明确的机制失败。T05 shape 诊断又把失败位置缩窄：RF 点云确实产生形状差异，但这个形状差异没有在当前量测统计中变成更好的 `K`。SAR 正例对照则显示，同样是 RF-SUF-only，`range+Doppler` 可以把 RF 点云转化为明显的 `Pzz/Pxz/K` 统计响应和正 `K_gain`。

因此当前主假设需要收紧为：北京 SAR/INS 正例中的 RF-SUF 优势来自“上一拍后验点云传播形状 + SAR `range + Doppler` 非线性统计结构 + 特定几何/匹配区演化”的组合；其中最直接的新证据是 SAR 量测统计对 RF 点云的响应强度比 RF09 tracking 高约两个数量级，并且方向从负 `K_gain` 变为正 `K_gain`。Postprop reference 复核后，这个判断更偏向“量测统计结构不匹配”，而不是“reference 尺子偏向 CKF”。RF10 进一步说明，第 3 章 tracking runner 只要把量测改成 `range+Doppler`，RF 点云对 `Pzz/Pxz/K` 的响应就能显著增强，但固定单站仍不足以过筛。EXP-005 又说明，这个缺口不能靠任意 switching reference centers 或 R 标量缩放简单补上。EXP-006 进一步说明，RF10 的正响应来自局部几何/时段，而不是整个 stress window 或 outage recovery。EXP-007 则说明，即便裁剪这些局部窗口，正响应也不能稳定变成 screen 正例。EXP-008 进一步说明，即便引入最小地面 matching-area schedule 和 `0.627` 的切换比例，RF-SUF-only 机制仍会失败。EXP-009 则进一步说明，即便补入 full SAR Hz Doppler 和 landmark_std 等效 R，当前 tracking runner 也只能恢复响应幅度，不能恢复正向 `K` reference 优势。EXP-010 进一步说明，即便把 OC 权重改成滑动多帧信息记忆，也不能相对 CKF+OC-like 控制形成 RF 可归因收益。

但是这还不是结论。必须通过任务文档中的 T00-T06 把测量通道、几何切换、动态可观测性、Q/R 参数、RF 实现和 OC 子空间逐项隔离。

## 6. 当前文档索引

恢复顺序建议如下：

1. `rfoc_capability_boundary_status.md`：当前状态和下一步入口。
2. `rfoc_task_completion_audit.md`：T00-T08 完成状态审计，说明哪些任务完成、哪些是边界关闭、哪些仍部分完成。
3. `rfoc_t03_multiframe_proxy_vs_rf_metrics.md`：T03 多帧可观性 proxy 与 RF 机制指标对照，说明 rank/pCRLB 改善不等于 RFOC 性能证明。
4. `rfoc_t04_noise_scale_boundary.md`：T04 RF10 噪声尺度边界对照，说明简单 R 标量缩放不能稳定激活 RF-SUF。
5. `rfoc_t06_oc_isolation_boundary.md`：T06 OC 子空间与 RF 归因隔离证据表，说明 OC 一致性收益不能归因于 RF-SUF。
6. `rfoc_boundary_writing_draft.md`：EXP-007 后的正文草稿入口，可直接进入第 3 章实验结果与分析写作。
7. `rfoc_boundary_manuscript_section_v1.md`：T08-B 正式落版版正文节草稿，已合并连续公式编号、图号、实验链条和结论。
8. `rfoc_finalization_checklist.md`：进入正式论文正文前的图件、文献和表述核验清单。
9. `rfoc_citation_landing_map.md`：`CH03-Lxxx` 证据占位到 BibTeX key 的落版映射。
10. `rfoc_formal_chapter_integration_pack.md`：正式章号、正文搬运顺序、引用替换、图件命名和本章小结。
11. `chapter04_rfoc_formal_manuscript_v1.md`：正式第 4 章 Markdown 正文载体，已合入核心图表和表格。
12. `chapter04_rfoc_formal_manuscript_v1.tex`：正式第 4 章 LaTeX 正文片段，可进入最终 LaTeX 模板。
13. `chapter04_rfoc_standalone_check.tex`：正式第 4 章 standalone 编译检查入口；当前需等待 XeLaTeX 环境。
14. `thesis_workflow/assets/figures/ch04_rfoc/`：正式第 4 章图 4-1 到图 4-8 的稳定图件副本。
15. `rfoc_t08_formal_delivery_audit.md`：T08-B 正式交付审计，说明当前是否可以标记最终完成。
16. `rfoc_t08_static_landing_check.md`：T08-C 正式模板前静态核验记录，说明正文源已清理可见过程说明、核心图路径/citation key 已通过静态检查，但仍缺最终模板整合和编译验证。
17. `rfoc_t08_final_quality_gate.md`：T08-F 最终质量门，关闭 RF10/RF12/RF11/RF13/RF14-A/R 标量旧入口，并说明唯一可继续实验方向是高保真北京 INS/SAR 链条复核。
18. `rfoc_final_template_migration_packet.md`：最终 Word/LaTeX 模板迁移包，说明模板到位后的具体操作和验收标准。
19. `rfoc_advisor_briefing_memo.md`：导师沟通一页式口径，压缩最终结论、证据链、追问回答和后续分叉。
20. `rfoc_next_experiment_decision_matrix.md`：若继续实验时的 RF13/RF14 决策矩阵和禁止路线；已同步 RF13-A EXP-008、RF13-B EXP-009 与 RF14-A EXP-010 负结果。
21. `rf13_sar_matching_proxy_design.md`：RF13 真实 SAR 匹配区 proxy 设计与 RF13-A 执行结果，说明 RF13-A/RF13-B 实现分层、通过标准和回撤口径。
22. `rf13b_full_sar_statistics_design.md`：RF13-B full SAR statistics 必要性复核设计与 EXP-009 执行结果，说明 full SAR statistics 恢复响应幅度但未恢复正向机制。
23. `rf14_multiframe_info_oc_design.md`：RF14-A sliding multi-frame information OC 设计与 EXP-010 执行结果，说明低成本多帧 OC 不能形成 RF 可归因收益。
24. `rfoc_formal_ch04_section_v1.md`：采用正式第 4 章编号和 BibTeX key 的正文节。
25. `rfoc_formal_ch04_figure_table_pack.md`：正式第 4 章图 4-1 到图 4-8、表 4-1 到表 4-4 的落版包。
26. `rfoc_figure_table_manifest.md`：图 3-1 到图 3-8、表 3-1 到表 3-4 的图注、源路径和论证用途清单。
27. `thesis_workflow/experiments/figures_index.md`：全局图件索引，已登记 CH03-RFOC-F01 到 CH03-RFOC-F08。
28. `rfoc_boundary_integrated_section_v1.md`：T08-B 整合版正文节草稿，已合并公式引用、实验链条、图表建议和文献占位。
29. `rfoc_writing_evidence_index.md`：正文草稿的公式、表格、图件和证据路径索引。
30. `rfoc_formula_landing_draft.md`：正文公式落版草稿，覆盖状态、量测、RF-SUF、reference、OC 和 Fisher proxy。
31. `literature_matrix.md`：第 3 章最小正文候选文献矩阵；当前正文必需引用基本已核，CH03-L004 仅作为可选 RF-SUF 谱系背景待核。
32. `rfoc_capability_boundary_statement.md`：EXP-010 后的能力边界表述草案，可作为 T08-B 收口依据。
33. `rfoc_capability_boundary_tasks.md`：后续完整任务拆解、判定标准和迭代机制。
34. `rfoc_t00_anchor_variable_matrix.md`：T00 正负锚点变量矩阵。
35. `rf_activation_findings.md`：RF00-RF14 等已有激活尝试和现象记录。
36. `experiment_plan.md`：此前第 3 章实验计划。
37. `rfoc_experiment_decision_gap.md`：RFOC 实验差距和决策问题。
38. `rfoc_tracking_migration_note.md`：从北京场景迁移到第 3 章跟踪场景时的记录。
39. `position_observable_oc_analysis.md`：位置可观测和 OC 相关分析。
40. `paper_oc_weight_check_and_nonpv_validation.md`：OC 权重与非位置速度验证记录。

北京项目参考资料：

- `/Users/haolin6/Desktop/北京项目/zhu_INS_15d_filter_package/docs/RF-OC机制补充与实验验证.md`
- 北京项目中与 `sar_rf_oc_mechanism_validation.md`、Q 消融、权重消融相关的结果文档。

## 7. 下一步

T00 已完成。T01 已完成 RF09 多视线 `rhodot` screen 和 RF10 SAR-like `range+Doppler` screen。T05 已完成 reference 采样口径复核、RF09 shape 诊断、SAR 正例 vs RF09 负例 shape 链条对照，以及 RF09 postprop reference 复核。T02/T04 已完成 RF11 switching debug 与 RF10 R 尺度复核。T07 已完成 RF10 update-level / geometry-level 贡献分析和 RF12 local-positive-window 复核。RF13-A 最小 matching-area landmark schedule proxy 已完成 EXP-008：schedule 连通但 screen 未通过。RF13-B full SAR statistics 必要性复核已完成 EXP-009：`sar_rd + R_eq` 恢复 `Pzz/K` 响应幅度但 RF-SUF-only 方向为负。RF14-A sliding multi-frame information OC 已完成 EXP-010：debug 有苗头但 screen 未通过，且相对 CKF+MultiFrameOC-like 控制无 RF 可归因收益。最新恢复点是 EXP-010 后的 T08-F 最终质量门：已进入回撤/缩圆，并新增/更新 `rfoc_task_completion_audit.md`、`rfoc_t03_multiframe_proxy_vs_rf_metrics.md`、`rfoc_t04_noise_scale_boundary.md`、`rfoc_t06_oc_isolation_boundary.md`、`rfoc_capability_boundary_statement.md`、`rfoc_boundary_writing_draft.md`、`rfoc_writing_evidence_index.md`、`rfoc_formula_landing_draft.md`、`literature_matrix.md`、`rfoc_boundary_integrated_section_v1.md`、`rfoc_boundary_manuscript_section_v1.md`、`rfoc_finalization_checklist.md`、`rfoc_figure_table_manifest.md`、`chapter04_rfoc_formal_manuscript_v1.md`、`chapter04_rfoc_formal_manuscript_v1.tex`、`chapter04_rfoc_standalone_check.tex`、`rfoc_formal_ch04_section_v1.md`、`rfoc_formal_ch04_figure_table_pack.md`、`rfoc_final_template_migration_packet.md`、`rfoc_t08_static_landing_check.md`、`rfoc_t08_final_quality_gate.md`、`rfoc_advisor_briefing_memo.md`、`rfoc_next_experiment_decision_matrix.md`、`rf13_sar_matching_proxy_design.md`、`rf13b_full_sar_statistics_design.md`、`rf14_multiframe_info_oc_design.md` 与 `thesis_workflow/assets/figures/ch04_rfoc/`，并在 `experiment_log.md`、`scenario_registry.md`、`rf_activation_findings.md` 和 `progress_log.md` 登记 EXP-008/EXP-009/EXP-010。任务审计结论是：实验探索主线足够支撑 T08-B 能力边界结论，T03/T04/T06 的低成本证据表已经补强，workflow 级图件交付包、模板迁移包、模板前静态核验、最终质量门、导师沟通备忘录、正式正文 EXP-010 同步、下一实验决策矩阵、RF13 设计、RF13-A/RF13-B/RF14-A 负结果归档已经完成，但 T03/T04 仍不是完整正向排查完成，T08 还不是最终写作完成。下一步默认等待最终学校 Word/LaTeX 模板进入当前 worktree 后，按 `rfoc_final_template_migration_packet.md` 迁移 `chapter04_rfoc_formal_manuscript_v1.md` 或 `.tex`，并完成最终参考文献编号和正式排版/编译验证；若明确继续实验，应转向更高保真北京链条复核，不继续裁剪 RF10/RF12，不 formal 化 RF13-A/RF13-B/RF14-A，也不再补 RF13 小变体或调 RF14-A 权重。

下一步建议先沿正式落版版正文节进入论文模板，再决定是否需要最后一轮新维度实验：

1. 机制逻辑草案已经写入 `rfoc_mechanism_logic_draft.md`，当前主线是“RF 点云 -> 量测统计响应 -> reference K 改善/恶化”。
2. 任务完成审计已写入 `rfoc_task_completion_audit.md`：不是所有任务都完整完成，但已有证据足够进入 T08-B 能力边界路线。
3. EXP-010 后的能力边界表述已写入 `rfoc_capability_boundary_statement.md` 和本状态文档，当前建议采用 T08 的结果 B：未找到稳定正向性能场景，但可以写出清楚的适用边界。
4. 第 3 章正文草稿已写入 `rfoc_boundary_writing_draft.md`，后续写作优先从该文件继续。
5. 公式、图表和证据路径索引已写入 `rfoc_writing_evidence_index.md`，后续写作不需要再从实验日志临时拼证据。
6. 公式落版草稿已写入 `rfoc_formula_landing_draft.md`，当前可直接作为正文公式初稿；正式论文中仍需统一编号和符号。
7. 最小正文文献矩阵已写入 `literature_matrix.md`，当前可支撑写作框架；Cui 2023/2019/2021 已从本地 PDF 核到 DOI，Huang OC/FEJ、tracking 教材、range-azimuth-elevation 与 range-rate 场景文献已由 Crossref/DOI API 核到，后续主要是把 CH03-Lxxx 替换成正式参考文献编号。
8. 整合版正文节草稿已写入 `rfoc_boundary_integrated_section_v1.md`。
9. 正式落版版正文节草稿已写入 `rfoc_boundary_manuscript_section_v1.md`，当前下一步是搬入正式论文正文载体。
10. 最终落版核验清单已写入 `rfoc_finalization_checklist.md`，图 3-1 到图 3-8 的源文件已确认存在。
11. 图表落版清单已写入 `rfoc_figure_table_manifest.md`，全局图件索引已写入 `thesis_workflow/experiments/figures_index.md`；正式第 4 章图 4-1 到图 4-8 已复制到 `thesis_workflow/assets/figures/ch04_rfoc/`。
12. `T05-postprop-reference` 已完成，结论是 reference 口径会缓和 RF09 负结果，但不能让 RF-SUF-only 过筛。
13. RF10 已证明 `range+Doppler` 比 `rho/theta/phi+3rhodot` 更接近 RF 激活条件，但单一固定雷达仍未通过筛选。
14. RF11 任意 switching 和 RF10 简单 R 缩放均未解决 RF10 卡线问题。
15. RF10 局部贡献分析已完成：正响应集中在 `9.6-14.4 s` 和 `46.4 s`，负响应集中在 `20.8-30.4 s`。
16. RF12 local-positive-window 已完成：局部窗口 debug 可出现过线，但 10 次 screen 不能稳定通过。
17. 正式第 4 章图表落版包已写入 `rfoc_formal_ch04_figure_table_pack.md`，后续搬模板时可直接按图 4-1 到图 4-8、表 4-1 到表 4-4 选择。
18. 正式第 4 章 Markdown 正文载体已写入 `chapter04_rfoc_formal_manuscript_v1.md`，当前可作为进入最终 Word/LaTeX 模板前的主稿。
19. 正式第 4 章 LaTeX 正文片段已写入 `chapter04_rfoc_formal_manuscript_v1.tex`，当前可作为进入最终 LaTeX 模板的章节片段。
20. T08-B 正式交付审计已写入 `rfoc_t08_formal_delivery_audit.md`：当前不能标记最终完成，剩余缺口是最终模板整合、最终参考文献编号和排版/编译验证。
21. T08-C 正式模板前静态核验已写入 `rfoc_t08_static_landing_check.md`：正文源可见过程说明已清理，4 个核心图路径存在，11 个 citation key 均在 `references.bib` 中，旧 `CH03-Lxxx` 占位为 0。
22. 已补 `chapter04_rfoc_standalone_check.tex`，但当前本机无 `xelatex` / `latexmk` / `tectonic`，因此只能完成静态路径检查，不能声称已编译通过。
23. T08-F 最终质量门已写入 `rfoc_t08_final_quality_gate.md`：RF10/RF12、RF11、RF13-A/B、RF14-A 和单独 R 标量扫描均已关闭为旧入口。
24. 下一步应优先等待或定位最终论文模板；模板进入当前 worktree 后，按 `rfoc_final_template_migration_packet.md` 将 `chapter04_rfoc_formal_manuscript_v1.md` 或 `.tex` 搬入模板，并按模板要求微调小节样式、图件路径和参考文献编号；若继续实验，不能从 RF13-A、RF13-B 或 RF14-A 旧入口恢复，应只在更高保真北京链条复核方向重新立题。

## 8. 实验记录规则

后续一旦开始跑实验，每次实验都需要记录：

- 实验前假设；
- 改动变量和固定变量；
- 命令、脚本、随机种子和关键参数；
- 指标表和图像路径；
- 中文结论；
- 该结果对下一次迭代的影响。

实验记录应尽量沿用蒙特卡罗项目的实验文档 skill 风格：编号归档、中文总结、保留推理链，不只保存图和数字。

## 9. 不要忘记的约束

- 当前阶段只解释 RF-SUF / OC / RFOC，不解释 VB/credGate。
- 不要把 smoke 结果写成正式论文结论。
- 不要把 OC-alone 的收益算作 RF-SUF 的贡献。
- 必须设置 CKF+OC 或类似控制组，隔离 OC 与 RF 的贡献。
- 不要把单帧 Fisher 秩直接等价为全局 CRLB 或全局可观测性结论。
- 不要因为 `rho/theta/phi` 场景失败就直接判定算法无效。
- 若任务迭代次数达到上限仍无正结果，应按任务文档执行回撤或缩圆，而不是继续盲目调参。
- 所有新文档和新实验都写入 `/Users/haolin6/Documents/paper-rfoc-explore`。
- 不要修改 `/Users/haolin6/Documents/paper`。
