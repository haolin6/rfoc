# SRC 3σ粗差窗口通道信息诊断

- 生成时间：2026-06-18 02:15:36
- MC次数：20
- 场景：`outlier_only` + `variance_burst`，粗差窗口真实量测噪声标准差为名义3倍，均值偏置为0。
- 对比：CKF、双通道known9R、range-only known9R、Doppler-only known9R、窗口内近似mute range、窗口内近似mute Doppler、整窗口skip。
- 机制量：量测误差 `z-z_true`、预测/模型误差 `z_true-z_pred`、innovation、Kalman gain分块、prior-to-post位置误差平方变化。
- MAT数据：`src_channel_information_diagnostic_results.mat`

![channel diagnostic](src_channel_information_diagnostic.png)

## 结论

- 不支持简单丢弃3sigma窗口：CKF在outlier窗口每次SAR更新平均仍降低位置误差平方 241.892 m^2，说明窗口量测虽然变脏但仍含净约束。
- outlier位置RMSE最佳非CKF变体为 `known9R Doppler-only`，相对CKF差值 `-0.278347 m`；若该值为正，表示仍不如CKF。
- CKF outlier窗口通道贡献近似：range通道平均位置误差平方变化 `48.1211 m^2/update`，Doppler通道为 `191.824 m^2/update`；更强净修正通道为 `doppler`。
- CKF outlier窗口RMS：量测误差 `[9.07063, 64.2441]`，预测/模型误差 `[9.25352, 77.3121]`，innovation `[13.332, 102.622]`，顺序为 `[range, Doppler]`。

## 算法对比表

| 算法 | outlier pos RMSE | delta vs CKF | recovery pos RMSE | outlier vel RMSE | Kpos-range | Kpos-Doppler | update benefit |
|---|---:|---:|---:|---:|---:|---:|---:|
| CKF | 37.6372 | 0 | 46.9724 | 6.96134 | 0.342013 | 0.114269 | 241.892 |
| known9R both | 38.2574 | 0.620176 | 45.2103 | 7.52852 | 0.209001 | 0.0603395 | 386.424 |
| known9R range-only | 38.4753 | 0.838099 | 47.5366 | 6.91228 | 0.21102 | 0.116946 | 233.287 |
| known9R Doppler-only | 37.3588 | -0.278347 | 44.7257 | 7.58053 | 0.333021 | 0.0591151 | 394.374 |
| mute range in window | 40.6101 | 2.97288 | 48.7319 | 6.83551 | 4.53078e-06 | 0.121687 | 194.265 |
| mute Doppler in window | 54.5058 | 16.8686 | 43.4223 | 9.11715 | 0.364234 | 1.44018e-06 | 126.078 |
| skip whole window | 57.8416 | 20.2044 | 44.8251 | 9.09194 | NaN | NaN | NaN |

## CKF通道机制表

| 阶段 | meas err range | meas err Doppler | pred err range | pred err Doppler | innovation range | innovation Doppler | actual benefit | range benefit | Doppler benefit |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| clean | 2.94861 | 18.9337 | 80.2479 | 1483.48 | 80.3913 | 1485.26 | 44955.3 | 8743.7 | 37661.2 |
| outlier | 9.07063 | 64.2441 | 9.25352 | 77.3121 | 13.332 | 102.622 | 241.892 | 48.1211 | 191.824 |
| recovery | 3.07989 | 19.3743 | 8.67682 | 71.1469 | 9.2679 | 71.8353 | 78.2267 | 24.1646 | 53.4213 |
