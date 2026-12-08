#!/bin/bash
#SBATCH --job-name=hpl-os-gcc14-ompi5-sysopenblas
#SBATCH --nodes=3
#SBATCH --ntasks-per-node=16
#SBATCH --cpus-per-task=1
#SBATCH --time=04:00:00
#SBATCH --partition=compute
#SBATCH --output=/home/teamlead/hpc-work/results/hpl/os-gcc14-ompi5-sysopenblas/cluster-48x1-20261207T113844/slurm-%j.out
#SBATCH --exclusive
#SBATCH --hint=nomultithread
set -uo pipefail
export HPC_ROOT=/opt/hpc
export HPC_WORK=/home/teamlead/hpc-work
eval "$(/opt/hpc/repo/bin/hpc env --stack os-gcc14-ompi5-sysopenblas)"
export HPC_BENCH=hpl HPC_BENCH_DIR=/opt/hpc/repo/benchmarks/hpl
export HPC_BUILD_DIR=/home/teamlead/hpc-work/build/hpl/os-gcc14-ompi5-sysopenblas
export HPC_INSTALL_DIR=/home/teamlead/hpc-work/build/hpl/os-gcc14-ompi5-sysopenblas/install
export HPC_ARG_N=40000
export HPC_ARG_NB=192
export HPC_ARG_MEM_FRACTION=0.8
export HPC_ARG_REPORT_BINDINGS=1
export HPC_RUN_DIR=/home/teamlead/hpc-work/results/hpl/os-gcc14-ompi5-sysopenblas/cluster-48x1-20261207T113844
export HPC_PRESET=cluster-48x1
export HPC_NODES=3
export HPC_NTASKS_PER_NODE=16
export HPC_CPUS_PER_TASK=1
cd "$HPC_RUN_DIR"
/opt/hpc/repo/bin/hpc hw snapshot > sys-before.json 2>/dev/null
hpc_t0=$(date +%s.%N)
bash /opt/hpc/repo/benchmarks/hpl/run.sh > stdout.txt 2> stderr.txt
echo $? > run.status
date +%s.%N | awk -v t0="$hpc_t0" '{printf "%.3f\n", $1 - t0}' > run.seconds
/opt/hpc/repo/bin/hpc hw snapshot > sys-after.json 2>/dev/null
bash /opt/hpc/repo/benchmarks/hpl/validate.sh > validation.txt 2>&1
echo $? > validation.status
/opt/hpc/repo/bin/hpc verify-links --stack os-gcc14-ompi5-sysopenblas --install-dir "$HPC_INSTALL_DIR" --out linkcheck.json > linkcheck.txt 2>&1
echo $? > linkcheck.status
/opt/hpc/repo/bin/hpc bench finalize /home/teamlead/hpc-work/results/hpl/os-gcc14-ompi5-sysopenblas/cluster-48x1-20261207T113844
