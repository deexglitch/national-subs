# IO500

## Versions

- Benchmark: IO500 `io500-isc26_v2` (release tag, no source modifications). Bundled IOR 4.1.0+dev, mdtest and pfind built by the release's `prepare.sh`.
- Compiler: GCC 14.2.1 (Red Hat 14.2.1-13)
- MPI: Open MPI 5.0.6 (`/opt/hpc/sw/openmpi/5.0.6/gcc14-znver5`)
- Maths library: not used by IO500 (the stack name `sysopenblas` is only the stack we ran under)
- Optimisation flags: `-O3 -march=znver5 -mtune=znver5` (stack default; IO500 is disk-bound, so they make no difference)
- Config: `config-scc26.ini`, organiser copy with only the `EDIT ME` fields changed (see below)

## Commands
### Please note we used our scripts for this which abstracts away most of the gory details. A clone of the repo has been uploaded as well.
Build:

```bash
hpc bench build io500 --stack os-gcc14-ompi5-sysopenblas
```

Run:

```bash
hpc bench run io500 --stack os-gcc14-ompi5-sysopenblas --preset cluster-3x4 --wait
hpc bench run io500 --stack os-gcc14-ompi5-sysopenblas --preset smoke --wait
```

The Slurm job script for each run is `job.sbatch`. `cluster-3x4` is 3 nodes, 4 MPI ranks per node (12 ranks), 1 thread per rank, `--exclusive`. `smoke` is 2 nodes, 2 ranks per node (4 ranks). Both call:

```bash
bash /opt/hpc/repo/benchmarks/io500/run.sh > stdout.txt 2> stderr.txt
```

`run.sh` copies the release's `io500.sh` and `config-scc26.ini` into the run directory and changes only what the rules allow:

- `io500.sh`: `io500_mpirun="mpirun"` and `io500_mpiargs` (`-np 12 --map-by ppr:4:node:PE=1 --bind-to core` for cluster-3x4, `-np 4 --map-by ppr:2:node:PE=1 --bind-to core` for smoke)
- `config-scc26.ini`: `datadir` and `resultdir`. The `drop-caches-cmd` was **extended**: the organisers' command stays first, then `drop-caches-all.sh` repeats the cache drop on every node of the job.
- `config-changes.diff` in the run directory shows the diff against the organisers' ini.

## Storage under test

- Target: NFSv4.2 export of `/home` from the head node (`10.77.0.1:/home`), mounted on the compute nodes. Clients read and write over the network, so the traffic crosses the network.
- Data directory: `/home/teamlead/hpc-work/io500-data`
- Mount options: `rw,noatime,vers=4.2,rsize=1048576,wsize=1048576,hard,proto=tcp,nconnect=8,timeo=600,retrans=2,sec=sys`
- Server export options: `rw,async,no_root_squash,no_subtree_check` (32 NFS server threads)
- Size: 455 GB, 452 GB free at the start of each run
- Disks: every node has 2 x 300 GB 10K SAS HDD behind an HPE MR408i-o RAID controller (4 GB cache). Planned layout: one RAID0 virtual drive per node (256 KiB strip, write-back, read-ahead), OS and data on XFS. TODO: confirm against the installed machines (`lsblk`, `xfs_info /home`, controller settings) before submitting the storage documentation.
- No SSDs or NVMe. No tmpfs or ramdisk was used.

## Best valid run

| | Job 14 `smoke` | Job 15 `cluster-3x4` |
|---|---|---|
| Nodes x ranks | 2 x 2 = 4 | 3 x 4 = 12 |
| ior-easy-write / read | 0.459 / 0.276 GiB/s | 0.363 / 0.240 GiB/s |
| ior-hard-write / read | 0.390 / 0.156 GiB/s (read) | 0.067 / 0.080 GiB/s (read) |
| mdtest-easy write / stat / delete | 41.4 / 111.7 / 54.9 kIOPS | 104.6 / 121.7 / 77.1 kIOPS |
| mdtest-hard write / stat / read / delete | 22.1 / 108.8 / 18.6 / 27.4 kIOPS | 37.2 / 68.0 / 12.9 / 21.8 kIOPS |
| find | 48.2 kIOPS | 29.3 kIOPS |
| Bandwidth / IOPS | 0.296 GiB/s / 44.3 kIOPS | 0.147 GiB/s / 46.2 kIOPS |
| **Score** | **3.624** | **2.607** |
| IOR errors reported | 437,584 | 9,992 |
| Wall time | 952 s | 4,705 s |

## Files

Each run directory (`smoke-20261207T132305/`, `cluster-3x4-20261207T133915/`) contains:

- `job.sbatch`: job script
- `config-scc26.ini` and `config-changes.diff`: ini used and its diff against the organisers' copy
- `io500.sh`: the release's script with only the MPI launcher and arguments changed
- `stdout.txt` / `stderr.txt`: raw output (`stderr.txt` is empty)
- `results/io500-compute1-<timestamp>.tgz`: the tarball `io500.sh` generates for submission (contains `result_summary.txt` and per-phase output)
- `datadir-filesystem.txt`: file system type and mount options of the target
- `result.json`: run summary (`"validation": "failed"`, `"valid": false`)
