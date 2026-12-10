"""Compare signed, positive and negative activation changes in a binary ROI mask."""
import argparse
import json
from pathlib import Path

import nibabel as nib
import numpy as np
from scipy import stats


def images(folder):
    found = {}
    for pattern in ("*.nii", "*.nii.gz"):
        for path in folder.glob(pattern):
            key = path.name.removesuffix(".gz").removesuffix(".nii")
            if key in found:
                raise ValueError(f"Duplicate image stem in {folder.name}.")
            found[key] = path
    if not found:
        raise ValueError(f"No NIfTI images in {folder}.")
    return found


def same_grid(a, b):
    return a.shape == b.shape and np.allclose(a.affine, b.affine, atol=1e-4, rtol=0)


def group_scores(folder, mask, inside, mode):
    overnight = images(folder / "con_0003")
    recent = images(folder / "con_0004")
    if recent.keys() != overnight.keys():
        raise ValueError("Recent and overnight images must have matching participant filenames.")
    scores = []
    mismatched = 0
    for key in sorted(overnight):
        a = nib.load(overnight[key])
        b = nib.load(recent[key])
        if mode == "world":
            a, b = nib.as_closest_canonical(a), nib.as_closest_canonical(b)
        if not same_grid(a, b) or a.shape != mask.shape:
            raise ValueError("Check contrast pairing, volume dimensions and spatial registration.")
        if not same_grid(a, mask):
            if mode == "world":
                raise ValueError("Mask and contrasts occupy different grids after reorientation.")
            mismatched += 1
        delta = a.get_fdata()[inside] - b.get_fdata()[inside]
        delta = delta[np.isfinite(delta)]
        if not delta.size:
            raise ValueError("A participant has no finite paired voxels inside the mask.")
        scores.append([delta.sum(), delta[delta > 0].sum(), delta[delta < 0].sum()])
    return np.asarray(scores), overnight.keys(), mismatched


def analyze(mask_path, stress_dir, control_dir, mode):
    mask = nib.load(mask_path)
    if mode == "world":
        mask = nib.as_closest_canonical(mask)
    data = mask.get_fdata()
    if data.ndim != 3 or not np.isin(data, [0, 1]).all() or not data.any():
        raise ValueError("Expected a nonempty 3D binary mask.")
    inside = data == 1
    stress, stress_ids, ms = group_scores(stress_dir, mask, inside, mode)
    control, control_ids, mc = group_scores(control_dir, mask, inside, mode)
    if stress_ids & control_ids or min(len(stress), len(control)) < 2:
        raise ValueError("Groups must be disjoint and contain at least two participants each.")
    result = dict(mask_mode=mode, mask_voxels=int(inside.sum()), unmatched_affines=ms + mc,
                  n_stress=len(stress), n_control=len(control))
    df = len(stress) + len(control) - 2
    for j, name in enumerate(("ARI", "positive_ARI", "negative_ARI")):
        s, c = stress[:, j], control[:, j]
        test = stats.ttest_ind(s, c, equal_var=True)
        pooled_sd = np.sqrt(((len(s) - 1)*s.var(ddof=1) + (len(c) - 1)*c.var(ddof=1)) / df)
        result[name] = dict(t=float(test.statistic), df=df, p=float(test.pvalue),
                            d=float((s.mean() - c.mean()) / pooled_sd))
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mask", type=Path, required=True)
    parser.add_argument("--stress", type=Path, required=True)
    parser.add_argument("--control", type=Path, required=True)
    parser.add_argument("--mask-mode", choices=["index", "world"], required=True,
                        help="index matches historical array indexing; world aligns NIfTI axes first")
    args = parser.parse_args()
    print(json.dumps(analyze(args.mask, args.stress, args.control, args.mask_mode),
                     indent=2, allow_nan=False))
