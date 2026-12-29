#!/bin/bash

#SBATCH --job-name=mpi-benchmark
#SBATCH --partition=compute
#SBATCH --nodes=1
#SBATCH --ntasks=2
#SBATCH --cpus-per-task=1
#SBATCH --mem=256M
#SBATCH --time=00:05:00
#SBATCH --output=mpi-benchmark-%j.out

set -euo pipefail

cd "$SLURM_SUBMIT_DIR"

mkdir -p build

mpicc -O2 workloads/mpi/pi_benchmark.c \
    -o build/pi_benchmark -lm

echo "Job ID: $SLURM_JOB_ID"
echo "Allocated tasks: $SLURM_NTASKS"

mpirun -np "$SLURM_NTASKS" ./build/pi_benchmark

