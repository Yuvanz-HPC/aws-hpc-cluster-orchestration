#!/bin/bash

#SBATCH --job-name=hello-hpc
#SBATCH --partition=compute
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=128M
#SBATCH --time=00:02:00
#SBATCH --output=hello-hpc-%j.out

echo "===== HPC JOB STARTED ====="

echo "Job ID: $SLURM_JOB_ID"
echo "Node: $(hostname)"
echo "CPU allocation: $SLURM_CPUS_PER_TASK"
echo "Start time: $(date)"

sleep 10

echo "End time: $(date)"
echo "===== HPC JOB COMPLETED ====="
