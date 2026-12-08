#!/bin/bash
#SBATCH --job-name=specfem3d-os-gcc14-ompi5-specfem
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=4
#SBATCH --cpus-per-task=1
#SBATCH --time=00:30:00
#SBATCH --partition=compute
#SBATCH --output=/home/teamlead/hpc-work/results/specfem3d/os-gcc14-ompi5-specfem/smoke-20261207T182453/slurm-%j.out
#SBATCH --exclusive
#SBATCH --hint=nomultithread
set -uo pipefail
export HPC_ROOT=/opt/hpc
export HPC_WORK=/home/teamlead/hpc-work
eval "$(/opt/hpc/repo/bin/hpc env --stack os-gcc14-ompi5-specfem)"
export HPC_BENCH=specfem3d HPC_BENCH_DIR=/opt/hpc/repo/benchmarks/specfem3d
export HPC_BUILD_DIR=/home/teamlead/hpc-work/build/specfem3d/os-gcc14-ompi5-specfem
export HPC_INSTALL_DIR=/home/teamlead/hpc-work/build/specfem3d/os-gcc14-ompi5-specfem/install
export HPC_ARG_MODE=baseline
export HPC_ARG_NPROC_XI=2
export HPC_ARG_NPROC_ETA=2
export HPC_ARG_NSTEP=200
export HPC_ARG_SMOKE_NEX=48x32
export HPC_RUN_DIR=/home/teamlead/hpc-work/results/specfem3d/os-gcc14-ompi5-specfem/smoke-20261207T182453
export HPC_PRESET=smoke
export HPC_NODES=1
export HPC_NTASKS_PER_NODE=4
export HPC_CPUS_PER_TASK=1
cd "$HPC_RUN_DIR"
/opt/hpc/repo/bin/hpc hw snapshot > sys-before.json 2>/dev/null
hpc_t0=$(date +%s.%N)
bash /opt/hpc/repo/benchmarks/specfem3d/run.sh > stdout.txt 2> stderr.txt
echo $? > run.status
date +%s.%N | awk -v t0="$hpc_t0" '{printf "%.3f\n", $1 - t0}' > run.seconds
/opt/hpc/repo/bin/hpc hw snapshot > sys-after.json 2>/dev/null
bash /opt/hpc/repo/benchmarks/specfem3d/validate.sh > validation.txt 2>&1
echo $? > validation.status
/opt/hpc/repo/bin/hpc verify-links --stack os-gcc14-ompi5-specfem --install-dir "$HPC_INSTALL_DIR" --out linkcheck.json > linkcheck.txt 2>&1
echo $? > linkcheck.status
/opt/hpc/repo/bin/hpc bench finalize /home/teamlead/hpc-work/results/specfem3d/os-gcc14-ompi5-specfem/smoke-20261207T182453
