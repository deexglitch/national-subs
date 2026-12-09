# IO500

## Versions

- IO500 `io500-isc26_v2`, no source changes
- GCC 14.2.1, Open MPI 5.0.6
- Flags: `-O3 -march=znver5`

## Build

```bash
hpc bench build io500 --stack os-gcc14-ompi5-openblas
```

This runs the release's `prepare.sh` with our compiler and MPI. The `hpc` scripts are in our uploaded repo.

## How we ran it

The release `io500.sh` was run as a normal shell script on compute1 with our ini:

```bash
./io500.sh config-scc26.ini
```

Changes:

- `io500.sh`: `io500_mpirun="mpirun"`, `io500_mpiargs="-np 8 --map-by core --bind-to core"`
- `config-scc26.ini`: `datadir = /mnt/io500`, `resultdir`, and `drop-caches-cmd` extended to also drop caches on the other nodes

8 MPI ranks on compute1, writing over NFS to the head node.

## Storage

- Drives: 2 x 300 GB 10K SAS HDD per node, hardware RAID 0 (one 557.8 GB drive, `sda`)
- Partitioning (head node):
  - `sda1` 600 MB vfat `/boot/efi`
  - `sda2` 1 GB xfs `/boot`
  - `sda3` 556.2 GB LVM: `root` 70 GB xfs `/`, `swap` 31.4 GB, `home` 454.8 GB xfs `/home`
- On-disk filesystem: XFS (`/home` on the head node)
- Shared filesystem: NFSv4.2, exported from the head node
- Export (head node): `/home 10.77.0.0/16(rw,async,no_subtree_check,no_root_squash)`
- Mount (compute1): `headnode:/home/teamlead/hpc-work/io500-noac` on `/mnt/io500`, options `rw,noatime,sync,noac,vers=4.2,rsize=1048576,wsize=1048576,hard,proto=tcp,nconnect=8,timeo=600,retrans=2,sec=sys`
- No SSDs, no tmpfs or ramdisk

## Result

`io500-compute1-2026.12.08-20.01.26.tgz`

| Phase | Result |
|---|---|
| ior-easy write / read | 0.893 / 0.313 GiB/s |
| ior-hard write / read | 0.678 / 0.140 GiB/s |
| mdtest-easy write / stat / delete | 14.14 / 14.05 / 14.96 kIOPS |
| mdtest-hard write / stat / read / delete | 11.89 / 14.60 / 8.77 / 10.08 kIOPS |
| find | 58.11 kIOPS |
| Bandwidth | 0.403 GiB/s |
| IOPS | 15.06 kIOPS |
| **Score** | **2.464** |

## Note on nodes

All ranks run on one client node because runs with ranks on several NFS clients gave IOR errors in ior-hard and were marked invalid. The organisers confirmed on site that one client node writing to storage on another node counts as two nodes.

## Files

- `io500-compute1-2026.12.08-20.01.26.tgz`: results file
- `stdout.txt`: output of the run
- `config-scc26.ini`, `io500.sh`, `drop-caches-all.sh`: what we ran