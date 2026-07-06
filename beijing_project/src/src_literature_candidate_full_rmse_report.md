# SRC 文献候选方法全程 RMSE 曲线

- Created: 2026-05-17 02:46:40
- Source MAT: `/Users/haolin6/Desktop/北京项目/src/src_literature_candidate_suite_results.mat`
- 曲线含义：每个时刻对 20 次 Monte Carlo 的位置/速度误差范数求 RMSE。
- 红色底纹和红色虚线边界：量测异常窗口。
- 可辨识度：CKF、VRF、ROCRCKF 使用加粗主线；其余方法用高对比颜色、线型和稀疏 marker 区分。

- 显示范围：位置 RMSE 固定为 `0-300 m`，速度 RMSE 固定为 `0-45 m/s`；位置图会裁掉少量起始高瞬态，以突出异常窗口内差异。

## 总览图

![position grid](src_literature_candidate_full_rmse_position_grid.png)

![velocity grid](src_literature_candidate_full_rmse_velocity_grid.png)

## 分场景图

### clean

![clean](src_literature_candidate_full_rmse_clean.png)

### variance_sigma3

![variance_sigma3](src_literature_candidate_full_rmse_variance_sigma3.png)

### mean_shift_range_r30

![mean_shift_range_r30](src_literature_candidate_full_rmse_mean_shift_range_r30.png)

### mean_shift_doppler_d200

![mean_shift_doppler_d200](src_literature_candidate_full_rmse_mean_shift_doppler_d200.png)

### mean_shift_r30_d200

![mean_shift_r30_d200](src_literature_candidate_full_rmse_mean_shift_r30_d200.png)

### mean_shift_range_r50

![mean_shift_range_r50](src_literature_candidate_full_rmse_mean_shift_range_r50.png)

### mean_shift_doppler_d333

![mean_shift_doppler_d333](src_literature_candidate_full_rmse_mean_shift_doppler_d333.png)

### mean_shift_r50_d333

![mean_shift_r50_d333](src_literature_candidate_full_rmse_mean_shift_r50_d333.png)
