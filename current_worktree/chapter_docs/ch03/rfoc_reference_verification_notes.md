# 第 3 章 RFOC 引用核验记录

更新时间：2026-07-05

本文档记录 T08-B 落版前已经核过的引用信息，避免后续又从旧记忆或模糊 DOI 恢复。

## 1. 本轮核验方式

- 核验来源：Crossref DOI API / DOI 解析元数据。
- 核验对象：RF-SUF/SUF 方法文献、OC/FEJ 背景、tracking 教材、Fisher/CRLB 教材、`range-azimuth-elevation` 雷达跟踪场景、`range-rate` 雷达跟踪场景。
- 使用范围：只用于论文引用格式和场景背景支撑，不改变 EXP-001 到 EXP-007 的实验结论。

## 2. 已核引用

| ID | 核验结果 | DOI / URL | 用途 |
| --- | --- | --- | --- |
| CH03-L002 | Cui, Wei, Chen, Li, Li, 2019, IEEE Transactions on Vehicular Technology, 68(9), 8671-8682 | https://doi.org/10.1109/TVT.2019.2931923 | SUF / sigma-point update 背景 |
| CH03-L007 | Huang, Mourikis, Roumeliotis, 2010, The International Journal of Robotics Research, 29(5), 502-528 | https://doi.org/10.1177/0278364909353640 | OC / observability consistency 背景 |
| CH03-L008 | Huang, Mourikis, Roumeliotis, 2009, Experimental Robotics, pages 373-382 | https://doi.org/10.1007/978-3-642-00196-3_43 | FEJ / consistency 背景，可选 |
| CH03-L009 | Bar-Shalom, Li, Kirubarajan, Wiley monograph, issued 2002-01-04, print ISBN 9780471416555, electronic ISBN 9780471221272 | https://doi.org/10.1002/0471221279 | 雷达跟踪建模、RMSE/NIS/NEES 等评价指标背景 |
| CH03-L010 | Kay, 1993, Prentice Hall PTR, Englewood Cliffs, N.J.; ISBN-10 0133457117 / ISBN-13 9780133457117 | https://openlibrary.org/isbn/0133457117 | Fisher information / CRLB 理论背景 |
| CH03-L011 | Li and Jin, 2025 ICCEIC, pages 418-421 | https://doi.org/10.1109/ICCEIC67916.2025.11308215 | `range-azimuth-elevation` 雷达目标跟踪场景依据 |
| CH03-L012 | Duan, Li, Han, Zhu, 2005 Information Fusion, 8 pp. | https://doi.org/10.1109/ICIF.2005.1591846 | `range-rate` / `rhodot` 雷达跟踪量测背景 |

## 3. 注意事项

- OC 主引用建议优先使用 CH03-L007。CH03-L008 是 FEJ 背景补充，正文篇幅紧时可以不单独展开。
- CH03-L011 是较新的会议文献，适合作为量测场景参考，不适合作为 RFOC 有效性的强证据。
- CH03-L012 可用于解释 range-rate / Doppler 量测通道在雷达跟踪中的常见性，但它不是 INS/RFOC 文献。
- Kay 1993 的 estimation theory 教材只作为 CRLB/Fisher 理论背景；Crossref 查询没有得到可直接填入的本书 DOI，本轮已用 Open Library 核到 ISBN 和出版地。
- 旧记忆中的 `10.1177/0278364910370354` 不是本轮核到的 OC 论文 DOI；正式正文不要使用该 DOI。
