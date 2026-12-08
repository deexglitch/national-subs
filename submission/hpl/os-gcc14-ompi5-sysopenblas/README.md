# HPL

## Versions

- Benchmark: HPL 2.3
- Compiler: GCC 14.2.1 (Red Hat 14.2.1-13)
- MPI: Open MPI 5.0.6 (`/opt/hpc/sw/openmpi/5.0.6/gcc14-znver5`)
- Maths library: system OpenBLAS (`/lib64/libopenblas.so.0`, `libopenblaso.so.0`). TODO: version (`rpm -q openblas`)
- Optimisation flags: `-O3 -march=znver5 -mtune=znver5`

## Commands 
### Please note we used our scripts for this which abstracts away most of the gory details. A clone of the repo has been uploaded as well.
Build:

```bash
hpc bench build hpl --stack os-gcc14-ompi5-sysopenblas --trust-first-use
```

Run:

```bash
hpc bench run hpl --stack os-gcc14-ompi5-sysopenblas --preset cluster-48x1 --wait
```

The Slurm job script for the run is `job.sbatch` (3 nodes, 16 MPI ranks per node, 1 thread per rank). It calls:

```bash
bash /opt/hpc/repo/benchmarks/hpl/run.sh > stdout.txt 2> stderr.txt
```

## Best valid run

Job 10: 2564.1 Gflops, N=40000, NB=192, P=6, Q=8, residual check PASSED.

## Files

- `job.sbatch`: job script
- `HPL.dat`: input file
- `HPL.out`: output file
- `xhpl`: executable
