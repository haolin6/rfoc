# T08-F RFOC 正式交付最终质量门

更新时间：2026-07-06

本文档是 EXP-010 后、最终学校模板到位前的最后一层质量门。它的作用不是新增实验结论，而是防止后续恢复时从旧入口继续 RF10/RF12/RF13/RF14-A 小变体。

## 1. 当前判定

当前 RFOC 能力边界探索已经形成可写入正式第 4 章的结论：

```text
RFOC/RF-SUF 的收益不由速度 rank、点云 shape、匹配区切换、R 标量或 OC 补偿任一因素单独决定；
关键在于后验点云传播形状能否被量测非线性统计稳定转化为更接近 high-sample reference 的 Pzz/Pxz/K。
```

实验主线足够支撑能力边界写作，但 T08 仍未最终完成，因为缺最终 Word/LaTeX 模板整合、参考文献编号生成和正式编译/排版验证。

## 2. 已关闭的继续实验入口

| 入口 | 当前状态 | 关闭原因 |
| --- | --- | --- |
| RF10/RF12 局部窗口 | 关闭 | RF12-b debug 单次过线，但 10MC screen 回落，RMSE 基本不动 |
| RF11 任意 switching | 关闭 | `Pzz/Pxz/K` 响应弱于 RF10，不能代表 SAR matching-area 语义 |
| RF13-A matching-area schedule | 关闭 | schedule 连通且 switch fraction=`0.627`，但 `Kbetter=0.225`、`Kgain=-0.062` |
| RF13-B full SAR statistics | 关闭 | `sar_rd + R_eq` 恢复统计响应幅度，但 `Kbetter=0.167`、`Kgain=-0.136` |
| RF14-A MultiFrameOC | 关闭 | debug 苗头不能稳定复现，screen 中 RF 版本不优于 CKF+control |
| 单独 R 标量扫描 | 关闭 | `R x0.5` 未过线，`R x2` 单次改善不伴随正 `K_gain` |

因此后续不应再从“实现 RF13-A”“补 RF13-B”“调 RF14-A 权重”“裁剪 RF10/RF12 窗口”恢复。

## 3. 允许的下一步

默认下一步只有正式交付：

1. 等最终学校 Word/LaTeX 模板进入 `paper-rfoc-explore`。
2. 按 `rfoc_final_template_migration_packet.md` 迁移 `chapter04_rfoc_formal_manuscript_v1.md` 或 `.tex`。
3. 确认最终 figures 路径、参考文献编号、公式/图/表编号。
4. 完成一次正式编译、导出或人工排版检查。
5. 将 `rfoc_capability_boundary_status.md`、`rfoc_task_completion_audit.md` 和 `rfoc_t08_formal_delivery_audit.md` 更新为最终交付完成。

若导师明确要求继续实验，唯一值得重新立题的方向是更高保真北京 INS/SAR 链条复核：迁移完整 candidate selection、误差状态、匹配区生成、SAR Doppler 统计和 reference 诊断，用来解释北京正例内部为什么成立。该方向不是 RF13 tracking proxy 的小修，也不是 RF14-A 权重扫参。

## 4. 最终完成前必须保留的边界

- 不能写“RFOC 在当前 tracking 场景稳定优于 CKF”。
- 不能写“速度 Fisher rank 满秩即可激活 RFOC”。
- 不能把 RF12-b debug、RF13-A/B 或 RF14-A debug 苗头写成正式正例。
- 不能把 CKF+OC-like 也能复现的现象归因给 RF-SUF。
- 可以写“RFOC 的适用边界依赖量测统计结构是否能稳定利用后验传播点云形状”。
