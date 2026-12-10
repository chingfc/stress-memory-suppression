"""Summarize recall and suppression-induced forgetting from the behavioral workbook."""
import argparse
import json

import numpy as np
from openpyxl import load_workbook
from scipy import stats


def analyze(workbook):
    book = load_workbook(workbook, read_only=True, data_only=True)
    try:
        rows = book.active.values
        header = next(rows)
        fields = ["组别类型", "Abandon_Recent", "Abandon_Remote", "Nothink_Recent", "Nothink_Remote"]
        positions = [header.index(field) for field in fields]
        if "SCL90sum" in header:
            positions.append(header.index("SCL90sum"))
        values = np.asarray([[row[i] for i in positions] for row in rows], dtype=float)
    finally:
        book.close()
    if not np.isfinite(values[:, :5]).all():
        raise ValueError("Each participant must have a group and four finite recall values.")
    group = values[:, 0]
    if set(group) != {1, 2}:
        raise ValueError("Expected group 1 (stress) and group 2 (control).")
    baseline, suppressed = values[:, 1:3], values[:, 3:5]
    recall = values[:, 1:5]
    if np.any((recall < 0) | (recall > 1)):
        raise ValueError("Recall must be a proportion between zero and one.")
    sif = baseline - suppressed
    result = {}
    for name, code in (("stress", 1), ("control", 2)):
        take = group == code
        if take.sum() < 2:
            raise ValueError("At least two participants are required per group.")
        result[name] = {}
        for delay, j in (("recent", 0), ("overnight", 1)):
            effect = sif[take, j]
            test = stats.ttest_1samp(effect, 0)
            result[name][delay] = dict(n=int(take.sum()), baseline=float(baseline[take, j].mean()),
                                       suppressed=float(suppressed[take, j].mean()), sif=float(effect.mean()),
                                       t=float(test.statistic), df=int(test.df), p=float(test.pvalue))
    individual_means = sif.mean(axis=1)
    overall = stats.ttest_1samp(individual_means, 0)
    change = sif[:, 1] - sif[:, 0]
    interaction = stats.ttest_ind(change[group == 1], change[group == 2], equal_var=True)
    result["overall_sif"] = dict(mean=float(individual_means.mean()), t=float(overall.statistic),
                                 df=int(overall.df), p=float(overall.pvalue))
    result["group_by_delay_sif"] = dict(F=float(interaction.statistic**2), df1=1,
                                        df2=int(interaction.df), p=float(interaction.pvalue))
    if values.shape[1] == 6:
        scores = values[:, 5]
        stress = scores[(group == 1) & np.isfinite(scores)]
        control = scores[(group == 2) & np.isfinite(scores)]
        if min(len(stress), len(control)) < 2:
            raise ValueError("At least two observed SCL-90 totals are required per group.")
        welch = stats.ttest_ind(stress, control, equal_var=False)
        result["scl90_total"] = dict(n_stress=len(stress), n_control=len(control),
                                     mean_stress=float(stress.mean()), mean_control=float(control.mean()),
                                     t=float(welch.statistic), df=float(welch.df), p=float(welch.pvalue))
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("workbook", help="Participant-level behavioral workbook, first sheet")
    args = parser.parse_args()
    print(json.dumps(analyze(args.workbook), indent=2, allow_nan=False))
