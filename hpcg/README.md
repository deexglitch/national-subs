# HPCG

## Versions

- Benchmark: HPCG 3.1
- Compiler: GCC 14.2.1 (Red Hat 14.2.1-13)
- MPI: Open MPI 5.0.6 (`/opt/hpc/sw/openmpi/5.0.6/gcc14-znver5`)
- Maths library: none linked (this binary uses HPCG's reference kernels)
- Optimisation flags: `-O3 -march=znver5 -mtune=znver5`

## Commands
### Please note we used our scripts for this which abstracts away most of the gory details. A clone of the repo has been uploaded as well.

Build:

```bash
hpc bench build hpcg --stack os-gcc14-ompi5-sysopenblas --trust-first-use
```

Run:

```bash
hpc bench run hpcg --stack os-gcc14-ompi5-sysopenblas --preset official-48x1 --wait
```

The Slurm job script for the run is `job.sbatch` (3 nodes, 16 MPI ranks per node, 1 thread per rank). It calls:

```bash
bash /opt/hpc/repo/benchmarks/hpcg/run.sh > stdout.txt 2> stderr.txt
```

## Best valid run

Job 13: 35.9591 GFLOP/s, VALID, local grid 144x144x144, 1800 s requested (1851 s total).

## Files

- `job.sbatch`: job script
- `hpcg.dat`: input file
- `HPCG-Benchmark_3.1_2026-12-07_14-34-36.txt`: output file
- `xhpcg`: executable

