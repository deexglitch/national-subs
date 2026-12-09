## Versions

| Software | Verision | Flags |
| :--- | :---: | ---: |
| **OpenMPI**: | 5.0.6 | ./configure --prefix=$PREFIX --with-slurm CFLAGS/CXXFLAGS/FCFLAGS="$HPC_OPT_FLAGS" |
| **GCC**: | 14. | none, rpm package |
| **CMake**: | 3.31.8 | none |
| **HDF5**: | 1.14.6 | --enable-shared --enable-hl --enable-fortran --disable-tests --with-zlib --enable-build-mode=production --enable-parallel CC=mpicc FC=mpifort |
| **H5hut**: | 2.0.0rc7 | --with-hdf5=<hdf5 prefix> --enable-parallel --enable-large-indices --enable-shared --enable-static CC=mpicc CXX=mpicxx CFLAGS="$HPC_OPT_FLAGS -fPIC" |
| **PETSc**: | 3.22.2 | --with-cc=mpicc --with-cxx=mpicxx --with-fc=0 --with-debugging=0 --with-shared-libraries=1 --with-x=0 --with-blaslapack-lib=$HPC_LAPACK_LIBS COPTFLAGS/CXXOPTFLAGS="$HPC_OPT_FLAGS", PETSC_ARCH=arch-hpc |
| **OpenBLAS**: | 0.3.29-1.el9 | none, rpm package |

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
> The primary `32 cores (8x4x1)` entry below is the complete, submittable **601-cycle** `CFI.inp` run (`2092.391` s). Additional 10-cycle and 30-cycle runs are included for scaling reference.

| MPI Processes | Cycles | Initialization (s) | Moments Gathering (s) | Field Calculation (s) | Particle Mover (s) | Writing (s) | Total Runtime (s) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 32 cores (8x4x1) | 601 cycles (full) | 0.401893 | 1469.5200 | 34.399000 | 172.70300 | 406.28000 | 2092.391 |
| 32 cores (8x4x1) | 30 cycles (smoke) | 0.403451 | 56.1753 | 1.508610 | 7.92429 | 17.34690 | 92.418 |
| 32 cores (8x4x1) | 10 cycles (smoke) | 0.413381 | 17.3847 | 0.463757 | 2.46612 | 5.21039 | 35.046 |

## Output Logs

The Output Logs for the 3 most recent runs are viewable in their .txts
