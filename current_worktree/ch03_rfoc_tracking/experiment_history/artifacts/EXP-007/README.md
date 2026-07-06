# EXP-007：RF12 local-positive-window 复核

本归档记录 EXP-006 后的 RF12 局部正响应窗口实验。目标是验证：如果 RF10 的正响应集中在局部 range/rhodot 几何段，把该几何段截取、平移或缩短后，是否能把 RF-SUF-only 的机制指标稳定推过 screen 线。

## 归档内容

- `rf12_debug/`：RF12 local-positive-window 1 次 MC debug。
- `rf12b_debug/`：RF12-b tight-positive-kernel 1 次 MC debug。
- `rf12b_screen/`：RF12-b tight-positive-kernel 10 次 MC screen。
- `run_ch03_rfoc_tracking_smoke_rf12.m`：本轮 runner 快照。

## 关键结果

- RF12 debug：RF-SUF-only `K_better_fraction=0.438`、`K_gain=0.416`。`K_gain` 很强，但逐 update better fraction 不过线，说明粗窗口仍混入负响应。
- RF12-b debug：RF-SUF-only `K_better_fraction=0.714`、`K_gain=0.157`，单次 MC 通过机制线；但这是 7 个 radar updates 的短窗口，必须 screen 验证。
- RF12-b screen：RF-SUF-only 回落到 `K_better_fraction=0.429`、`K_gain=0.099`，stress-window 位置/速度 RMSE 相对 CKF 约为 `-0.1% / 0.0%`，没有形成稳定机制 + 性能证据。

## 结论

RF12 证明 EXP-006 的局部正响应不是一个可以直接通过截取窗口稳定复现的正例。局部窗口能让 `K_gain` 保持正值，但 `K_better_fraction` 对 MC 随机性和短窗口采样非常敏感，10 次 screen 后仍低于 `0.60`。

因此，当前不应继续无限缩短窗口来“挑”正响应。合理回撤是：把 RF10/RF12 写成能力边界证据，说明 `range+Doppler` 和特定局部几何可以产生 RF 统计响应，但该响应在当前 tracking runner 中不稳定、不能可靠转化为性能优势。

下一步若继续探索，应换一个维度，而不是继续裁剪 RF10：例如检查初始协方差 / reference 采样稳定性对短窗口 `K_better_fraction` 的影响，或回到北京 SAR 匹配区定义重建更真实的 proxy。
