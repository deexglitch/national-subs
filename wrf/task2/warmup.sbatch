#!/bin/bash
#SBATCH --job-name=kzn-warmup
#SBATCH --exclusive
#SBATCH --ntasks-per-node=16
#SBATCH --time=02:00:00
#SBATCH --output=%x-%j.out
set -eu
PACK=$HOME/hpc-work/scc-wrf-kzn2022
export WRF_DIR=$HOME/hpc-work/build/wrf-conus12km/os-gcc14-ompi5-wrf/install/dmpar
export PYTHON=/opt/hpc/cache/venv/wrf/bin/python
export KZN_RANKS=$(( SLURM_NNODES * 16 ))
export OMP_NUM_THREADS=1
export LAUNCH=$HOME/hpc-work/kzn/launch.sh
export RUN_DIR=$HOME/hpc-work/kzn/run_${MODE:-warmup}_${SLURM_NNODES}n_${SLURM_JOB_ID}
[ -n "${NAMELIST:-}" ] && export NAMELIST
eval "$(/opt/hpc/repo/bin/hpc env --stack os-gcc14-ompi5-wrf)"
echo "nodes: $SLURM_JOB_NODELIST  ranks: $KZN_RANKS  run dir: $RUN_DIR"
cd "$PACK"
./run_benchmark.sh "${MODE:-warmup}"
