#!/bin/bash
#SBATCH --job-name=hpcg-os-gcc14-ompi5-sysopenblas
#SBATCH --nodes=3
#SBATCH --ntasks-per-node=16
#SBATCH --cpus-per-task=1
#SBATCH --time=01:30:00
#SBATCH --partition=compute
#SBATCH --output=/home/teamlead/hpc-work/results/hpcg/os-gcc14-ompi5-sysopenblas/official-48x1-20261207T120130/slurm-%j.out
#SBATCH --exclusive
#SBATCH --hint=nomultithread
set -uo pipefail
export HPC_ROOT=/opt/hpc
export HPC_WORK=/home/teamlead/hpc-work
eval "$(/opt/hpc/repo/bin/hpc env --stack os-gcc14-ompi5-sysopenblas)"
export HPC_BENCH=hpcg HPC_BENCH_DIR=/opt/hpc/repo/benchmarks/hpcg
export HPC_BUILD_DIR=/home/teamlead/hpc-work/build/hpcg/os-gcc14-ompi5-sysopenblas
export HPC_INSTALL_DIR=/home/teamlead/hpc-work/build/hpcg/os-gcc14-ompi5-sysopenblas/install
export HPC_ARG_NX=144
export HPC_ARG_NY=144
export HPC_ARG_NZ=144
export HPC_ARG_TIME=1800
export HPC_ARG_VARIANT=mpi
export HPC_RUN_DIR=/home/teamlead/hpc-work/results/hpcg/os-gcc14-ompi5-sysopenblas/official-48x1-20261207T120130
export HPC_PRESET=official-48x1
export HPC_NODES=3
export HPC_NTASKS_PER_NODE=16
export HPC_CPUS_PER_TASK=1
cd "$HPC_RUN_DIR"
/opt/hpc/repo/bin/hpc hw snapshot > sys-before.json 2>/dev/null
hpc_t0=$(date +%s.%N)
bash /opt/hpc/repo/benchmarks/hpcg/run.sh > stdout.txt 2> stderr.txt
echo $? > run.status
date +%s.%N | awk -v t0="$hpc_t0" '{printf "%.3f\n", $1 - t0}' > run.seconds
/opt/hpc/repo/bin/hpc hw snapshot > sys-after.json 2>/dev/null
bash /opt/hpc/repo/benchmarks/hpcg/validate.sh > validation.txt 2>&1
echo $? > validation.status
/opt/hpc/repo/bin/hpc verify-links --stack os-gcc14-ompi5-sysopenblas --install-dir "$HPC_INSTALL_DIR" --out linkcheck.json > linkcheck.txt 2>&1
echo $? > linkcheck.status
/opt/hpc/repo/bin/hpc bench finalize /home/teamlead/hpc-work/results/hpcg/os-gcc14-ompi5-sysopenblas/official-48x1-20261207T120130
