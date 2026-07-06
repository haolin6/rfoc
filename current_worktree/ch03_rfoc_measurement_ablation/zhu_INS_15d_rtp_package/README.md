# zhu_INS 15维滤波器筛选代码包

这是一个独立整理的新代码包，目标是按 `zhu_INS` 的 15 维 INS/SAR 场景重跑并筛选滤波器。原始 `zhu_INS` 和根目录滤波器文件不会被修改。

## 运行

在 MATLAB 中执行：

```matlab
cd('/Users/haolin6/Desktop/北京项目/zhu_INS_15d_filter_package')
Results = main();
```

默认执行 20 次蒙特卡洛，场景为 `clean`。

## 输出

- `docs/filter_screening_report.md`：筛选后的保留滤波器、RMSE表、发散检查。
- `docs/all_filter_candidates.md`：全部候选和六维到十五维的移植关系。
- `results/latest/selected_rmse_clean.png`：筛选滤波器 clean 场景位置/速度全程 RMSE。
- `results/latest/selected_rmse_outlier_only.png`：筛选滤波器粗差场景位置/速度全程 RMSE。
- `experiment_history/experiment_log.md`：编号实验记录。
