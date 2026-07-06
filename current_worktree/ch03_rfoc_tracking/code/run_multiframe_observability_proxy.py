from __future__ import annotations

import os
from pathlib import Path

os.environ.setdefault(
    "MPLCONFIGDIR",
    "/private/tmp/codex-matplotlib",
)

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
import numpy as np


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "results" / "observability_proxy"


def radar_jacobian_pos(pos: np.ndarray, radar: np.ndarray) -> np.ndarray:
    rel = pos - radar
    x, y, z = rel
    rho2 = float(rel @ rel)
    rho = np.sqrt(rho2)
    xy2 = x * x + y * y
    xy = np.sqrt(xy2)

    h = np.zeros((3, 3), dtype=float)
    h[0] = rel / rho
    h[1] = np.array([-y / xy2, x / xy2, 0.0])
    h[2] = np.array(
        [
            -x * z / (rho2 * xy),
            -y * z / (rho2 * xy),
            xy / rho2,
        ]
    )
    return h


def cumulative_information(
    p0: np.ndarray,
    v0: np.ndarray,
    radar: np.ndarray,
    dt: float,
    steps: int,
    r_std: np.ndarray,
) -> dict[str, np.ndarray]:
    r_inv = np.diag(1.0 / (r_std**2))
    info = np.zeros((6, 6), dtype=float)
    out: dict[str, list[float]] = {
        "window": [],
        "rank_pos": [],
        "rank_vel": [],
        "rank_full": [],
        "trace_info_pos": [],
        "trace_info_vel": [],
        "pseudo_crlb_pos": [],
        "pseudo_crlb_vel": [],
        "cond_full": [],
    }

    for k in range(steps):
        t = k * dt
        pos = p0 + t * v0
        h_pos = radar_jacobian_pos(pos, radar)
        j = np.zeros((3, 6), dtype=float)
        j[:, 0:3] = h_pos
        j[:, 3:6] = t * h_pos
        info += j.T @ r_inv @ j

        pos_info = info[0:3, 0:3]
        vel_info = info[3:6, 3:6]
        full_rank = np.linalg.matrix_rank(info, tol=1e-8)
        pos_rank = np.linalg.matrix_rank(pos_info, tol=1e-8)
        vel_rank = np.linalg.matrix_rank(vel_info, tol=1e-8)

        def pseudo_crlb(block: np.ndarray) -> float:
            if np.linalg.matrix_rank(block, tol=1e-8) < block.shape[0]:
                return np.inf
            return float(np.sqrt(np.trace(np.linalg.pinv(block))))

        out["window"].append(k + 1)
        out["rank_pos"].append(pos_rank)
        out["rank_vel"].append(vel_rank)
        out["rank_full"].append(full_rank)
        out["trace_info_pos"].append(float(np.trace(pos_info)))
        out["trace_info_vel"].append(float(np.trace(vel_info)))
        out["pseudo_crlb_pos"].append(pseudo_crlb(pos_info))
        out["pseudo_crlb_vel"].append(pseudo_crlb(vel_info))
        out["cond_full"].append(float(np.linalg.cond(info + 1e-12 * np.eye(6))))

    return {k: np.asarray(v) for k, v in out.items()}


def write_csv(path: Path, data: dict[str, np.ndarray]) -> None:
    cols = list(data)
    arr = np.column_stack([data[c] for c in cols])
    np.savetxt(
        path,
        arr,
        delimiter=",",
        header=",".join(cols),
        comments="",
        fmt="%.10g",
    )


def plot(data: dict[str, np.ndarray], path: Path) -> None:
    window = data["window"]
    crlb_pos = data["pseudo_crlb_pos"].copy()
    crlb_vel = data["pseudo_crlb_vel"].copy()
    crlb_pos[~np.isfinite(crlb_pos)] = np.nan
    crlb_vel[~np.isfinite(crlb_vel)] = np.nan

    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "axes.unicode_minus": False,
            "font.size": 10,
        }
    )
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 3.6))

    axes[0].plot(window, data["rank_pos"], marker="o", label="position block")
    axes[0].plot(window, data["rank_vel"], marker="s", label="velocity block")
    axes[0].plot(window, data["rank_full"], marker="^", label="full 6D")
    axes[0].set_title("Cumulative Fisher rank")
    axes[0].set_xlabel("window length / frames")
    axes[0].set_ylabel("rank")
    axes[0].set_ylim(-0.1, 6.2)
    axes[0].grid(True, alpha=0.25)
    axes[0].legend(frameon=False, fontsize=8)

    axes[1].semilogy(window, data["trace_info_pos"], marker="o", label="position")
    axes[1].semilogy(window, data["trace_info_vel"], marker="s", label="velocity")
    axes[1].set_title("Information trace")
    axes[1].set_xlabel("window length / frames")
    axes[1].set_ylabel("trace")
    axes[1].grid(True, which="both", alpha=0.25)
    axes[1].legend(frameon=False, fontsize=8)

    axes[2].plot(window, crlb_pos, marker="o", label="position pseudo-CRLB")
    axes[2].plot(window, crlb_vel, marker="s", label="velocity pseudo-CRLB")
    axes[2].set_title("Pseudo-CRLB proxy")
    axes[2].set_xlabel("window length / frames")
    axes[2].set_ylabel("sqrt(trace(pinv(F)))")
    axes[2].grid(True, alpha=0.25)
    axes[2].legend(frameon=False, fontsize=8)

    fig.suptitle("Single radar rho/theta/phi: multi-frame observability proxy", y=1.02)
    fig.tight_layout()
    fig.savefig(path, dpi=220, bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    p0 = np.array([6000.0, -1200.0, 900.0])
    v0 = np.array([80.0, 18.0, 1.5])
    radar = np.array([0.0, -2500.0, 0.0])
    r_std = np.array([35.0, np.deg2rad(0.35), np.deg2rad(0.35)])

    data = cumulative_information(
        p0=p0,
        v0=v0,
        radar=radar,
        dt=1.0,
        steps=60,
        r_std=r_std,
    )

    write_csv(OUT / "ch03_multiframe_observability_proxy.csv", data)
    plot(data, OUT / "ch03_multiframe_observability_proxy.png")

    first_vel_full = int(data["window"][np.where(data["rank_vel"] >= 3)[0][0]])
    final_pos = data["pseudo_crlb_pos"][-1]
    final_vel = data["pseudo_crlb_vel"][-1]
    report = f"""# 第 3 章多帧可观性代理实验

更新时间：2026-07-04

## 实验目的

验证单雷达 `rho/theta/phi` 量测在单帧与多帧条件下对位置和速度子空间的信息贡献差异。该实验只作为 RFOC 中期路线 A 的可观性解释，不作为 RFOC 性能优势证据。

## 设置

- 状态代理：`[p_x,p_y,p_z,v_x,v_y,v_z]`。
- 运动模型：CV，`p_k = p_0 + k dt v_0`。
- 量测：单雷达 `rho/theta/phi`。
- 信息累计：`I_N = sum_k J_k^T R^-1 J_k`，其中 `J_k = H_pos(p_k)[I, k dt I]`。
- 输出：累计 Fisher rank、位置/速度信息 trace、pseudo-CRLB 代理。

## 结果

- 第 1 帧时，位置块 rank 为 `{int(data['rank_pos'][0])}`，速度块 rank 为 `{int(data['rank_vel'][0])}`。这说明单帧角距量测直接约束位置，但不直接观测速度。
- 累计到第 `{first_vel_full}` 帧后，速度块 rank 达到 `3`，说明速度信息主要通过多帧动态传播间接累积。
- 60 帧累计后，位置 pseudo-CRLB 代理约为 `{final_pos:.3f}`，速度 pseudo-CRLB 代理约为 `{final_vel:.3f}`。

## PPT 口径

中期 PPT 可写：`rho/theta/phi` 单帧量测不直接给出速度信息，因此当前 RFOC 不宜沿用旧 SAR range+Doppler 的 VelOC 口径；更稳妥的第 3 章路线是把 OC 定位为多帧可观性边界与一致性修正。

不能写：该曲线证明 RF-SUF / RF-OC 在新场景中已经优于 CKF。
"""
    (OUT / "ch03_multiframe_observability_proxy_report.md").write_text(
        report,
        encoding="utf-8",
    )
    print(f"Wrote {OUT}")


if __name__ == "__main__":
    main()
