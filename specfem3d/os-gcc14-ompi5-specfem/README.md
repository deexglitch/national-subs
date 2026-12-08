# SPECFEM3D Cartesian

## Results

| Stage | Run | Decomposition | Solver time |
|---|---|---|---|
| Baseline (7700 steps) | Slurm job 21, `baseline-48-20261207T183603` | 48 ranks, `NPROC_XI` 8 x `NPROC_ETA` 6 | 434.82 s |
| Heavy (6000 steps, refined mesh) | Slurm job 22, `heavy-48-20261207T190259` | 48 ranks, `NPROC_XI` 8 x `NPROC_ETA` 6 | 1269.38 s |

Both runs used all 3 nodes (headnode, compute1, compute2), 16 MPI ranks per node, one rank per physical core.
Heavy run: `Maximum suggested time step` reported by the database generator is 3.59999994E-03 (the organisers' expected value is about 3.6e-3).

## Versions

- Benchmark: SPECFEM3D Cartesian v4.1.1, built from source (`https://github.com/SPECFEM/specfem3d.git`, tag `v4.1.1`), source not modified
- Compilers: GCC 14.2.1 (`gfortran`, `gcc`)
- MPI: Open MPI 5.0.6, built from source with GCC 14
- HDF5: 1.14.2, built from source with the Open MPI wrappers and `--enable-parallel` (SPECFEM3D v4.1.1 does not work with HDF5 1.14.3 or newer)
- Compiler flags: Fortran `-O3 -march=znver5 -mtune=znver5 -fallow-argument-mismatch`, C `-O3 -march=znver5 -mtune=znver5`
- Operating system: Rocky Linux 9.9, scheduler Slurm

No prebuilt binary was used. We built the three executables on the cluster during the competition.

## Build process

### Please note we used our scripts for this which abstracts away most of the gory details. A clone of the repo has been uploaded as well.

Build the software stack (GCC 14, Open MPI 5.0.6, parallel HDF5 1.14.2):

```bash
hpc sw build --stack os-gcc14-ompi5-specfem --trust-first-use
```

Build SPECFEM3D:

```bash
hpc bench build specfem3d --stack os-gcc14-ompi5-specfem --trust-first-use
```

The build script is `build/build.sh`. It runs:

```bash
git clone --branch v4.1.1 --recurse-submodules https://github.com/SPECFEM/specfem3d.git
cd specfem3d
./configure FC=gfortran CC=gcc MPIFC=mpifort \
    --with-mpi MPI_INC=<Open MPI prefix>/include \
    --with-hdf5 HDF5_INC=<HDF5 prefix>/include \
    HDF5_LIBS="-L<HDF5 prefix>/lib -Wl,-rpath,<HDF5 prefix>/lib" \
    FCFLAGS="-O3 -march=znver5 -mtune=znver5 -fallow-argument-mismatch" \
    CFLAGS="-O3 -march=znver5 -mtune=znver5"
make -j xmeshfem3D
make -j xgenerate_databases
make -j xspecfem3D
```

The exact `configure` line and its results are in `build/config.log`.

## Decomposition parameters

Same in both runs:

| File | Key | Organisers' value | Our value |
|---|---|---|---|
| `DATA/Par_file` | `NPROC` | 32 | 48 |
| `DATA/meshfem3D_files/Mesh_Par_file` | `NPROC_XI` | 4 | 8 |
| `DATA/meshfem3D_files/Mesh_Par_file` | `NPROC_ETA` | 8 | 6 |

We also tested 6 x 8 for the baseline (solver time 440.67 s). 8 x 6 was faster, so we used it for both submitted runs.

Baseline: nothing else was changed (`NSTEP` 7700, `DT` 0.0055).

Heavy run: only the edits listed in the organisers' README were made:

| File | Key | Baseline | Heavy |
|---|---|---|---|
| `Par_file` | `NSTEP` | 7700 | 6000 |
| `Par_file` | `DT` | 0.0055 | 0.00275 |
| `Par_file` | `MOVIE_SURFACE` | `.true.` | `.false.` |
| `Par_file` | `CREATE_SHAKEMAP` | `.true.` | `.false.` |
| `Mesh_Par_file` | `NEX_XI` | 144 | 288 |
| `Mesh_Par_file` | `NEX_ETA` | 96 | 192 |
| `Mesh_Par_file` | 5 region lines under `NREGIONS` | `1 144 1 96 ...` | `1 288 1 192 ...` |

`CMTSOLUTION`, `STATIONS`, `interfaces.dat` and the `flat*.dat` files were not edited.
The `Par_file` and `Mesh_Par_file` used for each run are in `baseline/` and `heavy/`.

## Run commands

```bash
hpc bench run specfem3d --stack os-gcc14-ompi5-specfem --preset baseline-48 --arg NPROC_XI=8 --arg NPROC_ETA=6
hpc bench run specfem3d --stack os-gcc14-ompi5-specfem --preset heavy-48 --arg NPROC_XI=8 --arg NPROC_ETA=6
```

Each command submits `job.sbatch` to Slurm (3 nodes, 16 tasks per node, 1 core per task, exclusive). The job runs these commands in the run directory:

```bash
mkdir -p OUTPUT_FILES DATABASES_MPI
mpirun -np 48 --map-by ppr:16:node:PE=1 --bind-to core ./bin/xmeshfem3D
mpirun -np 48 --map-by ppr:16:node:PE=1 --bind-to core ./bin/xgenerate_databases
mpirun -np 48 --map-by ppr:16:node:PE=1 --bind-to core ./bin/xspecfem3D
```

## Visualisation

Made with ParaView 6.2.1 (precompiled macOS release) on a team laptop, from `OUTPUT_FILES/movie_surface.xmf` and `movie_surface.h5` of a baseline run, read with the XDMF Reader.

- Wavefield: vertical velocity `uz` shown as colour on the flat surface (no warping). Opacity follows the amplitude, so the map stays visible where the ground is not moving.
- Base map: `orkney_map_clean.png` placed on the organisers' extent (EPSG:32735: W 429731, E 528929, S 6982352, N 7082200).
- Stations, epicentre and 10 km distance rings around the epicentre are marked on the map.
- Animation: all 77 movie frames (0 to 39.7 s of simulated time), exported from ParaView and encoded to H.264 `.mp4`.

Coordinates used (converted from latitude and longitude in `DATA/STATIONS` and `DATA/CMTSOLUTION` to UTM zone 35S, EPSG:32735):

| Name | X (UTM 35S Easting) | Y (UTM 35S Northing) |
|---|---|---|
| ORKN | 472215 | 7015749 |
| KLER | 466222 | 7030133 |
| STIL | 485097 | 7031277 |
| POTC | 508952 | 7045681 |
| VILJ | 495041 | 7008026 |
| EPICENTRE (GCMT centroid) | 479134 | 7032376 |

## Files

- `README.md`: this file
- `build/build.sh`: build script
- `build/config.log`: `configure` log of the build
- `baseline-48-20261207T183603/`: submitted baseline run. `OUTPUT_FILES/` holds `seismograms.h5` and `output_*.txt`, `DATA/` holds the `Par_file` and `Mesh_Par_file` used, `bin/` holds the three executables, `job.sbatch` is the job script
- `heavy-48-20261207T190259/`: submitted heavy run, same layout
- `baseline-48-20261207T182634/`: earlier baseline run with a 6 x 8 decomposition (440.67 s), kept for comparison, not the submitted result
- `smoke-20261207T182453/`: short test run on a coarse mesh, not a competition result
- `visualisation/orkney_video.mp4`: animation
- `visualisation/orkney.pvsm`: ParaView state file of the scenee
