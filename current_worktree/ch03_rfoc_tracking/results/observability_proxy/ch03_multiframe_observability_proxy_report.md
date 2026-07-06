# 第 3 章多帧可观性代理实验

更新时间：2026-07-04

## 实验目的

验证单雷达 `rho/theta/phi` 量测在单帧与多帧条件下对位置和速度子空间的信息贡献差异。该实验只作为 RFOC 中期路线 A 的可观性解释，不作为 RFOC 性能优势证据。

## 设置

- 状态代理：`[p_x,p_y,p_z,v_x,v_y,v_z]`。
- 运动模型：CV，`p_k = p_0 + k dt v_0`。
- 量测：单雷达 `rho/theta/phi`。
- 信息累计：`I_N = sum_k J_k^T R^-1 J_k`，其中 `J_k = H_pos(p_k)[I, k dt I]`。
- 输出：累计 Fisher rank、位置/速度信息 trace、pseudo-CRLB 代理。

## 结果

- 第 1 帧时，位置块 rank 为 `3`，速度块 rank 为 `0`。这说明单帧角距量测直接约束位置，但不直接观测速度。
- 累计到第 `2` 帧后，速度块 rank 达到 `3`，说明速度信息主要通过多帧动态传播间接累积。
- 60 帧累计后，位置 pseudo-CRLB 代理约为 `10.227`，速度 pseudo-CRLB 代理约为 `0.342`。

## PPT 口径

中期 PPT 可写：`rho/theta/phi` 单帧量测不直接给出速度信息，因此当前 RFOC 不宜沿用旧 SAR range+Doppler 的 VelOC 口径；更稳妥的第 3 章路线是把 OC 定位为多帧可观性边界与一致性修正。

不能写：该曲线证明 RF-SUF / RF-OC 在新场景中已经优于 CKF。
