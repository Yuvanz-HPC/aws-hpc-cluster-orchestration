
import argparse
import subprocess
import re
import csv
import statistics
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
RESULTS = ROOT / "benchmarks" / "results"
BINARY = BUILD / "pi_benchmark"

parser = argparse.ArgumentParser()
parser.add_argument("--environment", default="wsl")
parser.add_argument("--processes", nargs="+", type=int,
                    default=[1, 2, 4])
parser.add_argument("--runs", type=int, default=5)
args = parser.parse_args()

if args.runs < 1 or min(args.processes) < 1:
    parser.error("Runs and process counts must be positive")

if 1 not in args.processes:
    parser.error("Include one process for the speedup baseline")

BUILD.mkdir(exist_ok=True)
RESULTS.mkdir(parents=True, exist_ok=True)

subprocess.run([
    "mpicc", "-O3",
    str(ROOT / "workloads/mpi/pi_benchmark.c"),
    "-o", str(BINARY), "-lm"
], check=True)

raw_results = []
summary = []

for processes in sorted(set(args.processes)):
    times = []

    for run in range(1, args.runs + 1):
        output = subprocess.check_output([
            "mpirun",
            "--use-hwthread-cpus",
            "-np", str(processes),
            str(BINARY)
        ], text=True, timeout=120)

        elapsed = float(re.search(
            r"Execution time:\s+([\d.]+)", output
        ).group(1))

        error = float(re.search(
            r"Absolute error:\s+(\S+)", output
        ).group(1))

        times.append(elapsed)

        raw_results.append({
            "environment": args.environment,
            "processes": processes,
            "run": run,
            "execution_time": elapsed,
            "absolute_error": error
        })

        print(
            f"Processes: {processes} | "
            f"Run: {run} | Time: {elapsed:.6f}s"
        )

    summary.append({
        "environment": args.environment,
        "processes": processes,
        "average_time": statistics.mean(times),
        "minimum_time": min(times),
        "maximum_time": max(times),
        "std_dev": statistics.pstdev(times)
    })

baseline = summary[0]["average_time"]

for row in summary:
    speedup = baseline / row["average_time"]

    row["speedup"] = round(speedup, 4)
    row["efficiency_percent"] = round(
        speedup / row["processes"] * 100, 2
    )

for name, data in [
    ("mpi_raw_results", raw_results),
    ("mpi_summary", summary)
]:
    path = RESULTS / f"{args.environment}_{name}.csv"

    with path.open("w", newline="") as file:
        writer = csv.DictWriter(
            file, fieldnames=data[0].keys()
        )
        writer.writeheader()
        writer.writerows(data)

    print(f"Saved: {path}")

print("\nBenchmark completed successfully!")
