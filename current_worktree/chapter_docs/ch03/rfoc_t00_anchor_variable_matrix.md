# T00 正负锚点变量矩阵

更新时间：2026-07-05

本文档对应 `rfoc_capability_boundary_tasks.md` 中的 T00。目标是把北京正例、第 3 章 tracking 负例、SAR `rho/theta/phi` 量测替换负例放到同一张变量表中，明确哪些变量已经被排除，哪些仍然值得进入 T01-T06。

RF09 更新：T01 已验证多视线 `rho/theta/phi+3rhodot`。该实验把速度 Fisher rank 提升到 `3`，但 RF-SUF-only 仍未通过机制验收，因此“速度子空间直接满秩可观”已从待验证改为“非充分条件”。T05 shape 诊断进一步显示，RF09 中 RF 点云确实变形，但这种变形没有转化为更好的 `Pzz/Pxz/K`。SAR 正例对照显示，`range+Doppler` 中 RF 点云能产生两个数量级更强的 `Pzz/Pxz/K` 统计响应并获得正 `K_gain`。Postprop reference 复核显示，上一拍后验传播 reference 能把 RF09 负结果缓和为 `K_better_fraction=0.318`、`K_gain=-0.030`，但仍未通过筛选线，因此 reference 口径不是 RF09 失败的主要解释。RF10 更新：第 3 章 tracking runner 中的单站 `range+Doppler` 已产生机制苗头，`K_better_fraction=0.566`、`K_gain=0.116`，但仍未达到筛选线。

## 1. 三个锚点

| 锚点 | 场景 | 量测 | 几何/匹配区 | 核心结果 | 当前判定 |
| --- | --- | --- | --- | --- | --- |
| A 正例 | clean SAR/INS | `range + Doppler` | 匹配区切换比例 0.800，约 48/60 SAR 更新发生切换 | RF-SUF-only：位置 RMSE 改善 4.186%，`K_better_fraction=0.980`，`K_gain=0.854`；VelOC 速度改善 17.452% | RF 机制成立，但速度性能仍需要区分 RF 与 OC |
| B 负例 | 第 3 章 tracking smoke | 单雷达 `rho/theta/phi` | 固定单雷达，几何平滑，无匹配区切换 | RF-SUF-only 与 CKF 几乎重合，`K_better_fraction≈0.49`，`K_gain≈0`，位置/速度 Fisher rank 为 3/0 | RF 未激活 |
| C 关键负例 | 原 SAR/INS 轨迹 + `rho/theta/phi` 替换 | `rho/theta/phi` | 保留匹配区切换比例 0.800 | RF-SUF-only：位置 RMSE 只改善 0.491%，速度 RMSE 恶化 0.131%，`K_better_fraction=0.018`，`K_gain=-9956.559` | 排除“匹配区切换本身足够激活 RF” |

## 2. 变量矩阵

| 变量层面 | A：SAR `range+Doppler` 正例 | B：tracking `rho/theta/phi` 负例 | C：SAR `rho/theta/phi` 替换负例 | 状态标记 | 推论 |
| --- | --- | --- | --- | --- | --- |
| 直接速度量测 | 有 Doppler，Fisher 代理中速度 rank 为 1；SAR 正例 `K_gain=0.587` | 无，速度 rank 为 0；RF08 单站 `rhodot` rank 为 1；RF09 多视线 `rhodot` rank 为 3 但 `K_gain=-0.355`；RF10 单站 `range+Doppler` rank 为 2/1 且 `K_gain=0.116` | 无，速度 rank 为 0 | 已验证非充分，且 range+Doppler 有机制苗头 | 速度通道强度不是充分条件：RF08 rank 1 和 RF09 rank 3 都未激活 RF；RF10 说明关键更像 `range+Doppler` 的量测统计结构，而非速度 rank 本身 |
| 位置量测维度 | range 位置方向低秩 | `rho/theta/phi` 单帧位置 rank 为 3 | `rho/theta/phi` 单帧位置 rank 为 3 | 已有负证据 | 位置近全可观时，RF-SUF 未自然形成优势；位置块 OC 易过保守 |
| 匹配区切换 | 高，0.800 | 无 | 高，0.800 | 已验证非充分 | 匹配区切换可能放大 RF 差异，但没有 Doppler 时不足以让 RF-SUF-only 通过机制验收 |
| 固定雷达/视线平滑 | 否，匹配区/地标来源频繁变化 | 是 | 否 | 待验证 | 视线多样性仍可能重要，但必须和量测通道拆开验证 |
| 真值机动强度 | SAR/INS 轨迹更复杂 | tracking smoke 较平滑，虽已接回 INS 编排但真值近 CV | 保留原 SAR/INS 轨迹 | 已有负证据但未完全排除 | 复杂轨迹单独不能解释 RF 成功，因为 C 保留复杂轨迹仍失败 |
| 状态传播耦合 | 完整 15D SAR/INS 耦合 | 15D INS 误差状态骨架，姿态/零偏耦合较弱 | 完整 15D SAR/INS 耦合 | 已有负证据但未完全排除 | 15D 耦合不是充分条件；仍需检查多帧可观性权重是否能利用间接耦合 |
| Q 噪声尺度 | Q 消融显示 RF-only 位置随 Q 增大有变化，VelOC 小 Q 速度较好 | 已有 tracking 多轮尝试，但未系统做边界地图 | C 使用 SAR 替换实验默认设置 | 待验证 | Q/R 可能影响一致性和性能，但目前没有证据显示它能单独激活 RF reference |
| R 噪声尺度 | range/Doppler 噪声与旧机制绑定 | range/angle 噪声未系统扫 | `rho/theta/phi` 默认噪声 | 待验证 | 需要 T01/T04 联动，尤其是 Doppler/rhodot 噪声强弱 |
| RF reference / shape 口径 | 2048 高采样 reference 下 RF-SUF 明显优于 CKF 点云；本 worktree 对照中 `Pzz/Pxz/K` diff 为 `1.432e-02 / 5.093e-03 / 1.885e-02`，`K_gain=0.587` | RF09 shape 诊断中 `sigma_gram_diff=0.164` 但 Gaussian `K_gain=-0.355`，postprop reference 后仍只有 `0.318/-0.030`；RF10 `range+Doppler` 中 `Pzz/Pxz/K` diff 提升到 `2.231e-01 / 1.269e-01 / 2.819e-01`，`K_gain=0.116` | 256 高采样 reference 下 RF-SUF 显著差于 CKF 点云 | 已验证 reference 非主因，range+Doppler 有机制苗头 | reference 不是完全偏向 CKF；postprop reference 会缓和 RF09 负结果但不转正，关键仍在量测统计能否把 RF 点云变形成更接近 reference 的 `Pzz/Pxz/K` |
| RF propagation | 原 SAR 线性 RF 传播可产生差异 | RF07-b 非线性误差 sigma 传播仍失败 | 未作为主变量 | 已有负证据 | “线性 Phi 压制 RF”不是当前主要解释 |
| OC 子空间 | VelOC 对速度一致性和速度 RMSE 有收益 | PosOC/PaperPVOC 恶化，WeakVelOC/IndirectOC 只改善一致性 | VelOC-like 速度收益几乎被 CKF+VelOC-like 复现 | 已验证需隔离 | OC 可以改善一致性或速度表现，但不能自动归因于 RF；后续必须保留 CKF+OC-like 对照 |

状态标记含义：

- 已验证有效：已有实验同时支持机制和性能，且归因相对清楚。
- 已验证无效/非充分：已有实验能排除它作为单独解释。
- 混合证据：有正负证据，需要专门实验拆分。
- 待验证：当前证据不足，适合进入后续任务。

## 3. 已排除的解释

1. “RF00 只是 5 次 MC 偶然失败”已经被 RF00 formal 50 MC 排除。
2. “只要有匹配区切换，RF-SUF 就会生效”已经被 C 排除。
3. “单纯弱几何、快速角度变化、低更新率、普通 S-turn、角度分支边界足够激活 RF”已被 RF01-RF07 排除。
4. “线性 `Phi` 传播压制了 RF”已被 RF07-b 初步排除。
5. “在无 Doppler/range-rate 的 `rho/theta/phi` 场景中，直接套 VelOC-like 就能证明 RF-OC 有效”已被 CKF+VelOC-like 对照排除。
6. “位置块 OC 或论文原始 PV 权重能直接迁移到当前位置近全可观场景”已被 PaperPVOC/PosOC/GeomOC 结果排除。
7. “只要速度子空间直接满秩可观，RF-SUF 就会自动激活”已被 RF09 排除。
8. “RF09 失败只是 RF 点云没有形成新形状”已被 T05 shape 诊断排除；RF-SUF-only `sigma_gram_diff=0.164`，但 `K` 没有改善。
9. “RF 点云形状存在就足够”已被 SAR/RF09 正负对照收紧为非充分条件；SAR 和 RF09 的关键差别在量测统计响应强度和 `K_gain` 方向。
10. “RF09 失败主要是 Gaussian `P_pred` reference 偏向 CKF”已被 postprop reference screen 初步排除；RF-SUF-only 只从 `0.031 / -0.355` 缓和到 `0.318 / -0.030`，仍低于筛选线。

## 4. 仍然耦合、需要优先拆开的变量

### 优先变量 1：速度量测通道的强度和方向数

当前证据已经收紧：A 有 Doppler 且 RF 机制成立；B/C 无直接速度通道且 RF 失败；RF08 的单站 `rhodot` 只把速度 rank 提到 1，但仍失败；RF09 的多视线 `rhodot` 把速度 rank 提到 3，仍失败。因此 T01 不应继续只问“速度 rank 是否够”，而要问：

- SAR `range + Doppler` 的量测非线性结构是否与 tracking `rho/theta/phi+rhodot` 本质不同；
- Gaussian high-sample reference 是否无法刻画 RF 的上一拍后验传播优势；
- Doppler/rhodot 噪声强弱是否只是调性能和一致性，而不会改变 RF reference 指标。

### 优先变量 2：RF reference 与高采样诊断口径

A 中 `K_gain=0.854`，C 中 `K_gain=-9956.559`，同一类 reference 口径给出强正和强负。C 的极端负 gain 可能是真实失败，也可能受 reference 定义、量测维度、K 归一化或样本数影响。因此 T05 需要在 T01 前后穿插复核：

- Gaussian high-sample reference 是否适合 `rho/theta/phi`；
- 是否需要加入后验传播 reference；
- `Pzz/Pxz/K` 三者是否应分开判定，而不是只看 `K_gain`。

### 优先变量 3：OC 子空间与 CKF+OC-like 归因隔离

OC 的一致性修正确实可能有用，但多次实验显示 RF 版本和 CKF+OC-like 控制版本几乎重合。因此后续任何 RF+OC 的正结果都必须回答：

- RF-SUF-only 是否先有机制苗头；
- CKF+OC-like 是否复现主要收益；
- OC 改善的是 RMSE、NEES/coverage，还是只是保守化。

## 5. 下一步实验选择

RF09 已完成上述多视线速度投影验证、T05 reference / shape 诊断，以及 SAR 正例对照。下一步不宜继续堆速度投影，而应围绕已经收紧的机制逻辑做选择：

1. 把“量测统计结构决定 RF 形状是否有用”作为下一轮主假设。
2. 如果要继续找正向场景，优先靠近 SAR `range+Doppler` 的非线性统计结构，而不是继续增加 `rhodot` 视线数。
3. “上一拍后验点云传播 reference”已完成，结果不支持继续把 RF09 失败主要归因于 reference 口径；下一步若继续找正向场景，应设计更接近 SAR `range+Doppler` 的非线性量测结构。
