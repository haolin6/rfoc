# EXP-005：RF11 switching 与 RF10 R 尺度复核

本归档记录 RF10 之后的两条快速迭代：

1. RF11：在 `range+Doppler` 基础上加入 switching reference centers，模拟 SAR-like 视线 / 匹配区变化。
2. T04：在 RF10 上做 `R x0.5` 与 `R x2` 小范围噪声尺度复核。

## 归档内容

- `rf11_debug/`：RF11 switching `range+Doppler` 1 次 MC debug。
- `rf10_t04_rscale0p5_debug/`：RF10 `R x0.5` 1 次 MC debug。
- `rf10_t04_rscale2_debug/`：RF10 `R x2` 1 次 MC debug。
- `rf10_t04_rscale0p5_screen/`：RF10 `R x0.5` 10 次 MC screen。
- `run_ch03_rfoc_tracking_smoke_rf11_t04.m`：本轮 runner 快照。

## 关键结果

- RF11 switching debug：RF-SUF-only `K_better_fraction=0.164`、`K_gain=0.039`，`Pzz/Pxz/K` used-vs-std diff 只有 `5.424e-04 / 4.990e-04 / 3.711e-03`。这比 RF10 的 `1e-1` 量级响应弱很多。
- RF10 `R x0.5` debug：RF-SUF-only 一次 MC 中达到 `K_better_fraction=0.656`、`K_gain=0.301`，但 10 次 screen 回落到 `0.543 / 0.100`，没有稳定通过机制线。
- RF10 `R x2` debug：RF-SUF-only stress-window RMSE 有较大单次改善，但机制指标变为 `K_better_fraction=0.443`、`K_gain=-0.254`，不支持 RF 机制激活。

## 结论

RF11 排除了一个朴素假设：在 tracking runner 中任意切换 `range+Doppler` 有效观测站，并不会自动复现北京 SAR 正例中的 RF-SUF 优势，反而可能把 RF10 的强量测统计响应打弱。

T04 的小范围 R 尺度复核说明：RF10 的 `K_better_fraction=0.566` 不是简单由量测噪声过大或过小导致。调小 R 能在单次 MC 中制造机制过线现象，但 10 次 MC 不稳定；调大 R 则可能改善单次 RMSE，却丢失 RF reference 机制证据。

下一步应避免继续盲目调 R 或任意切换站位。更合理的缩圆方向是：围绕 RF10 的固定 `range+Doppler` 强统计响应，分析哪些时间段 / 几何条件贡献 `K_better_fraction`，再决定是否做局部窗口设计、Q 尺度复核或更贴近北京 SAR 匹配区定义的 switching。
