
import subprocess
import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]


@pytest.fixture(scope="module")
def mpi_binary(tmp_path_factory):
    build = tmp_path_factory.mktemp("mpi")
    binary = build / "pi_benchmark"

    subprocess.run([
        "mpicc", "-O3",
        str(ROOT / "workloads/mpi/pi_benchmark.c"),
        "-o", str(binary), "-lm"
    ], check=True)

    return binary


@pytest.mark.parametrize("processes", [1, 2])
def test_mpi_benchmark(mpi_binary, processes):
    output = subprocess.check_output([
        "mpirun",
        "--oversubscribe",
        "-np", str(processes),
        str(mpi_binary)
    ], text=True, timeout=120)

    assert f"Processes: {processes}\n" in output
    assert "Iterations: 100000000" in output

    pi = float(re.search(
        r"Estimated PI:\s+([\d.]+)", output
    ).group(1))

    error = float(re.search(
        r"Absolute error:\s+(\S+)", output
    ).group(1))

    elapsed = float(re.search(
        r"Execution time:\s+([\d.]+)", output
    ).group(1))

    assert abs(pi - 3.141592653589793) < 1e-8
    assert 0 <= error < 1e-8
    assert elapsed > 0
