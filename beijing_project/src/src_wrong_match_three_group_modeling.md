# SRC 匹配区错配的三组粗差窗口建模建议

## 1. 问题定义

当前要建模的不是普通雷达噪声变大，而是匹配区身份错配：

```text
滤波器认为当前 SAR 量测来自匹配区 a：
z_k = h(x_k, s_a) + v_k

但真实图像匹配到了附近匹配区 b：
z_k = h(x_k, s_b) + v_k
```

因此创新中出现的额外项是：

```text
m_k^{a->b} = h(x_k, s_b) - h(x_k, s_a)
```

这个项可以作为 SAR 量测空间的均值偏移建模，但它不是全局常数。即使 `b` 固定，`m_k^{a->b}` 也会随飞行器位置、速度、视线方向和速度投影缓慢变化。

所以更准确的描述是：

```text
固定邻居错配导致的几何驱动时变均值偏移窗口
```

不是：

```text
零均值标准差放大
```

也不是：

```text
每帧随机换一个邻居的混合粗差
```

## 2. 当前 SRC 场景下实际会选到哪些匹配区

基于当前 `src` 场景、50 个离线预选匹配区，以及 60 个 SAR 更新帧，实际被选中的匹配区只有 9 个：

| 50 区局部 ID | 出现帧数 | SAR update 范围 |
|---:|---:|---:|
| 15 | 4 | 1-4 |
| 8 | 4 | 5-8 |
| 18 | 28 | 9-36 |
| 21 | 3 | 37-39 |
| 28 | 5 | 40-44 |
| 25 | 11 | 45-55 |
| 29 | 2 | 56-57 |
| 33 | 1 | 58 |
| 37 | 2 | 59-60 |

其中 `a=18` 占 `28/60` 帧，是当前场景里最有代表性的匹配区；后段主要由 `a=25` 贡献。

## 3. 为什么要分三组

如果 `b` 从原始 2000 个网格匹配区中取 `a` 周围一圈 8 邻域，那么距离只有两类：

```text
上下左右邻居：1500 m
对角邻居：2121 m
```

但 SAR 量测偏移不只由距离决定，还由错配方向、视线几何、速度投影共同决定。因此同样是 1500 m 错配，也可能表现为完全不同的通道粗差。

当前统计显示，8 邻域可以自然分成三组：

| 组别 | 代表方向 | 距离 | 主要表现 |
|---|---|---:|---|
| Doppler 主导 | `+x / -x` | 1500 m | Doppler 通道大偏移，range 中等或较小 |
| range 主导 | `+y / -y` | 1500 m | range 通道大偏移，Doppler 相对较小 |
| 双通道 | 四个对角方向 | 2121 m | range 和 Doppler 同时明显偏移 |

这三组比“统一一个粗差强度”更符合物理机制，也更适合作为论文或实验里的可解释分组。

## 4. 代表性数值范围

### 4.1 总体 8 邻域统计

对当前实际选中过的 9 个 `a`，分别统计其原始 2000 网格中的 8 个邻居：

| 指标 | 中位数 | 均值 | 95% 分位 |
|---|---:|---:|---:|
| `|range 偏移|` | 约 952 m | 约 906 m | 约 1664 m |
| `|Doppler 偏移|` | 约 4132 | 约 3923 | 约 7210 |
| `sqrt(NIS)` | 约 160 | 约 162 | 约 230 |

如果只保留当前帧也可见的邻居：

| 指标 | 中位数 | 均值 | 95% 分位 |
|---|---:|---:|---:|
| `|range 偏移|` | 约 953 m | 约 902 m | 约 1729 m |
| `|Doppler 偏移|` | 约 4066 | 约 3513 | 约 6829 |
| `sqrt(NIS)` | 约 151 | 约 159 | 约 231 |

这说明当前错配粗差强度远大于此前简单设置的 `[50; 333]` 常量偏移。

### 4.2 主导匹配区 `a=18` 的方向统计

`a=18` 出现 28 帧，是当前最主要的匹配区。若固定错到其 8 邻域：

| 错配方向 | 距离 | median `dR` | median `dD` | 类型 |
|---|---:|---:|---:|---|
| `+x` | 1500 m | +151 m | +4139 | Doppler 主导 |
| `-x` | 1500 m | -23 m | -4552 | Doppler 主导 |
| `+y` | 1500 m | +995 m | +11 | range 主导 |
| `-y` | 1500 m | -914 m | -254 | range 主导 |
| `+x+y` | 2121 m | +1112 m | +4227 | 双通道 |
| `+x-y` | 2121 m | -730 m | +4235 | 双通道 |
| `-x+y` | 2121 m | +947 m | -4591 | 双通道 |
| `-x-y` | 2121 m | -913 m | -5194 | 双通道 |

这个表给出的核心结论是：

```text
同样 1500 m 错配：
x 方向更容易打到 Doppler；
y 方向更容易打到 range；
对角方向通常两个通道都被打到。
```

## 5. 建议的三组粗差窗口

为了后续仿真清晰、可解释，建议把错匹配窗口分成三组。

### 5.1 Group A：Doppler 主导错配

物理含义：

```text
a 固定错到 x 方向邻居 b
```

建议均值偏移窗口：

```text
[dR; dD] ≈ [0~300 m; ±4000~5000]
```

更简洁的代表值：

```text
[dR; dD] = [200 m; 4500]
```

或保留符号对照：

```text
[+200; +4500]
[-200; -4500]
```

适合检验：

- Doppler 通道强错配时，滤波器是否误更新速度；
- Huber / Student-t / VB 类方法是否能识别单通道强创新；
- 第三帧切换后速度恢复是否拖尾。

### 5.2 Group B：range 主导错配

物理含义：

```text
a 固定错到 y 方向邻居 b
```

建议均值偏移窗口：

```text
[dR; dD] ≈ [±900~1100 m; 0~800]
```

更简洁的代表值：

```text
[dR; dD] = [1000 m; 300]
```

或保留符号对照：

```text
[+1000; +300]
[-1000; -300]
```

适合检验：

- range 大偏移对位置更新的破坏；
- 位置 RMSE 是否比速度 RMSE 更敏感；
- 第三帧切换后位置误差是否明显滞后恢复。

### 5.3 Group C：双通道错配

物理含义：

```text
a 固定错到对角邻居 b
```

建议均值偏移窗口：

```text
[dR; dD] ≈ [±900~1400 m; ±4000~5500]
```

更简洁的代表值：

```text
[dR; dD] = [1000 m; 4500]
```

或做符号组合：

```text
[+1000; +4500]
[+1000; -4500]
[-1000; +4500]
[-1000; -4500]
```

适合检验：

- 最强的身份错配场景；
- range 与 Doppler 同时偏移时，滤波器是否出现更强耦合误更新；
- 鲁棒方法是否只压制单通道而漏掉双通道关联错误。

## 6. 第三帧切换窗口建议

这里需要把两个概念分开：

- `b`：真实错匹配到的附近区域，通常来自原始 2000 个网格匹配区的邻域；
- `c`：第三帧后上游重新选择的匹配区，它来自当前系统维护的 50 个候选匹配区。

因此第三帧不是默认切换到 `b`。更准确的窗口应写成：

```text
第 1 帧：滤波器用 a，真实量测来自 b，存在 m_k^{a->b}
第 2 帧：滤波器仍用 a，真实量测来自 b，存在 m_k^{a->b}
第 3 帧：上游在 50 个候选匹配区中重新选择 c，滤波器改用 c
第 4-8 帧：观察 recovery
```

因此实验分段建议：

```text
wrong-match window: 2 个 SAR 更新帧
switch frame: 第 3 个 SAR 更新帧
recovery window: 后续 5 个 SAR 更新帧
```

注意：第 3 帧后不能简单理解为“量测身份已经对齐到 b”。它更像一次上游数据关联重选：系统从旧的 `a` 跳到候选集合中的 `c`。如果 `c` 与真实图像来源已经自洽，则身份错配窗口结束；如果 `c` 只是另一个候选区，则第 3 帧后的创新还会包含新的关联偏差。因此实验里应单独记录 `a`、`b`、`c`，不要把 `c` 强行设成 `b`。

## 7. 对现有粗差仿真的指导意义

此前使用的简单均值偏移，例如：

```text
[dR; dD] = [50; 333]
```

对于真实 1500 m 邻域错配来说偏弱，尤其是 Doppler 通道。

更建议用三组代表场景替代单一粗差：

| 场景 | 建议代表值 | 解释 |
|---|---:|---|
| Doppler 主导 | `[200; 4500]` | x 方向邻居错配 |
| range 主导 | `[1000; 300]` | y 方向邻居错配 |
| 双通道 | `[1000; 4500]` | 对角邻居错配 |

如果担心代表值过强，可以再加一组半强度版本：

```text
Doppler 主导弱版：[100; 2500]
range 主导弱版：[600; 200]
双通道弱版：[600; 2500]
```

但主线建议仍以当前统计得到的三组代表值为准。

## 8. 最终结论

当前 `src` 场景下，匹配区身份错配应按三组建模：

```text
1. Doppler 主导：x 方向邻居，主要打 Doppler
2. range 主导：y 方向邻居，主要打 range
3. 双通道：对角邻居，同时打 range 和 Doppler
```

每次真实错配只固定成一个 `b`，所以实验中不要把 8 个邻居随机混成一个窗口。更合理的做法是：

```text
每组单独跑；
每次实验固定一个错配方向；
窗口内保持同一个 b；
第三帧由 50 个候选匹配区重新选择 c；
比较错配窗口和 recovery 阶段的 RMSE、创新和鲁棒权重。
```

这样既符合物理场景，也能解释 range / Doppler 两维为什么在不同错配方向下表现不一样。

## 9. 三组初查窗口重跑实验

### 9.1 实验口径

本节把上面的三组建模建议接到实际保留算法重跑结果中。实验只改变粗差建模方式, 不修改滤波器代码。

- 日期: 2026-05-22
- 场景: `src/main.m` 几何, 50 个离线预选匹配区
- MC 次数: 20
- 粗差模型: `measurement_scenario=outlier_only`, `outlier_model=mean_shift`, `outlier_sigma_scale=1`
- 三组均值偏移:
  - Group A Doppler 主导: `[dR; dD]=[200; 4500]`
  - Group B range 主导: `[dR; dD]=[1000; 300]`
  - Group C 双通道: `[dR; dD]=[1000; 4500]`
- 粗差窗口:

```text
[14 15]
[29 30]
[44 45]
```

这里的“两帧”是 **2 个 SAR 更新帧**, 不是 2 秒。当前重跑为了保留之前全程 RMSE 多窗口评估习惯, 每组放了 3 次错配事件, 因而总 outlier 统计为:

```text
3 个窗口 x 2 个 SAR 更新帧 = 6 个 SAR 更新帧
```

summary 中对应:

```text
clean=39, outlier=6, recovery=15
```

### 9.2 对比算法

本轮按最新筛选要求, 已经从默认保留算法列表和本轮实验中去掉 `CI` / `PosCI` / `Federated` 等融合支线, 只保留核心滤波器候选和必要对照:

| 角色 | 算法 |
|---|---|
| 基线 | `CKF-15D` |
| 一层硬门控 | `CKF-3SigmaSkip-15D` |
| 单独鲁棒量测 | `Huber-CKF-15D` |
| Huber + RFOC 单滤波器 | `Huber-RFOC-CKF-15D` |
| 错配均值偏移主对照 | `ROCRCKF-credGate-15D` |

## 10. Group A: Doppler 主导错配

- 均值偏移: `[200; 4500]`
- 结果文件: `/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_summary_wrongmatch_gate_groupA_doppler_2u_mc20.md`
- 图像: `/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_gate_groupA_doppler_2u_mc20.png`

![Group A Doppler RMSE](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_gate_groupA_doppler_2u_mc20.png)

### 10.1 全程和最终 RMSE

| Filter | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---:|---:|---:|---:|
| CKF-15D | 729.497 | 58.5182 | 121.895 | 26.6391 |
| CKF-3SigmaSkip-15D | 220.59 | 11.2931 | 244.483 | 16.1226 |
| Huber-CKF-15D | 317.621 | 24.7761 | 40.5972 | 10.4945 |
| Huber-RFOC-CKF-15D | 324.362 | 30.6637 | 35.5379 | 14.775 |
| ROCRCKF-credGate-15D | 187.353 | 9.10582 | 41.5708 | 10.2905 |

### 10.2 分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 497.195 | 29.2156 | 1249.96 | 109.547 | 857.466 | 75.7344 |
| CKF-3SigmaSkip-15D | 184.917 | 11.2375 | 101.798 | 10.3222 | 118.218 | 11.2676 |
| Huber-CKF-15D | 213.583 | 18.846 | 392.334 | 27.8644 | 359.383 | 32.3969 |
| Huber-RFOC-CKF-15D | 191.504 | 21.8277 | 518.414 | 39.7917 | 351.396 | 40.5936 |
| ROCRCKF-credGate-15D | 136.559 | 8.96494 | 30.9925 | 7.95129 | 42.3191 | 8.54391 |

Group A 的直接结论: Doppler 强错配下, `ROCRCKF-credGate-15D` 对 outlier / recovery 的 p/v 仍最稳。`CKF-3SigmaSkip-15D` 作为一层硬门控能显著压住 outlier, 但 final position 明显差于 credGate 和 Huber。`Huber-RFOC-CKF-15D` 没有比 Huber 单独更稳。

## 11. Group B: Range 主导错配

- 均值偏移: `[1000; 300]`
- 结果文件: `/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_summary_wrongmatch_gate_groupB_range_2u_mc20.md`
- 图像: `/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_gate_groupB_range_2u_mc20.png`

![Group B Range RMSE](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_gate_groupB_range_2u_mc20.png)

### 11.1 全程和最终 RMSE

| Filter | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---:|---:|---:|---:|
| CKF-15D | 425.325 | 26.1575 | 204.295 | 9.63423 |
| CKF-3SigmaSkip-15D | 220.59 | 11.2931 | 244.483 | 16.1226 |
| Huber-CKF-15D | 255.013 | 16.492 | 97.971 | 8.42901 |
| Huber-RFOC-CKF-15D | 328.924 | 16.3263 | 134.32 | 9.63328 |
| ROCRCKF-credGate-15D | 186.925 | 9.05096 | 39.7114 | 10.038 |

### 11.2 分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 274.956 | 20.3231 | 686.762 | 28.8893 | 515.118 | 33.9009 |
| CKF-3SigmaSkip-15D | 184.917 | 11.2375 | 101.798 | 10.3222 | 118.218 | 11.2676 |
| Huber-CKF-15D | 182.658 | 13.7758 | 270.624 | 15.6359 | 240.934 | 20.5142 |
| Huber-RFOC-CKF-15D | 165.357 | 10.6692 | 590.814 | 22.0919 | 374.673 | 22.5136 |
| ROCRCKF-credGate-15D | 135.925 | 8.82431 | 40.8154 | 9.04107 | 36.9949 | 8.35355 |

Group B 的直接结论: range 主导错配下, `ROCRCKF-credGate-15D` 仍是 outlier / recovery 最优。`CKF-3SigmaSkip-15D` 比 Huber 更能压 outlier, 但 final position 变差, 说明硬跳过会牺牲后段收敛。`Huber-RFOC-CKF-15D` 在 outlier position 上明显不稳。

## 12. Group C: 双通道错配

- 均值偏移: `[1000; 4500]`
- 结果文件: `/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_summary_wrongmatch_gate_groupC_both_2u_mc20.md`
- 图像: `/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_gate_groupC_both_2u_mc20.png`

![Group C Both RMSE](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_gate_groupC_both_2u_mc20.png)

### 12.1 全程和最终 RMSE

| Filter | whole pos RMSE/m | whole vel RMSE/(m/s) | final pos RMSE/m | final vel RMSE/(m/s) |
|---|---:|---:|---:|---:|
| CKF-15D | 1581.85 | 65.9955 | 732.666 | 15.9972 |
| CKF-3SigmaSkip-15D | 220.59 | 11.2931 | 244.483 | 16.1226 |
| Huber-CKF-15D | 396.982 | 29.2676 | 83.163 | 9.49241 |
| Huber-RFOC-CKF-15D | 455.894 | 33.2225 | 105.567 | 13.0274 |
| ROCRCKF-credGate-15D | 187.382 | 9.49998 | 42.7627 | 10.1912 |

### 12.2 分段 RMSE

| Filter | clean pos | clean vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | 1273.16 | 39.8605 | 1949.91 | 111.988 | 2023.26 | 86.3516 |
| CKF-3SigmaSkip-15D | 184.917 | 11.2375 | 101.798 | 10.3222 | 118.218 | 11.2676 |
| Huber-CKF-15D | 254.365 | 23.5318 | 558.609 | 28.8151 | 498.07 | 37.717 |
| Huber-RFOC-CKF-15D | 202.47 | 22.9954 | 899.9 | 44.4274 | 564.539 | 44.405 |
| ROCRCKF-credGate-15D | 136.652 | 9.26599 | 33.4268 | 8.54999 | 42.2539 | 9.06878 |

Group C 的直接结论: 双通道强错配是最能拉开差距的场景。`CKF-3SigmaSkip-15D` 能把千米级 outlier 压到百米级, 但 `ROCRCKF-credGate-15D` 仍保持几十米级 outlier / recovery position, 是当前三组错配里最稳定的算法。`Huber-RFOC-CKF-15D` 在双通道强偏移下不适合作为主线。

## 13. 三组结果汇总

### 13.1 各组最优结果

| 场景 | 最优算法 | whole pos/vel | outlier pos/vel | recovery pos/vel |
|---|---|---:|---:|---:|
| Group A Doppler `[200;4500]` | ROCRCKF-credGate | 187.353 / 9.10582 | 30.9925 / 7.95129 | 42.3191 / 8.54391 |
| Group B Range `[1000;300]` | ROCRCKF-credGate | 186.925 / 9.05096 | 40.8154 / 9.04107 | 36.9949 / 8.35355 |
| Group C Both `[1000;4500]` | ROCRCKF-credGate | 187.382 / 9.49998 | 33.4268 / 8.54999 | 42.2539 / 9.06878 |

### 13.2 关键算法 outlier position 对比

| 算法 | Group A Doppler | Group B Range | Group C Both |
|---|---:|---:|---:|
| CKF-15D | 1249.96 | 686.762 | 1949.91 |
| CKF-3SigmaSkip-15D | 101.798 | 101.798 | 101.798 |
| Huber-CKF-15D | 392.334 | 270.624 | 558.609 |
| Huber-RFOC-CKF-15D | 518.414 | 590.814 | 899.9 |
| ROCRCKF-credGate-15D | 30.9925 | 40.8154 | 33.4268 |

### 13.3 关键算法 recovery position 对比

| 算法 | Group A Doppler | Group B Range | Group C Both |
|---|---:|---:|---:|
| CKF-15D | 857.466 | 515.118 | 2023.26 |
| CKF-3SigmaSkip-15D | 118.218 | 118.218 | 118.218 |
| Huber-CKF-15D | 359.383 | 240.934 | 498.07 |
| Huber-RFOC-CKF-15D | 351.396 | 374.673 | 564.539 |
| ROCRCKF-credGate-15D | 42.3191 | 36.9949 | 42.2539 |

## 14. 更新后的结论

原来的三组建模论证仍然成立: 匹配区身份错配更适合建模为固定方向的量测空间均值偏移, 并且应按 Doppler 主导、range 主导和双通道三类分别测试。

实验结果带来的新结论是:

1. 本轮已将 `CI` / `PosCI` / `Federated` 等融合支线移出默认保留算法列表和实验对比, 同时把表现较差的 `RCKF-RFOC-15D` 从图和主表中移除。
2. 在这类强均值偏移错配下, 主保留算法应优先看 `ROCRCKF-credGate-15D`。它在三组场景中 whole / outlier / recovery 的 p/v 都最稳。
3. `CKF-3SigmaSkip-15D` 说明“一层硬门控”可以显著压制强错配窗口, 但 final / clean 段代价较大, 不能等价替代 credGate。
4. `Huber-CKF-15D` 是有效的保底鲁棒对照。它显著优于 CKF, 但与 credGate 的差距仍很大。
5. `Huber-RFOC-CKF-15D` 只作为结构消融保留, 不作为错匹配主算法。
6. 因此后续如果论文主问题转向“匹配区错配 / 身份关联错误”, 结论重心应放在 `ROCRCKF-credGate-15D`, `CKF-3SigmaSkip-15D` 作为硬门控下限对照, `Huber-CKF-15D` 作为保底鲁棒对照。

## 15. credGate 门控内部机制消融

为了回答“现在的 credGate 为什么好，是门控里的哪个机制起作用”，补充了门控内部消融。这里不再比较 Huber / CKF，而是只拆 `ROCRCKF-credGate-15D` 的门控触发证据：

- `hard`：单帧 NIS / 标准化创新硬阈值；
- `global window`：全局滑窗 NIS + 通道能量 / persist 触发；
- `relative`：相对 clean baseline 的滑窗比例触发；
- `channel`：分通道 relative + GLR/CUSUM 触发，并通过 channel mask 只让异常通道参与 R 学习。

注意当前 preset 里 `global window` 触发默认关闭；它在本节作为额外 open-control 检查，不应自动算作当前收益来源。

- 消融脚本：`/Users/haolin6/Desktop/北京项目/src/run_src_wrongmatch_credgate_gate_mechanism_ablation.m`
- 汇总结果：`/Users/haolin6/Desktop/北京项目/src/src_wrongmatch_credgate_gate_mechanism_ablation_summary.md`
- 结果数据：`/Users/haolin6/Desktop/北京项目/src/src_wrongmatch_credgate_gate_mechanism_ablation_results.mat`

### 15.1 三组门控消融图

![Group A gate mechanism ablation](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupA_doppler_2u.png)

![Group B gate mechanism ablation](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupB_range_2u.png)

![Group C gate mechanism ablation](/Users/haolin6/Desktop/北京项目/src/src_retained_filter_rmse_all_wrongmatch_credgate_gate_ablation_groupC_both_2u.png)

### 15.2 关键 RMSE 结果

| 场景 | full current outlier pos | all triggers off outlier pos | channel only outlier pos | channel only final pos |
|---|---:|---:|---:|---:|
| Group A Doppler | 30.9925 | 968.032 | 30.9925 | 41.5708 |
| Group B Range | 40.8154 | 612.086 | 40.8154 | 39.7114 |
| Group C Both | 33.4268 | 1569.67 | 33.4268 | 42.7627 |

这张表说明第一层结论非常明确：

```text
门控本身是主因。
如果把所有触发都关掉，outlier position 会从几十米回到 600~1500 m 量级。
```

但“门控本身有用”不等于“四个触发源都同等重要”。本轮三组错配都很强，outlier 段里各类证据都能 100% 命中，因此 drop-one 对 outlier RMSE 不敏感：

| 场景 | all-off loss | remove hard loss | remove relative loss | remove channel loss | add global window delta |
|---|---:|---:|---:|---:|---:|
| Group A Doppler | 937.039 | 0 | 0 | -0.541402 | 0 |
| Group B Range | 571.27 | 0 | 0 | -1.72667 | 0 |
| Group C Both | 1536.24 | 0 | 0 | -0.586141 | 0 |

这里的 `loss` 是 outlier-position RMSE 相对 full-current 的变化。`remove hard` 和 `remove relative` 为 0，并不是说它们没有触发，而是因为强错配下其它机制完全冗余地接管了触发。`remove channel` 的 outlier 略低，但 final position 变差约 4~6 m，说明只看 outlier 窗口会漏掉恢复和后效代价。

### 15.3 真实触发证据

full-current credGate 下，三组 outlier 段的证据计数如下：

| 场景 | gate active | hard evidence | global-window evidence | relative evidence | channel evidence |
|---|---:|---:|---:|---:|---:|
| Group A Doppler | 120/120 | 120/120 | 120/120 | 120/120 | 120/120 |
| Group B Range | 120/120 | 120/120 | 120/120 | 120/120 | 120/120 |
| Group C Both | 120/120 | 120/120 | 120/120 | 120/120 | 120/120 |

所以对于“错配窗口本身是否被发现”，本轮三组强均值偏移没有区分度：hard、relative、global-window evidence、channel 都足够发现错配。

真正能区分机制的是 recovery / final：

- `channel only` 在三组里复现了 full-current 的 outlier / recovery / final 指标；
- `hard only` 能抓住 outlier，但 recovery / final 一般不如 full-current；
- `relative only` 和 `global window only` 也能抓住 outlier，但 final position 通常比 full-current 差；
- `full + global window` 与 full-current 完全一致，说明当前收益不是由默认关闭的 global-window 触发贡献出来的。

### 15.4 机制结论

本节给出的解释应写成：

1. `ROCRCKF-credGate-15D` 的主要收益首先来自“只在可信粗差证据出现时才打开 VB-R 学习”，否则所有触发关闭后会退回到 600~1500 m 量级的 outlier position。
2. 在当前三组强错配窗口中，`hard` 瞬时阈值是充分触发器，但不是 full-current 最稳 final/recovery 的核心机制。
3. 当前 full-current 行为最像由 `channel` 分通道触发与 mask 主导：它单独启用即可复现 full-current，并且避免只用 hard / relative / global window 时出现的 final position 变差。
4. `relative` 提供恢复段持续证据，但与 channel 机制高度重叠；在本轮强错配下，它不是唯一必要项。
5. `global window` 在当前 preset 默认关闭，开启后没有改变三组 RMSE，因此不能把现在的 credGate 结果解释为全局滑窗触发带来的收益。

因此，论文里如果要解释 credGate 为什么比三 sigma 硬跳过更稳，最合适的说法不是“它只是多了一个阈值门控”，而是：

```text
credGate 把强错配识别成可信的量测异常窗口，并用分通道触发 / mask 控制 R 学习只作用在异常通道上；
瞬时 hard 阈值足以发现强错配，但分通道机制更能解释 recovery / final 的稳定性。
```
