"""Relate whole-network cosine distance across delays to overnight forgetting by group."""
import argparse
import csv
import json

import numpy as np
from scipy import stats
from scipy.io import loadmat


def edge_vectors(path):
    data = loadmat(path, variable_names=["roi_stats_matrix"])
    if "roi_stats_matrix" not in data:
        raise ValueError("MAT file must contain the variable roi_stats_matrix.")
    matrices = np.asarray(data["roi_stats_matrix"], dtype=float)
    if matrices.ndim != 3 or matrices.shape[:2] != (43, 43):
        raise ValueError("Expected symmetric 43 x 43 x N connectivity matrices.")
    i, j = np.tril_indices(43, k=-1)
    edges = matrices[i, j].T
    if not np.isfinite(edges).all() or not np.allclose(edges, matrices[j, i].T):
        raise ValueError("Off-diagonal edges must be finite and symmetric.")
    return edges


def analyze(recent_mat, overnight_mat, mapping):
    recent, overnight = edge_vectors(recent_mat), edge_vectors(overnight_mat)
    with open(mapping, encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.DictReader(stream))
    if not rows or len({r["participant"] for r in rows}) != len(rows) or any(not r["participant"].strip() for r in rows):
        raise ValueError("Each included participant needs a unique, nonempty key.")
    ordered = []
    for field, edges in (("recent_index", recent), ("overnight_index", overnight)):
        idx = np.array([int(r[field]) - 1 for r in rows])
        if sorted(idx.tolist()) != list(range(len(edges))):
            raise ValueError(f"{field} must map every matrix exactly once, using 1-based indices.")
        ordered.append(edges[idx])
    a, b = ordered
    norms = np.linalg.norm(a, axis=1) * np.linalg.norm(b, axis=1)
    if np.any(norms == 0):
        raise ValueError("Cosine distance is undefined for a zero edge vector.")
    distance = 1 - np.sum(a*b, axis=1)/norms
    sif = np.array([float(r["sif_overnight"]) for r in rows])
    groups = np.array([r["group"].strip().lower() for r in rows])
    if set(groups) != {"stress", "control"} or not np.isfinite(sif).all() or np.any(np.abs(sif) > 1):
        raise ValueError("Expected stress/control groups and overnight SIF in [-1, 1].")
    result = {}
    for group in ("stress", "control"):
        select = groups == group
        if select.sum() < 3 or np.ptp(sif[select]) == 0 or np.ptp(distance[select]) == 0:
            raise ValueError(f"Correlation requires three observations and variation in {group}.")
        correlation = stats.pearsonr(distance[select], sif[select])
        result[group] = dict(n=int(select.sum()), r=float(correlation.statistic),
                             p=float(correlation.pvalue))
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--recent", required=True, help="Recent NoThink matrices.mat")
    parser.add_argument("--overnight", required=True, help="Overnight NoThink matrices.mat")
    parser.add_argument("--mapping", required=True, help="Verified participant-to-matrix CSV")
    args = parser.parse_args()
    print(json.dumps(analyze(args.recent, args.overnight, args.mapping), indent=2, allow_nan=False))
