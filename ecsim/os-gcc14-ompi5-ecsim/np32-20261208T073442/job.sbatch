#!/bin/bash
#SBATCH --job-name=ecsim-os-gcc14-ompi5-ecsim
#SBATCH --nodes=2
#SBATCH --ntasks-per-node=16
#SBATCH --cpus-per-task=1
#SBATCH --time=02:00:00
#SBATCH --partition=workers
#SBATCH --output=/home/deploy/hpc-work/results/ecsim/os-gcc14-ompi5-ecsim/np32-20261208T073442/slurm-%j.out
#SBATCH --exclusive
#SBATCH --hint=nomultithread
set -uo pipefail
export HPC_ROOT=/opt/hpc
export HPC_WORK=/home/deploy/hpc-work
eval "$(/opt/hpc/repo/bin/hpc env --stack os-gcc14-ompi5-ecsim)"
export HPC_BENCH=ecsim HPC_BENCH_DIR=/opt/hpc/repo/benchmarks/ecsim
export HPC_BUILD_DIR=/home/deploy/hpc-work/build/ecsim/os-gcc14-ompi5-ecsim
export HPC_INSTALL_DIR=/home/deploy/hpc-work/build/ecsim/os-gcc14-ompi5-ecsim/install
export HPC_ARG_CASE=DoubleGEM
export HPC_ARG_XLEN=32
export HPC_ARG_YLEN=1
export HPC_RUN_DIR=/home/deploy/hpc-work/results/ecsim/os-gcc14-ompi5-ecsim/np32-20261208T073442
export HPC_PRESET=np32
export HPC_NODES=2
export HPC_NTASKS_PER_NODE=16
export HPC_CPUS_PER_TASK=1
cd "$HPC_RUN_DIR"
/opt/hpc/repo/bin/hpc hw snapshot > sys-before.json 2>/dev/null
hpc_t0=$(date +%s.%N)
bash /opt/hpc/repo/benchmarks/ecsim/run.sh > stdout.txt 2> stderr.txt
echo $? > run.status
date +%s.%N | awk -v t0="$hpc_t0" '{printf "%.3f\n", $1 - t0}' > run.seconds
/opt/hpc/repo/bin/hpc hw snapshot > sys-after.json 2>/dev/null
bash /opt/hpc/repo/benchmarks/ecsim/validate.sh > validation.txt 2>&1
echo $? > validation.status
/opt/hpc/repo/bin/hpc verify-links --stack os-gcc14-ompi5-ecsim --install-dir "$HPC_INSTALL_DIR" --out linkcheck.json > linkcheck.txt 2>&1
echo $? > linkcheck.status
/opt/hpc/repo/bin/hpc bench finalize /home/deploy/hpc-work/results/ecsim/os-gcc14-ompi5-ecsim/np32-20261208T073442
