
import argparse
from pathlib import Path

import pandas as pd
import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "benchmarks/results"
PLOTS = ROOT / "benchmarks/plots"

parser = argparse.ArgumentParser()
parser.add_argument("--environment", default="wsl")
args = parser.parse_args()

PLOTS.mkdir(parents=True, exist_ok=True)

df = pd.read_csv(
    RESULTS / f"{args.environment}_mpi_summary.csv"
).sort_values("processes")

plt.style.use("ggplot")

metrics = [
    ("average_time", "Execution Time", "Seconds"),
    ("speedup", "Parallel Speedup", "Speedup (x)"),
    ("efficiency_percent", "Parallel Efficiency", "Efficiency (%)")
]

for metric, title, ylabel in metrics:
    fig, ax = plt.subplots(figsize=(9, 5))

    ax.plot(
        df["processes"],
        df[metric],
        marker="o",
        linewidth=2,
        label="Measured"
    )

    if metric == "speedup":
        ax.plot(
            df["processes"],
            df["processes"],
            linestyle="--",
            label="Ideal speedup"
        )

    if metric == "average_time":
        ax.errorbar(
            df["processes"],
            df[metric],
            yerr=df["std_dev"],
            fmt="none",
            capsize=5
        )

    ax.set_title(f"MPI {title} - {args.environment.upper()}")
    ax.set_xlabel("MPI Processes")
    ax.set_ylabel(ylabel)
    ax.set_xticks(df["processes"])
    ax.set_ylim(bottom=0)
    ax.legend()

    fig.tight_layout()

    output = PLOTS / f"{args.environment}_{metric}.png"

    fig.savefig(output, dpi=200)
    plt.close(fig)

    print(f"Generated: {output}")

print("All performance graphs generated successfully.")
