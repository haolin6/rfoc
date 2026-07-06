# 第 3 章 RFOC 引用落版映射

更新时间：2026-07-05

本文档用于把 `rfoc_boundary_manuscript_section_v1.md` 中的 `CH03-Lxxx` 证据占位转换为正式引用。当前正文草稿保留 `CH03-Lxxx` 是为了追踪证据来源；搬入论文模板时，按下表替换为 BibTeX key 或参考文献管理器编号。

## 1. ID 到 BibTeX key 映射

| 文献 ID | BibTeX key | 当前用途 | 落版建议 |
| --- | --- | --- | --- |
| CH03-L001 | `Cui2023ROCRCKF` | ROCRCKF/RFOC 原文、OC 权重来源 | 必引 |
| CH03-L002 | `Cui2019SigmaPointUpdate` | SUF / sigma-point update 谱系 | 建议引用 |
| CH03-L003 | `Cui2021HighDegreeRFSUF` | RF-SUF / high-degree CKF 背景 | 建议引用 |
| CH03-L004 | 暂无 | 早期 posterior sigma-point transform 背景 | 正文可不引；若引需另核 DOI/出处 |
| CH03-L005 | `Arasaratnam2009CubatureKalmanFilters` | CKF 基础 | 必引 |
| CH03-L006 | `Julier2004UnscentedFiltering` | sigma-point filtering 背景 | 可选；若篇幅紧可不引 |
| CH03-L007 | `Huang2010ObservabilityRules` | OC / 一致性主背景 | 必引 |
| CH03-L008 | `Huang2009FirstEstimatesJacobian` | FEJ / consistency 背景 | 可选；OC 段落可与 L007 合引 |
| CH03-L009 | `BarShalom2002EstimationTrackingNavigation` | tracking 建模和评价指标 | 建议引用 |
| CH03-L010 | `Kay1993EstimationTheory` | Fisher information / CRLB 理论 | 建议引用 |
| CH03-L011 | `Li2025RangeAzimuthElevationTracking` | `range-azimuth-elevation` 雷达目标跟踪场景 | 建议引用，但只作为场景依据 |
| CH03-L012 | `Duan2005RangeRateTracking` | `range-rate` / `rhodot` 雷达量测背景 | 可选引用 |

## 2. 正文引用替换建议

| 当前正文占位 | 建议替换 |
| --- | --- |
| `[CH03-L001-CH03-L003]` | `\cite{Cui2023ROCRCKF,Cui2019SigmaPointUpdate,Cui2021HighDegreeRFSUF}` |
| `[CH03-L005, CH03-L006]` | `\cite{Arasaratnam2009CubatureKalmanFilters,Julier2004UnscentedFiltering}` |
| `[CH03-L001]` | `\cite{Cui2023ROCRCKF}` |
| `[CH03-L007, CH03-L008]` | `\cite{Huang2010ObservabilityRules,Huang2009FirstEstimatesJacobian}` |
| `[CH03-L010]` | `\cite{Kay1993EstimationTheory}` |
| `[CH03-L009]` | `\cite{BarShalom2002EstimationTrackingNavigation}` |
| `[CH03-L011]` | `\cite{Li2025RangeAzimuthElevationTracking}` |
| `[CH03-L012]` | `\cite{Duan2005RangeRateTracking}` |

## 3. 段落级引用口径

### 方法来源段

正文中“ROCRCKF/RF-SUF 文献表明……”这一句建议引用 CH03-L001 到 CH03-L003。这里的口径是方法来源和机制谱系，不应写成“这些文献证明本章 tracking 场景有效”。

### CKF / sigma-point 段

CKF 基础应优先引用 CH03-L005。CH03-L006 只用于说明 sigma-point filtering 背景，若正文篇幅有限，可保留 CKF 一篇即可。

### OC / FEJ 段

OC 一致性主背景建议优先引用 CH03-L007。CH03-L008 可作为 FEJ 补充，但正文必须说明其来自 SLAM/一致性滤波语境，不等同于本章 RFOC 的直接性能证据。

### Fisher / CRLB 段

CH03-L010 用于 Fisher information / CRLB 理论定义，CH03-L009 用于 tracking 评价指标和雷达跟踪建模背景。这里要继续保持当前正文口径：Fisher rank / pseudo-CRLB 是信息结构解释，不是 RFOC 有效性的证明。

### 雷达量测场景段

CH03-L011 可支撑 `range-azimuth-elevation` 类三维位置雷达目标跟踪场景，CH03-L012 可支撑 `range-rate` / `rhodot` 量测通道常见性。两者都不能作为 RFOC 机制正例，只能作为场景和量测模型背景。

## 4. 仍需补齐

1. 正式落版时仍需按学校参考文献格式统一大小写、作者缩写、会议/期刊名称格式。
2. 若导师要求完整 RF-SUF 谱系，可回头核 CH03-L004；当前正文不依赖 CH03-L004。
