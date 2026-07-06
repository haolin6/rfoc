# SRC Doppler-only窗口R倍率扫描

- 生成时间：2026-06-18 02:20:18
- MC次数：20
- 场景：`outlier_only` + `variance_burst`，粗差窗口真实量测噪声标准差为名义3倍，均值偏置为0。
- 扫描：只在已知粗差窗口内放大Doppler通道量测协方差，range通道保持名义R。
- MAT数据：`src_doppler_scale_sweep_results.mat`

![doppler scale sweep](src_doppler_scale_sweep.png)

## 结论

- Doppler-only窗口软降权存在小幅收益：最佳为Doppler-only R x4，相对CKF outlier位置RMSE改善1.15678 m。
- CKF outlier位置RMSE为 `37.6372 m`；最佳倍率 `4` 的outlier位置RMSE为 `36.4804 m`。

## 扫描表

| 算法 | Doppler R倍率 | outlier pos RMSE | delta vs CKF | recovery pos RMSE | recovery delta | outlier vel RMSE |
|---|---:|---:|---:|---:|---:|---:|
| CKF | NaN | 37.6372 | 0 | 46.9724 | 0 | 6.96134 |
| Doppler-only R x1 | 1 | 37.6372 | 0 | 46.9724 | 0 | 6.96134 |
| Doppler-only R x2 | 2 | 36.865 | -0.772193 | 46.2398 | -0.732549 | 7.07238 |
| Doppler-only R x4 | 4 | 36.4804 | -1.15678 | 45.49 | -1.48232 | 7.2579 |
| Doppler-only R x9 | 9 | 37.3588 | -0.278347 | 44.7257 | -2.24663 | 7.58053 |
| Doppler-only R x16 | 16 | 39.2358 | 1.59864 | 44.3041 | -2.66825 | 7.86209 |
| Doppler-only R x25 | 25 | 41.3426 | 3.70543 | 44.0523 | -2.92003 | 8.0914 |
| Doppler-only R x49 | 49 | 45.018 | 7.38079 | 43.7846 | -3.18773 | 8.41778 |
| Doppler-only R x81 | 81 | 47.6235 | 9.98628 | 43.655 | -3.31734 | 8.62233 |
