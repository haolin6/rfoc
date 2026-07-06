# SRC Q尺度与已知窗口9R诊断

- 生成时间：2026-06-18 01:25:36
- MC次数：10
- 场景：`measurement_scenario=outlier_only`，`outlier_model=variance_burst`，`outlier_sigma_scale=3.0`，`outlier_mean_shift=[0;0]`。
- Q设置：全局Q尺度扫描 + 四个输入噪声块单独放大 + 白噪声/零偏随机游走成组放大。
- 对比：`CKF-15D`、`CKF-known3sigmaR-15D`、`CKF-oracleSkipWindow-15D`。
- 判据：若Q放大后known3sigmaR或skip-window相对CKF在outlier窗口显著变好，同时K/更新量变大，才支持“原Q太小导致测量不被相信”。
- MAT数据：`src_qscale_oracle9r_diagnostic_results.mat`

![global Q sweep](src_qscale_oracle9r_global.png)

![all Q cases](src_qscale_oracle9r_allcases.png)

## 结论

- 不支持 Q 过小是主因：全局 Q 扫描下，已知窗口 9R 和跳过窗口都没有在 outlier position 上稳定优于 CKF。
- 全局Q扫描中，known3sigmaR相对CKF的最佳outlier位置RMSE差值为 `0.338794 m`。
- 全局Q扫描中，oracle skip-window相对CKF的最佳outlier位置RMSE差值为 `17.2783 m`。
- known3sigmaR最佳Q案例：`acc_white_1000`；skip-window最佳Q案例：`global_3`。

## 全局Q扫描表

| Q case | CKF outlier pos | known9R outlier pos | known9R-CKF | skip outlier pos | skip-CKF | CKF Kpos | known9R Kpos | known9R range scale | known9R doppler scale |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| global Q x0.01 | 38.7607 | 39.1262 | 0.365514 | 56.0878 | 17.3271 | 0.379723 | 0.230541 | 9 | 9 |
| global Q x0.1 | 38.7649 | 39.1415 | 0.376603 | 56.115 | 17.3501 | 0.379576 | 0.230416 | 9 | 9 |
| global Q x1 | 38.7889 | 39.1375 | 0.348556 | 56.1011 | 17.3122 | 0.379638 | 0.230464 | 9 | 9 |
| global Q x3 | 38.7735 | 39.1129 | 0.339391 | 56.0519 | 17.2783 | 0.37982 | 0.230636 | 9 | 9 |
| global Q x10 | 38.6991 | 39.0661 | 0.366987 | 56.0275 | 17.3284 | 0.37983 | 0.230647 | 9 | 9 |
| global Q x30 | 38.7238 | 39.0929 | 0.36906 | 56.0711 | 17.3473 | 0.379928 | 0.230738 | 9 | 9 |
| global Q x100 | 38.7593 | 39.0981 | 0.338794 | 56.0527 | 17.2934 | 0.3801 | 0.230963 | 9 | 9 |
| global Q x300 | 38.72 | 39.0971 | 0.377082 | 56.0726 | 17.3526 | 0.380257 | 0.231264 | 9 | 9 |
| global Q x1000 | 38.7055 | 39.0658 | 0.360282 | 56.053 | 17.3474 | 0.381678 | 0.233034 | 9 | 9 |

## 分块Q放大表

| Q case | CKF outlier pos | known9R outlier pos | known9R-CKF | skip outlier pos | skip-CKF | CKF Kpos | known9R Kpos | known9R range scale | known9R doppler scale |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| gyro white Q x10 | 38.7889 | 39.1375 | 0.348556 | 56.1011 | 17.3122 | 0.379638 | 0.230464 | 9 | 9 |
| gyro white Q x100 | 38.7238 | 39.0918 | 0.367981 | 56.0589 | 17.335 | 0.37972 | 0.230528 | 9 | 9 |
| gyro white Q x1000 | 38.7271 | 39.0841 | 0.356938 | 56.0717 | 17.3445 | 0.380139 | 0.230915 | 9 | 9 |
| accelerometer white Q x10 | 38.71 | 39.0924 | 0.382449 | 56.0888 | 17.3789 | 0.379655 | 0.230479 | 9 | 9 |
| accelerometer white Q x100 | 38.7671 | 39.1161 | 0.349061 | 56.0767 | 17.3096 | 0.379715 | 0.230545 | 9 | 9 |
| accelerometer white Q x1000 | 38.7562 | 39.0919 | 0.3357 | 56.0505 | 17.2943 | 0.379871 | 0.230691 | 9 | 9 |
| gyro bias random-walk Q x10 | 38.7889 | 39.1375 | 0.348556 | 56.1011 | 17.3122 | 0.379638 | 0.230464 | 9 | 9 |
| gyro bias random-walk Q x100 | 38.7889 | 39.1375 | 0.348556 | 56.1011 | 17.3122 | 0.379638 | 0.230464 | 9 | 9 |
| gyro bias random-walk Q x1000 | 38.7889 | 39.1375 | 0.348556 | 56.1011 | 17.3122 | 0.379638 | 0.230464 | 9 | 9 |
| accelerometer bias random-walk Q x10 | 38.7417 | 39.1055 | 0.363771 | 56.0763 | 17.3346 | 0.379742 | 0.23056 | 9 | 9 |
| accelerometer bias random-walk Q x100 | 38.7844 | 39.1396 | 0.355227 | 56.0941 | 17.3097 | 0.379826 | 0.230721 | 9 | 9 |
| accelerometer bias random-walk Q x1000 | 38.7144 | 39.0982 | 0.38384 | 56.0749 | 17.3605 | 0.381103 | 0.232531 | 9 | 9 |
| gyro+accelerometer white Q x100 | 38.7734 | 39.1321 | 0.358676 | 56.0965 | 17.3231 | 0.379652 | 0.23048 | 9 | 9 |
| gyro+accelerometer white Q x1000 | 38.7093 | 39.0873 | 0.378017 | 56.0943 | 17.3851 | 0.380105 | 0.230902 | 9 | 9 |
| gyro+accelerometer bias RW Q x100 | 38.7844 | 39.1396 | 0.355227 | 56.0941 | 17.3097 | 0.379826 | 0.230721 | 9 | 9 |
| gyro+accelerometer bias RW Q x1000 | 38.7144 | 39.0982 | 0.38384 | 56.0749 | 17.3605 | 0.381103 | 0.232531 | 9 | 9 |
