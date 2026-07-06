# SRC 真实IMU Q与已知窗口9R诊断

- 生成时间：2026-06-18 02:00:55
- MC次数：10
- 场景：`measurement_scenario=outlier_only`，`outlier_model=variance_burst`，`outlier_sigma_scale=3.0`，`outlier_mean_shift=[0;0]`。
- 真实IMU Q设置：在SRC确定性IMU基础上，按Q注入gyro/acc白噪声和gyro/acc bias随机游走；SAR量测真值和粗差窗口保持原SRC设置。
- 滤波器Q设置：每个真实Q case都比较名义filter-Q和matched filter-Q。
- 对比：`CKF`、`CKF-known3sigmaR`、`CKF-oracleSkipWindow`。
- MAT数据：`src_trueq_oracle9r_diagnostic_results.mat`

![global true Q sweep](src_trueq_oracle9r_global.png)

![all true Q cases](src_trueq_oracle9r_allcases.png)

## 结论

- 不支持真实惯导Q过小是主因：真实IMU噪声从确定性到全局Q x1000，已知窗口9R仍未在outlier position上优于对应CKF。
- 全局真实Q扫描中，名义filter-Q下known9R相对CKF的最佳outlier位置RMSE差值为 `0.331108 m`。
- 全局真实Q扫描中，matched filter-Q下known9R相对CKF的最佳outlier位置RMSE差值为 `0.338176 m`。
- 全局真实Q扫描中，名义filter-Q下skip-window相对CKF的最佳outlier位置RMSE差值为 `17.2932 m`。
- 全局真实Q扫描中，matched filter-Q下skip-window相对CKF的最佳outlier位置RMSE差值为 `17.2856 m`。
- known9R最佳案例：名义filter-Q为 `imu_white_1000`，matched filter-Q为 `imu_white_1000`。

## 全局真实Q扫描表

| True Q case | CKF nom | known nom | delta nom | skip nom delta | CKF matched | known matched | delta matched | skip matched delta | known nom Kpos | known matched Kpos |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| true global Q x0 | 38.7889 | 39.1375 | 0.348556 | 17.3122 | 38.7464 | 39.1156 | 0.369207 | 17.3368 | 0.230464 | 0.23048 |
| true global Q x0.01 | 38.7241 | 39.0888 | 0.36467 | 17.3388 | 38.7609 | 39.1245 | 0.363662 | 17.3365 | 0.230525 | 0.230487 |
| true global Q x0.1 | 38.7288 | 39.116 | 0.387257 | 17.3603 | 38.7952 | 39.1472 | 0.351998 | 17.3083 | 0.230417 | 0.230511 |
| true global Q x1 | 38.7347 | 39.112 | 0.377357 | 17.3464 | 38.7347 | 39.112 | 0.377357 | 17.3464 | 0.230457 | 0.230457 |
| true global Q x3 | 38.7242 | 39.0849 | 0.360658 | 17.3347 | 38.6808 | 39.0585 | 0.37775 | 17.3555 | 0.230524 | 0.230612 |
| true global Q x10 | 38.7458 | 39.1241 | 0.378233 | 17.3555 | 38.725 | 39.0897 | 0.364739 | 17.3243 | 0.23049 | 0.230628 |
| true global Q x30 | 38.779 | 39.1101 | 0.331108 | 17.2932 | 38.7985 | 39.1367 | 0.338176 | 17.2856 | 0.230537 | 0.230664 |
| true global Q x100 | 38.823 | 39.1763 | 0.35322 | 17.3188 | 38.8535 | 39.2135 | 0.360019 | 17.3336 | 0.230696 | 0.23075 |
| true global Q x300 | 38.8052 | 39.236 | 0.430813 | 17.5371 | 38.7819 | 39.2108 | 0.428864 | 17.5558 | 0.230524 | 0.231339 |
| true global Q x1000 | 38.5031 | 39.0619 | 0.558759 | 17.8882 | 38.432 | 39.0286 | 0.596602 | 17.9699 | 0.230635 | 0.233029 |

## 分块真实Q注入表

| True Q case | CKF nom | known nom | delta nom | skip nom delta | CKF matched | known matched | delta matched | skip matched delta | known nom Kpos | known matched Kpos |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| true gyro white Q x10 | 38.7659 | 39.1306 | 0.364753 | 17.3119 | 38.7392 | 39.1334 | 0.394119 | 17.3532 | 0.230609 | 0.230519 |
| true gyro white Q x100 | 38.7367 | 39.1177 | 0.381026 | 17.3206 | 38.7356 | 39.1129 | 0.377326 | 17.3241 | 0.230538 | 0.230482 |
| true gyro white Q x1000 | 38.8441 | 39.187 | 0.342931 | 17.4957 | 38.9033 | 39.2339 | 0.330556 | 17.4846 | 0.230649 | 0.230972 |
| true accelerometer white Q x10 | 38.7681 | 39.137 | 0.368844 | 17.3377 | 38.7708 | 39.1282 | 0.357438 | 17.3116 | 0.230411 | 0.230561 |
| true accelerometer white Q x100 | 38.768 | 39.1331 | 0.365047 | 17.3245 | 38.7401 | 39.1034 | 0.363272 | 17.3149 | 0.230461 | 0.230527 |
| true accelerometer white Q x1000 | 38.7064 | 39.1012 | 0.394756 | 17.3951 | 38.7505 | 39.1426 | 0.392084 | 17.3985 | 0.230595 | 0.230534 |
| true gyro bias random-walk Q x10 | 38.7603 | 39.1286 | 0.368288 | 17.3368 | 38.7501 | 39.095 | 0.344889 | 17.2943 | 0.230508 | 0.230668 |
| true gyro bias random-walk Q x100 | 38.7177 | 39.0967 | 0.37899 | 17.3432 | 38.7725 | 39.1266 | 0.354136 | 17.3001 | 0.230651 | 0.230541 |
| true gyro bias random-walk Q x1000 | 38.7728 | 39.1422 | 0.369339 | 17.3534 | 38.7714 | 39.1435 | 0.372116 | 17.3447 | 0.230496 | 0.230469 |
| true accelerometer bias random-walk Q x10 | 38.666 | 39.0512 | 0.385201 | 17.3545 | 38.6911 | 39.0459 | 0.354846 | 17.3116 | 0.230576 | 0.230666 |
| true accelerometer bias random-walk Q x100 | 38.6194 | 39.0246 | 0.405207 | 17.3862 | 38.734 | 39.0954 | 0.361401 | 17.3202 | 0.23057 | 0.230771 |
| true accelerometer bias random-walk Q x1000 | 38.8629 | 39.1817 | 0.31887 | 17.3016 | 38.7695 | 39.1349 | 0.36548 | 17.3614 | 0.230599 | 0.232618 |
| true gyro+accelerometer white Q x100 | 38.7284 | 39.0885 | 0.36011 | 17.2846 | 38.721 | 39.0935 | 0.372529 | 17.3168 | 0.230561 | 0.230685 |
| true gyro+accelerometer white Q x1000 | 38.6195 | 38.9233 | 0.303815 | 17.3986 | 38.5743 | 38.8919 | 0.317591 | 17.4656 | 0.230572 | 0.230904 |
| true gyro+accelerometer bias RW Q x100 | 38.7615 | 39.1413 | 0.379757 | 17.3423 | 38.7494 | 39.1154 | 0.36597 | 17.3295 | 0.230465 | 0.230788 |
| true gyro+accelerometer bias RW Q x1000 | 38.8328 | 39.1485 | 0.315686 | 17.2529 | 38.7761 | 39.1507 | 0.374599 | 17.3485 | 0.230703 | 0.23258 |
