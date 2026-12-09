# WRF technical documentation

## Versions
WRF v4.7.1 (GNU, dmpar), GCC 14 (gfortran), Open MPI 5.0.6, HDF5 1.14.6, NetCDF-C 4.9.3, NetCDF-Fortran 4.6.2. Rocky Linux 9.9, Slurm, 3 nodes with 16 cores each (AMD EPYC 9135), one MPI rank per physical core.

## How to reproduce the build
I ran `configure` with option 34 (GNU, dmpar) and nesting 1, then `compile em_real` with `-j 16`. Flags were `-O2 -ftree-vectorize -funroll-loops`. I reused libraries that were already built on the cluster and built WRF through Slurm with my team's `hpc` scripts, which are in the repo.

## Hiccups
- Our repo's `validate.sh` rejected namelist changes that are allowed, because its filter missed a space after the `diff` marker. I fixed that line.
- The first stack also needed OpenBLAS, which was not built, so I made a smaller WRF-only stack.

## What I changed for speed
I/O quilting with 3 I/O ranks was the biggest gain on 3 nodes (515 s down to 394 s). Writing output took about 107 s of a 518 s run. Patch layouts (6x8, 8x6, 4x12) changed the time a little and varied between repeats. For Task 2 my warm-ups took 431.5 s on 2 nodes and 309.9 s on 3 nodes, so the full run used 3 nodes with a 6 x 8 layout: 2724.2 s, `RESULT: PASS`.

## What did not work
Adding the `-march=znver5` flag did not change the `diffwrf` numbers. The third node (the head node) gave no speedup over two nodes (515 s against 500 s). I have not tested why, so a possible cause (the head node, the network or memory bandwidth) is a guess.

## Scaling (Task 1)
Results use the best of the 2 runs for each node count. Speedup is relative to the 1-node run at 868.3 s.
Best run: 3_node_quilting_5x9_a_BEST (394.3 s, I/O quilting, 45 compute ranks in a 5 x 9 layout and 3 I/O ranks)

| Nodes | Ranks | Decomposition (`nproc_x` x `nproc_y`) | Wall-clock (s) | Mean s/step | Speedup | Efficiency |
|---|---|---|---|---|---|---|
| 1 | 16 | 4 x 4 | 868.3 | 1.399 | 1.00 | 100% |
| 2 | 32 | 4 x 8 | 499.8 | 0.796 | 1.74 | 87% |
| 3 | 48 | 6 x 8 | 515.4 | 0.825 | 1.68 | 56% |

Below is a tuned table for 3 nodes, using the best of each pair of runs. Speedup is still relative to the untuned 1-node run, because I did not tune the 1-node and 2-node cases.

| Setting (3 nodes) | Decomposition | Wall-clock, both runs (s) | Best (s) | Speedup vs 1 node | Efficiency |
|---|---|---|---|---|---|
| default (untuned) | 6 x 8 | 515.4, 525.7 | 515.4 | 1.68 | 56% |
| `NPROC` 6 x 8 | 6 x 8 | 497.5, 492.5 | 492.5 | 1.76 | 59% |
| `NPROC` 8 x 6 | 8 x 6 | 595.0, 486.7 | 486.7 | 1.78 | 59% |
| `NPROC` 4 x 12 | 4 x 12 | 507.8, 458.2 | 458.2 | 1.89 | 63% |
| I/O quilting 1,3 | 5 x 9 | 425.0, 394.3 | 394.3 | 2.20 | 73% |

Quilting uses 3 of the 48 ranks for output, so 45 ranks do the weather (5 x 9).

![Speedup against the number of nodes](assets/speedup.png)

Scaling is below ideal. The only cause I measured is I/O: writing output was about a fifth of the 3-node run, and quilting removed much of it.

## Correctness
My `diffwrf` standard deviations are about 2 to 2.5 times the README table (for example PH 3.46 against 1.40). They are the same against the Intel reference, and repeat runs gave identical output. NCAR used WRF 4.4 and I used 4.7.1, which may explain it, but I have not proven that.


## What is in the archive
Build record, build check, `task1/` (run folders, `results.md`, ParaView animation), `task2/` (run files, `wrf.exe` and its checksum, images, `.pvsm`, `wrf2vtk.py` command).