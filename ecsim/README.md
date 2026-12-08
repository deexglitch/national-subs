## Versions

- **OpenMPI**: 5.0.6
- **GCC**: 14
- **CMake**: 3.31.8
- **HDF5**: 1.14.6
- **H5hut**: 2.0.0rc7
- **PETSc**: 3.22.2
- **OpenBLAS**: 0.3.29-1.el9

## Results

### Run 1: `two_stream`

| MPI Processes | Initialization (s) | Moments Gathering (s) | Field Calculation (s) | Particle Mover (s) | Writing (s) | Total Runtime (s) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| 1 core (1x1x1) | 0.236073 | 394.766 | 4.62159 | 30.4736 | 122.062 | 552.914 |
| 32 cores (32x1x1) | 0.282540 | 47.433 | 40.50850 | 2.33007 | 75.700 | 167.992 |

### Run 2: `DoubleGEM`

| MPI Processes | Initialization (s) | Moments Gathering (s) | Field Calculation (s) | Particle Mover (s) | Writing (s) | Total Runtime (s) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| 4 cores (2x2x1) | 0.550339 | 1210.580 | 60.0205 | 102.5120 | 678.2750 | 2116.200 |
| 8 cores (4x2x1) | 0.302825 | 624.630 | 52.4120 | 77.7330 | 139.6270 | 898.142 |
| 16 cores (4x4x1) | 0.153148 | 320.423 | 34.7717 | 40.0041 | 72.4727 | 471.221 |
| 32 cores (8x4x1) | 0.354479 | 151.127 | 17.0569 | 13.2731 | 41.7392 | 227.429 |

### Run 3: `CFI`

> [!Note] 
> The CFI Run provided is a smoke test of the CFI simulation with 10 cycles.
> 
> Unfortunately the actual run took too long as a 40min run appeared to be at cycle 30 of 601

| MPI Processes | Initialization (s) | Moments Gathering (s) | Field Calculation (s) | Particle Mover (s) | Writing (s) | Total Runtime (s) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| 32 cores (8x4x1) | 0.413381 | 17.3847 | 0.463757 | 2.46612 | 5.21039 | 35.046 |


## Output Logs

Output Logs for all the runs are viewable in their .txts
