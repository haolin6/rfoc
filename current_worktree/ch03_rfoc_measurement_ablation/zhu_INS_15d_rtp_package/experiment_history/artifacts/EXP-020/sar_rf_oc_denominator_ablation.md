# SAR RF-OC 后验重构分母消融

- 生成时间：2026-06-11 10:33:43
- 蒙特卡洛次数：20
- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列，无 VB。
- 消融变量：后验点云重构白化参考协方差。
- 理论分母：`A^- = P_{k|k-1} - Q_d`。
- 样本分母：`A^- = cov(Xi_dyn)`。
- 归档编号：[EXP-020](../../experiment_history/artifacts/EXP-020)

## 全程 RMSE

| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) | fallback均值 | 重采样均值 | 后验协方差误差max |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | ok | 413.263254 | 9.020507 | 0 | 3.6e+03 | 2.92316e-15 |
| RF-VelOC-theoryDen-15D | ok | 394.657318 | 8.031278 | 0 | 0 | 0.00471775 |
| RF-VelOC-sampleDen-15D | ok | 394.657318 | 8.031278 | 0 | 0 | 0.00471775 |

## 结论

- 理论分母相对 CKF：位置 4.502%，速度 10.966%。
- 样本分母相对 CKF：位置 4.502%，速度 10.966%。
- 样本分母相对理论分母：位置 0.000%，速度 0.000%。
- 理论分母与样本分母在本轮全程 RMSE 和逐时刻 RMSE 上完全一致，说明当前实现下二者没有可观测差异，暂时没有替换默认论文式分母的必要。

## 图

- [sar_rf_oc_denominator_ablation_full_rmse.png](sar_rf_oc_denominator_ablation_full_rmse.png)：按时间步统计的位置/速度 RMSE 曲线。
