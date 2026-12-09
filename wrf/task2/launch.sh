#!/bin/bash
# LAUNCH for run_benchmark.sh: the whole MPI line, without wrf.exe
exec mpirun -np "$KZN_RANKS" --map-by ppr:16:node:PE=1 --bind-to core \
     --mca btl_tcp_if_include 10.77.0.0/24 -x PATH -x LD_LIBRARY_PATH -x OMP_NUM_THREADS \
     "$HOME/hpc-work/kzn/rankwrap.sh" "$@"
