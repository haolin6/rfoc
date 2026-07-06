# 匹配区选择代码检查记录

## 1. 水平速度方向零速保护

涉及文件：

- `first_select.m`
- `select_optimal_landmark_sar.m`

当前代码在计算横向距离门限时使用：

```matlab
u_true_v2 = true_v(1:2) / norm(true_v(1:2));
```

该方向用于计算匹配区相对航迹水平投影方向的横向距离，并进一步施加 `cross_dis > 7500` 的约束。当前弹道水平速度分量较大，通常不会触发问题；但如果后续场景出现垂直俯冲、低速、起止点速度异常，或真实数据中水平速度估计接近零，`norm(true_v(1:2))` 可能接近 0，导致 `u_true_v2` 出现 `NaN` 或方向不稳定。

潜在影响：

- `cross_dis` 可能变成 `NaN`。
- 横向距离门限会误删当前帧的可见匹配区。
- `first_select` 可能低估匹配区可见次数。
- 在线选择可能返回 `best_idx = 0`，造成匹配更新跳过。

当前结论：

- 该问题在当前高速弹道下大概率不会触发。
- 接入通用代码包前建议保留该风险记录。
- 暂不修改代码；后续若要修正，建议在水平速度方向不可定义时关闭横向距离门限，而不是强行构造一个方向。

## 2. 场景参数对齐决定

当前决定：

- 匹配区选择与后续代码包接入时，场景定义以根目录 `src/main.m` 为准。
- 航向角使用 `sigma = +30 * pi / 180`。
- 匹配区网格中心使用 `target_pos`，不使用新包中 `target_pos - Config.landmarks.shift` 的平移网格。
- 离线递推步长使用匹配机会间隔 `dt_sar = 0.6` 秒。

说明：

`sigma` 决定飞机在水平面中的飞行方向，网格中心决定整张匹配区地图铺设的位置。二者都会直接影响距离、视角、横向距离、可见帧数和 Fisher 信息评分。因此后续不能在根目录 `src/main.m` 的场景下选择匹配区，再在另一套新包场景下评价滤波器。

蒙特卡洛次数属于统计配置。若做正式筛选，仍可按前述要求使用 20 次；但轨迹、地图、传感器和匹配区几何应以 `src/main.m` 为基准。

## 3. 保留滤波器接入记录

已在 `src` 中新增一层滤波器适配入口，用 `src/main.m` 的场景几何构造 package-compatible `Scene`，再调用此前整理过的 15 维保留滤波器实现。

新增入口：

- `build_src_scene_15d.m`：按 `src/main.m` 的 `+30 deg` 航向角、目标点居中匹配区网格、`dt_sar = 0.6 s` 离线递推步长构造场景。
- `get_src_filter_registry_15d.m`：列出当前保留的 12 个滤波器。
- `build_src_filter_cfg_15d.m`：为保留滤波器生成配置。
- `run_src_ieskf_filter.m`：保留原始 `src` 的 15D IESKF 基线，但改为使用共享 Scene 量测。
- `run_src_retained_filter_smoke.m`：在同一条 `src` 场景、同一套 50 个离线匹配区上跑通所有保留滤波器。

当前保留滤波器：

- IESKF-15D
- CKF-15D
- Huber-CKF-15D
- RCKF-RFOC-15D
- ROCRCKF-scalarR-15D
- ROCRCKF-credGate-15D
- DualR-IMM-CKF-15D
- FixedLag-robust-15D
- root alg_ckf_md_new -> gainGate-15D
- root alg_fkf -> temporalDCS-15D
- root alg_vbfkf -> ROCRCKF-gated-15D
- root alg_vbpr_srckf_lite -> DCS+Geom-15D

一次 smoke 结果已保存：

- `src_retained_filter_smoke_summary.md`
- `src_retained_filter_smoke_results.mat`

注意：

- `main.m` 仍保留为原始单滤波器 IESKF 脚本。
- 新增适配入口用于后续筛选和替换实验；正式 MC 筛选应基于这些入口继续扩展。

## 4. 对话图片渲染规范

当前项目路径包含中文目录名。为了避免 Codex 对话中本地图片渲染失败，后续在聊天里展示图片时采用以下规则：

- 对话中展示图片使用 Markdown 图片标签 `![说明](绝对路径)`。
- 图片路径必须是绝对路径。
- 优先把需要展示的图片复制到 ASCII-only 路径，例如 `/private/tmp/codex_render_assets/`，再在对话中引用该副本。
- 项目内仍保留原始结果文件，`/private/tmp/codex_render_assets/` 只作为对话渲染用副本。
- 不再在对话中直接依赖相对路径、纯文本路径或中文目录路径来渲染图片。

当前已生成渲染副本：

- `/private/tmp/codex_render_assets/src_retained_filter_rmse_all.png`
- `/private/tmp/codex_render_assets/src_retained_filter_rmse_all_noscalarr.png`
