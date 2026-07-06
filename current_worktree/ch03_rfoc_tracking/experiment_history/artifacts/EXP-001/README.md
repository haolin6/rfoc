# EXP-001：RF09 T05 点云形状诊断

本归档保存 2026-07-05 运行的 RF09 T05 shape debug 和 shape screen 结果。

## 归档内容

- `t05_shape_debug/`：1 次 MC，用于验证 shape 诊断链路。
- `t05_shape_screen/`：10 次 MC，用于判断 RF09 shape 现象是否稳定。

## 核心结论

`RF-SUF-only` 的白化点云 Gram 差异稳定为约 `0.164`，说明 RF 后验点云不是 CKF 点云的简单复刻；但该差异进入当前 tracking 量测统计后，`Pzz/Pxz/K` used-vs-std 差异仅为 `1e-4` 量级，且相对 high-sample reference 的 `K_gain=-0.355`。这说明 RF09 负例的失败位置更可能在“RF 点云形状与当前量测统计不匹配”，而不是速度子空间 rank 不足或 reference 采样噪声。
