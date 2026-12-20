import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent

RUNS = [
    ("baseline_20ns", 50),
    ("target_10ns", 100),
    ("target_5ns", 200),
    ("opt_reset_5ns", 200),
    ("opt_pd_5ns", 200),
    ("opt_reset_5p5ns", 181.82),
    ("final_5p5ns", 181.82),
]

KEYS = {
    "Cells": "design__instance__count__stdcell",
    "Area (um2)": "design__instance__area__stdcell",
    "Setup slack (ns)": "timing__setup__ws",
    "Hold slack (ns)": "timing__hold__ws",
    "Setup TNS (ns)": "timing__setup__tns",
    "Setup violations": "timing__setup_vio__count",
    "Hold violations": "timing__hold_vio__count",
    "Power (mW)": "power__total",
    "Wirelength (um)": "route__wirelength",
    "DRC errors": "route__drc_errors",
    "LVS errors": "design__lvs_error__count",
    "Slew violations": "design__max_slew_violation__count",
}

rows = []

for run, freq in RUNS:

    paths = [
        ROOT / "reports" / run / "metrics.json",
        ROOT / "runs" / run / "final" / "metrics.json",
    ]

    path = next((p for p in paths if p.exists()), None)

    if path is None:
        print(f"Skipping missing run: {run}")
        continue

    metrics = json.loads(path.read_text())

    row = {
        "Run": run,
        "Frequency (MHz)": freq
    }

    for label, key in KEYS.items():

        value = metrics.get(key)

        if value is None:
            row[label] = "N/A"
            continue

        if label == "Power (mW)":
            value *= 1000

        row[label] = round(value, 4)

    rows.append(row)

    print("\n" + "=" * 45)

    for key, value in row.items():
        print(f"{key:25}: {value}")

if rows:
    with open(ROOT / "ppa_comparison.csv", "w", newline="") as f:

        writer = csv.DictWriter(
            f,
            fieldnames=list(rows[0].keys())
        )

        writer.writeheader()
        writer.writerows(rows)

    print("\nSaved ppa_comparison.csv")
