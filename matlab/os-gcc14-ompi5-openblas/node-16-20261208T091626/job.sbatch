#!/bin/bash
#SBATCH --job-name=matlab-os-gcc14-ompi5-openblas
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=16
#SBATCH --time=04:00:00
#SBATCH --partition=workers
#SBATCH --output=/home/deploy/hpc-work/results/matlab/os-gcc14-ompi5-openblas/node-16-20261208T091626/slurm-%j.out
#SBATCH --exclusive
#SBATCH --hint=nomultithread
set -uo pipefail
export HPC_ROOT=/opt/hpc
export HPC_WORK=/home/deploy/hpc-work
eval "$(/opt/hpc/repo/bin/hpc env --stack os-gcc14-ompi5-openblas)"
export HPC_BENCH=matlab HPC_BENCH_DIR=/opt/hpc/repo/benchmarks/matlab
export HPC_BUILD_DIR=/home/deploy/hpc-work/build/matlab/os-gcc14-ompi5-openblas
export HPC_INSTALL_DIR=/home/deploy/hpc-work/build/matlab/os-gcc14-ompi5-openblas/install
export HPC_ARG_SCRIPT_DIR=/home/deploy/matlab-heavy
export HPC_ARG_FUNCTION=heavy_bench
export HPC_ARG_ARGS='64, 2000'
export HPC_RUN_DIR=/home/deploy/hpc-work/results/matlab/os-gcc14-ompi5-openblas/node-16-20261208T091626
export HPC_PRESET=node-16
export HPC_NODES=1
export HPC_NTASKS_PER_NODE=1
export HPC_CPUS_PER_TASK=16
cd "$HPC_RUN_DIR"
/opt/hpc/repo/bin/hpc hw snapshot > sys-before.json 2>/dev/null
hpc_t0=$(date +%s.%N)
bash /opt/hpc/repo/benchmarks/matlab/run.sh > stdout.txt 2> stderr.txt
echo $? > run.status
date +%s.%N | awk -v t0="$hpc_t0" '{printf "%.3f\n", $1 - t0}' > run.seconds
/opt/hpc/repo/bin/hpc hw snapshot > sys-after.json 2>/dev/null
bash /opt/hpc/repo/benchmarks/matlab/validate.sh > validation.txt 2>&1
echo $? > validation.status
/opt/hpc/repo/bin/hpc bench finalize /home/deploy/hpc-work/results/matlab/os-gcc14-ompi5-openblas/node-16-20261208T091626
