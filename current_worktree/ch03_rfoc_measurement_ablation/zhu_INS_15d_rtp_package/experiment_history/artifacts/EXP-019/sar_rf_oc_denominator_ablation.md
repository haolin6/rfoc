# SAR RF-OC 后验重构分母消融

- 生成时间：2026-06-11 10:32:30
- 蒙特卡洛次数：1
- 场景：clean SAR/INS，range + Doppler，固定每轮匹配区序列，无 VB。
- 消融变量：后验点云重构白化参考协方差。
- 理论分母：`A^- = P_{k|k-1} - Q_d`。
- 样本分母：`A^- = cov(Xi_dyn)`。
- 归档编号：[EXP-019](../../experiment_history/artifacts/EXP-019)

## 全程 RMSE

| 算法 | 状态 | 位置RMSE(m) | 速度RMSE(m/s) | fallback均值 | 重采样均值 | 后验协方差误差max |
|---|---:|---:|---:|---:|---:|---:|
| CKF-15D | ok | 249.456773 | 9.430649 | 0 | 3.6e+03 | 2.17517e-15 |
| RF-VelOC-theoryDen-15D | ok | 218.407488 | 8.473042 | 0 | 0 | 0.00140416 |
| RF-VelOC-sampleDen-15D | ok | 218.407488 | 8.473042 | 0 | 0 | 0.00140416 |

## 结论

- 理论分母相对 CKF：位置 12.447%，速度 10.154%。
- 样本分母相对 CKF：位置 12.447%，速度 10.154%。
- 样本分母相对理论分母：位置 0.000%，速度 0.000%。
- 样本协方差白化没有优于理论分母，当前场景更支持论文式理论协方差锚定。

## 图

- [sar_rf_oc_denominator_ablation_full_rmse.png](sar_rf_oc_denominator_ablation_full_rmse.png)：按时间步统计的位置/速度 RMSE 曲线。
