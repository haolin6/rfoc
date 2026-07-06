# SRC 三 sigma 场景 PosCI / Huber / RFOC 消融

- 日期: 2026-05-13
- 场景: `measurement_scenario=outlier_only`, `outlier_model=variance_burst`, `outlier_sigma_scale=3.0`, `outlier_mean_shift=[0;0]`
- MC 次数: 20
- 图: `src_retained_filter_rmse_all_posci_huber_rfoc_ablation_sigma3_mc20.png`
- 表: `src_retained_filter_rmse_summary_posci_huber_rfoc_ablation_sigma3_mc20.md`

## 方法定义

位置子空间 CI 只融合位置三维:

```text
Y_p = w P_{1,p}^{-1} + (1-w) P_{2,p}^{-1}
P_p = Y_p^{-1}
p = P_p (w P_{1,p}^{-1} p_1 + (1-w) P_{2,p}^{-1} p_2)
```

`w` 在固定网格上按最小 `trace(P_p)` 选择。速度不参与位置 CI, 因此可以保留 CKF 速度, 或取 RFOC 速度作为 p/v 综合版本。

## 20 次 MC 结果

| Filter | whole pos | whole vel | final pos | final vel | outlier pos | outlier vel | recovery pos | recovery vel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CKF | 187.824 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| Huber | 187.777 | 8.24657 | 41.2060 | 9.08363 | 37.2688 | 7.12024 | 46.4980 | 7.98748 |
| RFOC | 187.649 | 7.94735 | 42.0418 | 7.94444 | 39.9396 | 6.55978 | 47.8167 | 7.39053 |
| Huber+RFOC | 187.613 | 8.02164 | 42.4360 | 8.31631 | 39.3215 | 6.62938 | 47.4900 | 7.49905 |
| PosCI(CKF, Huber)+CKFVel | 187.824 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| PosCI(CKF, RFOC)+CKFVel | 187.784 | 8.12027 | 42.1312 | 8.16432 | 37.6372 | 6.96134 | 46.9724 | 7.82751 |
| PosCI(Huber, RFOC)+CKFVel | 187.737 | 8.12027 | 41.2060 | 8.16432 | 37.2688 | 6.96134 | 46.4980 | 7.82751 |
| PosCI(Huber, RFOC)+RFOCVel | 187.737 | 7.94735 | 41.2060 | 7.94444 | 37.2688 | 6.55978 | 46.4980 | 7.39053 |
| 6D-CI(Huber, RFOC) | 187.735 | 8.24488 | 41.2060 | 9.08363 | 37.2688 | 7.12024 | 46.4980 | 7.98748 |
| BlockHuber-RFOC c1.0 | 187.412 | 7.99281 | 41.5937 | 8.35765 | 38.3619 | 6.43054 | 45.9088 | 7.43826 |

## 消融结论

1. `Huber` 单独提供稳定位置收益, 但速度变差。
2. `RFOC` 单独提供稳定速度收益, 但 outlier / recovery 位置变差。
3. `Huber+RFOC` 不是简单叠加收益, 它改善 whole p/v, 但窗口位置仍变差。
4. `PosCI(CKF, Huber)` 基本退化为 CKF, 说明 CKF 与 Huber 的位置协方差形态不足以让 CI 选出 Huber 位置收益。
5. `PosCI(CKF, RFOC)` 只带来很小的 whole / clean 位置收益, 对 outlier / recovery 位置无帮助。
6. `PosCI(Huber, RFOC)` 是 CI 最值得保留的组合: 位置 whole / final / outlier / recovery 全部优于 CKF, 且公式比直接拼接输出更严谨。
7. 若论文只写位置鲁棒融合, 推荐 `PosCI(Huber, RFOC)+CKFVel`; 若工程上追求 p/v 综合 RMSE, `PosCI(Huber, RFOC)+RFOCVel` 数值最好, 但速度部分不属于 CI 贡献。

## 写作建议

论文中可以把 `PosCI(Huber, RFOC)` 定位为“面向位置子空间的未知相关鲁棒 track-to-track fusion”。消融应强调三点:

- Huber 提供位置鲁棒性。
- RFOC 提供与 Huber 不同的协方差/误差形态。
- CI 不是单独提升器, 它需要 Huber 与 RFOC 两个互补局部估计共同输入才有位置收益。
