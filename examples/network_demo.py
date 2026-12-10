"""Exercise the network CLI with synthetic matrices and deliberately reordered participants."""
import csv
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

import numpy as np
from scipy.io import savemat


def main():
    count = 10
    matrices = np.zeros((43, 43, count))
    rotated = np.zeros_like(matrices)
    angles = np.linspace(0.1, 1.4, count)
    for i, angle in enumerate(angles):
        matrices[0, 1, i] = matrices[1, 0, i] = 1
        rotated[0, 1, i] = rotated[1, 0, i] = np.cos(angle)
        rotated[0, 2, i] = rotated[2, 0, i] = np.sin(angle)
    with TemporaryDirectory() as temp:
        folder = Path(temp)
        recent, overnight, mapping = (folder / f for f in ("recent.mat", "overnight.mat", "mapping.csv"))
        savemat(recent, {"roi_stats_matrix": matrices})
        savemat(overnight, {"roi_stats_matrix": rotated[:, :, ::-1]})
        with mapping.open("w", newline="", encoding="utf-8") as stream:
            writer = csv.writer(stream)
            writer.writerow(["participant", "group", "recent_index", "overnight_index", "sif_overnight"])
            for i in reversed(range(count)):
                group = "stress" if i < 5 else "control"
                sign = -1 if group == "stress" else 1
                writer.writerow([f"demo-{i}", group, i + 1, count - i, sign*(1 - np.cos(angles[i]))])
        cli = Path(__file__).resolve().parents[1] / "analysis" / "network_change.py"
        output = subprocess.check_output([sys.executable, str(cli), "--recent", str(recent),
                                          "--overnight", str(overnight), "--mapping", str(mapping)], text=True)
        result = json.loads(output)
        for group, expected in (("stress", -1), ("control", 1)):
            if result[group]["n"] != 5 or not np.isclose(result[group]["r"], expected):
                raise RuntimeError(f"Synthetic check failed for {group}.")
        print("Synthetic alignment and correlation check passed (stress r = -1, control r = +1).")


if __name__ == "__main__":
    main()
