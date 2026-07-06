# RFOC 能力边界正式第 4 章图表落版包

更新时间：2026-07-05

本文档服务于 `rfoc_formal_ch04_section_v1.md`。它把工作流中的图 3-x 和表 3-x 统一映射到正式论文第 4 章口径，给出推荐文件名、图注、正文/附录取舍和过度表述边界。2026-07-05 已将图 4-1 到图 4-8 复制到 `thesis_workflow/assets/figures/ch04_rfoc/`，并将 `chapter04_rfoc_formal_manuscript_v1.md` / `.tex` 的核心图路径切换到该资产目录；进入最终论文模板时再按学校模板 figures 目录决定是否二次复制。

## 1. 使用口径

- 正式章号：第 4 章。
- 正文入口：`rfoc_formal_ch04_section_v1.md`。
- 图号范围：图 4-1 到图 4-8。
- 表号范围：表 4-1 到表 4-4。
- 证据 ID 仍保留 `CH03-RFOC-Fxx`，因为实验和 artifact 仍属于当前工作流 `chapters/ch03/`。
- 稳定图件副本目录：`thesis_workflow/assets/figures/ch04_rfoc/`。

## 2. 正式图件落版表

| 正式图号 | 推荐最终文件名 | 源文件 | 建议图注 | 放置建议 | 证明作用 | 过度表述边界 |
| --- | --- | --- | --- | --- | --- | --- |
| 图 4-1 | `ch04_rfoc_multiframe_observability_proxy.png` | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/results/observability_proxy/ch03_multiframe_observability_proxy.png` | 雷达 `rho/theta/phi` 量测下的多帧 Fisher/pseudo-CRLB 可观性代理结果 | 正文核心 | 说明单帧位置量测不直接提供速度信息，多帧传播可以累积速度约束 | 只解释信息结构，不证明 RFOC 有性能收益 |
| 图 4-2 | `ch04_rfoc_rf09_shape_diagnostics.png` | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | RF09 多视线 `rhodot` 场景下 RF-SUF 与 CKF 的 reference 机制诊断 | 正文核心 | 说明 RF09 中 RF 点云虽有形状差异，但未转化为更好的 `Pzz/Pxz/K` | 这是负例机制定位，不是正向性能证据 |
| 图 4-3 | `ch04_rfoc_rf09_shape_rmse.png` | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-001/t05_shape_screen/ch03_rfoc_tracking_smoke_rmse.png` | RF09 多视线 `rhodot` 场景下 CKF 与 RF-SUF 的 RMSE 对比 | 附录优先，正文可选 | 说明 RF09 机制负结果没有对应性能收益 | 不把 RMSE 重合写成算法普遍无效 |
| 图 4-4 | `ch04_rfoc_rf10_rd_diagnostics.png` | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_diagnostics.png` | RF10 `range+Doppler` 放宽场景下 RF-SUF 与 CKF 的 reference 机制诊断 | 正文核心 | 说明 `range+Doppler` 能增强 RF 点云的 `Pzz/Pxz/K` 统计响应 | RF10 是机制苗头，不是 formal 正例 |
| 图 4-5 | `ch04_rfoc_rf10_rd_rmse.png` | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-004/screen/ch03_rfoc_tracking_smoke_rmse.png` | RF10 `range+Doppler` 放宽场景下 CKF 与 RF-SUF 的 RMSE 对比 | 正文可选，附录可放 | 说明 RF10 只有小幅 RMSE 改善，尚不足以构成稳定正例 | 不写“RF10 已稳定优于 CKF” |
| 图 4-6 | `ch04_rfoc_rf10_update_profile.png` | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-006/t07_update_profile_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | RF10 update-level profile 对 RF-SUF 正负响应时段的定位 | 正文可选，附录可放 | 说明 RF10 正响应集中在局部几何/时段 | 不把局部时段现象外推成整个 stress window 正例 |
| 图 4-7 | `ch04_rfoc_rf12b_diagnostics.png` | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_diagnostics.png` | RF12-b tight-positive-kernel 复核场景下的机制诊断 | 正文核心 | 说明局部窗口裁剪不能稳定保持 RF10 的机制响应 | 不能引用 RF12-b debug 单次过线作为正式正例 |
| 图 4-8 | `ch04_rfoc_rf12b_rmse.png` | `/Users/haolin6/Documents/paper-rfoc-explore/thesis_workflow/experiments/ch03_rfoc_tracking/experiment_history/artifacts/EXP-007/rf12b_screen/ch03_rfoc_tracking_smoke_rmse.png` | RF12-b tight-positive-kernel 复核场景下的 RMSE 对比 | 附录优先，正文可选 | 说明 RF12-b screen 没有把单次机制苗头转化为性能收益 | 不把局部窗口裁剪写成有效构造方法 |

正文篇幅有限时，优先保留图 4-1、图 4-2、图 4-4、图 4-7。图 4-3、图 4-5、图 4-8 可作为附录或答辩备份图；图 4-6 若正文已经用表格说明 top/bottom update，可转入附录。

## 3. 正式表格落版表

### 表 4-1 RFOC 能力边界任务完成审计压缩表

| 任务 | 当前状态 | 可写入论文的作用 | 不应外推的说法 |
| --- | --- | --- | --- |
| T00 正负锚点和变量差异 | 完成 | 提供 SAR 正例、tracking 负例和量测替换消融的变量对照 | 不把 SAR 正例直接迁移成 tracking 正例 |
| T01 量测通道能力边界 | 完成 | 支撑“速度 rank 满秩不是充分条件，`range+Doppler` 更接近 RF 激活条件” | 不写“有 Doppler 就一定有效” |
| T02 几何变化与匹配区切换边界 | 边界关闭 | 支撑“任意 switching、最小 matching-area schedule 和局部窗口裁剪不足以构造正例” | 不把 RF11 或 RF13-A 视作真实 SAR 正例 |
| T03 动力学耦合与多帧可观性边界 | 部分完成 / 边界关闭 | 支撑 Fisher/pseudo-CRLB 只作信息结构解释 | 不写“多帧 rank 提升证明 RFOC 生效” |
| T04 Q/R 噪声尺度与一致性边界 | 部分完成 / 边界关闭 | 支撑“当前失败不是简单 R 标量缩放可以修复” | 不写“Q/R 全部完整排查完毕” |
| T05 RF 实现与 reference 诊断 | 完成 | 支撑“负结果不是 reference 口径或点云没动造成的简单假阴性” | 不把 Gaussian reference 单一口径当唯一依据 |
| T06 OC 子空间与权重设计边界 | 完成到当前边界 | 支撑“OC 可解释为一致性修正，需隔离 CKF+OC-like；RF14-A 低成本多帧 OC 未通过” | 不把 OC-alone 或 RF14-A debug 苗头归因给 RF-SUF |
| T07 候选有效场景组合与正式验证 | 边界关闭 | 支撑“没有候选进入 50MC formal，不继续同类调参” | 不把 RF12-b debug、RF13-A/B 或 RF14-A 写成正式正例 |
| T08 最终算法逻辑与论文表述收口 | 部分完成 | 已形成能力边界正文、公式、引用和图表落版材料 | 最终模板整合和图件复制仍未完成 |

### 表 4-2 量测通道能力边界对照表

| 场景 | 量测/几何变化 | 关键机制指标 | 性能现象 | 边界判断 |
| --- | --- | --- | --- | --- |
| 基础 `rho/theta/phi` | 单雷达三维位置量测 | RF-SUF-only 约 `Kbetter≈0.49`，`Kgain≈0` | RMSE 与 CKF 基本重合 | 纯位置类量测未激活 RF-SUF |
| RF08 | `rho/theta/phi+rhodot`，单站径向速度 | `Kbetter=0.484`，`Kgain≈0` | 无稳定 RMSE 收益 | 单一速度投影不足 |
| RF09 whitened | `rho/theta/phi+3rhodot`，多视线速度投影 | `Kbetter=0.031`，`Kgain=-0.355` | stress-window RMSE 与 CKF 基本重合 | 速度 Fisher rank 满秩仍不是充分条件 |
| SAR 正例 | clean SAR `range+Doppler` | `Kbetter=0.983`，`Kgain=0.587`，`Pzz/Pxz/K` diff 为 `1.432e-02 / 5.093e-03 / 1.885e-02` | 可观察到 RF-SUF 正响应 | `range+Doppler` 可利用 RF 点云形状 |
| RF10 | tracking runner 单站 `range+Doppler` | `Kbetter=0.566`，`Kgain=0.116`，`Pzz/Pxz/K` diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01` | stress-window 位置/速度 RMSE 小幅改善约 `0.4% / 2.8%` | 最强机制苗头，但仍未过 screen 线 |

### 表 4-3 RF 点云统计响应与归因边界对照表

| 场景 | 点云形状现象 | 量测统计响应 | Reference 机制结果 | 论文解释 |
| --- | --- | --- | --- | --- |
| RF09 tracking 负例 | `sigma_gram_diff=0.164`，`pair_symmetry_err=0.157` | `Pzz/Pxz/K` diff 为 `1.55e-4 / 1.49e-4 / 1.98e-4` | `Kbetter=0.031`，`Kgain=-0.355` | RF 点云确实变化，但 `rho/theta/phi+3rhodot` 没有把形状转成更好 `K` |
| SAR `range+Doppler` 正例 | 后验传播点云与标准 CKF 点云形成可用差异 | `Pzz/Pxz/K` diff 为 `1.432e-02 / 5.093e-03 / 1.885e-02` | `Kbetter=0.983`，`Kgain=0.587` | `range+Doppler` 能把 RF 点云形状转成正机制响应 |
| RF10 tracking proxy | `range+Doppler` 明显放大量测统计差异 | `Pzz/Pxz/K` diff 为 `2.231e-01 / 1.269e-01 / 2.819e-01` | `Kbetter=0.566`，`Kgain=0.116` | 说明机制方向正确，但固定单站和当前几何仍不足以交付正例 |
| RF12-b screen | 局部正响应不可稳定复制 | 10MC 后机制响应回落 | `Kbetter=0.429`，`Kgain=0.099`，RMSE 基本不动 | 裁剪局部窗口不能替代真实适用场景 |
| RF13-B full SAR statistics | `sar_rd + R_eq` 恢复统计响应幅度 | `Pzz/Pxz/K` diff 为 `1.238e-01 / 4.640e-02 / 1.520e-01` | `Kbetter=0.167`，`Kgain=-0.136` | 统计响应幅度不等于正向 reference 改善 |
| RF14-A MultiFrameOC | 多帧信息 OC 可产生协方差补偿 | RF 版本相对 CKF control 无优势 | `Kbetter=0.487`，`Kgain=0.020` | 低成本 OC 权重不能把 RF10 苗头转成 RF 可归因收益 |

### 表 4-4 最终能力边界结论表

| 条件 | 已观察实验现象 | 允许写入论文的结论 | 禁止写法 |
| --- | --- | --- | --- |
| 纯 `rho/theta/phi` 三维位置量测 | RF00-RF07 中 `Kbetter` 约在 0.5 附近，`Kgain` 接近 0 | 当前三维位置类量测下 RF-SUF 没有形成稳定 reference 优势 | RFOC 在所有雷达跟踪中无效 |
| 单站或多视线 `rhodot` | RF08/RF09 提高速度信息，但 RF09 whitened 为明确负结果 | 速度可观性增强不是 RF-SUF 激活充分条件 | 速度 Fisher rank 满秩即可激活 RFOC |
| `range+Doppler` | SAR 正例强正响应，RF10 出现机制苗头 | `range+Doppler` 更接近 RF 激活条件，但还需要合适几何/匹配区演化 | 只要有 `range+Doppler` 就稳定优于 CKF |
| 任意 switching 或局部窗口裁剪 | RF11 变弱，RF12-b 10MC screen 失败 | 简单几何切换或挑选窗口不足以构成适用场景 | RF12-b debug 单次过线可作为正式正例 |
| Matching-area schedule / full SAR statistics | RF13-A schedule 连通但 `Kbetter=0.225`，RF13-B 恢复 `Pzz/Pxz/K` 幅度但 `K_gain` 为负 | 匹配区形式、切换比例和 SAR 统计幅度均不是充分条件 | 把 RF13-A/B 写成北京 SAR 正例 |
| OC-like 一致性补偿 | CKF+OC-like 可复现若干一致性变化 | OC 收益必须和 RF-SUF 收益隔离解释 | 把 OC-alone 收益写成 RF 点云继承收益 |
| Multi-frame information OC | RF14-A debug 有苗头但 10MC screen 未通过，且 RF 版本不优于 CKF+MultiFrameOC-like | 低成本多帧 OC 权重不能形成 RF 可归因收益 | 把 RF14-A debug 单次苗头写成新 OC 正例 |
| 后续正向探索 | 当前证据指向高保真北京 INS/SAR 链条复核 | 若继续实验，应重建 candidate selection、完整误差结构和 reference 诊断 | 继续重复 RF10/RF12 局部裁剪、RF13 小变体或 RF14-A 权重微调 |

## 4. 搬入模板时的操作顺序

1. 先确定最终章号。如果采用正式第 4 章，正文主干使用 `rfoc_formal_ch04_section_v1.md`。
2. 在正文中优先保留图 4-1、图 4-2、图 4-4、图 4-7。
3. 表 4-1 可作为内部任务闭环表，若正式论文篇幅紧张，可以压缩到附录或方法验证说明。
4. 表 4-2 和表 4-3 最适合正文，因为它们直接支撑能力边界逻辑。
5. 表 4-4 可作为本章实验结论收束表，也可转化为本章小结段落。
6. 复制图件时统一使用本文件的 `ch04_*` 文件名，并在 `thesis_workflow/assets/asset_register.md` 登记。
7. 图件已复制到 `assets/figures/ch04_rfoc/` 并在 `asset_register.md` 登记；进入最终模板后，只需按模板约定复制或引用该稳定资产目录。

## 5. 最小正文组合

如果正式论文只允许较少图表，推荐最小组合如下：

| 类型 | 编号 | 理由 |
| --- | --- | --- |
| 图 | 图 4-1 | 交代为什么 `rho/theta/phi` 信息结构和 SAR `range+Doppler` 不同 |
| 图 | 图 4-2 | 给出 RF09 负例机制定位 |
| 图 | 图 4-4 | 给出 RF10 机制苗头，说明 `range+Doppler` 方向不是完全无效 |
| 图 | 图 4-7 | 给出 RF12-b screen 失败，支撑不继续局部裁剪 |
| 表 | 表 4-2 | 压缩量测通道边界 |
| 表 | 表 4-3 | 压缩 RF 点云统计响应与归因边界 |
| 表 | 表 4-4 | 收束最终能力边界 |

这个最小组合足以支撑当前 T08-B 主结论：RFOC 在当前 `rho/theta/phi` tracking 场景下没有稳定正向性能证据，但其失败不是简单由实现、reference、速度 rank、单个噪声参数、匹配区 schedule 或 OC 权重造成，而是受量测统计结构、几何演化和完整场景链条共同限制。
