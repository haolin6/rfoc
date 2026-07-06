# RFOC minimal package

This branch is a lightweight upload package for the RFOC capability-boundary work.
It intentionally keeps only source code, scenario definitions, paper material, and
experiment notes needed to understand and reproduce the reasoning path.

## Contents

- `beijing_project/src/`
  - Extracted from `/Users/haolin6/Desktop/北京项目/src`.
  - Contains MATLAB scene construction, SRC/RFOC runners, filter configuration,
    selection helpers, and related markdown notes.
  - Binary data and generated result files from the Beijing project are excluded.

- `papers/Cui_2023_ROCRCKF_RemoteSensing.pdf`
  - The main ROCRCKF/RFOC reference paper used as the algorithm source reference.

- `current_worktree/ch03_rfoc_tracking/`
  - Current Chapter 3 tracking-side test code, scenario registry, experiment
    history notes, artifact reports, and markdown-only result summaries.

- `current_worktree/ch03_rfoc_measurement_ablation/zhu_INS_15d_rtp_package/`
  - Current local 15D SAR/INS RFOC measurement-ablation package, including
    MATLAB code, package docs, and markdown experiment history.

- `current_worktree/chapter_docs/ch03/`
  - Chapter 3 RFOC task/status documents, mechanism drafts, final boundary
    writeups, and formal manuscript/check files.

## Exclusion rule

The package excludes generated data and heavy artifacts, including:

- `.mat`
- `.png`, `.jpg`, `.jpeg`
- `.csv`
- `.pyc` and `__pycache__/`
- rendered figures, result images, and cached outputs

The only binary artifact intentionally included is the RFOC reference PDF under
`papers/`.

## Suggested reading order

1. `current_worktree/chapter_docs/ch03/rfoc_capability_boundary_status.md`
2. `current_worktree/chapter_docs/ch03/rfoc_capability_boundary_tasks.md`
3. `current_worktree/ch03_rfoc_tracking/experiment_history/experiment_log.md`
4. `current_worktree/ch03_rfoc_measurement_ablation/zhu_INS_15d_rtp_package/docs/RF-OC算法说明.md`
5. `beijing_project/src/src_posci_huber_rfoc_algorithm_flow.md`

