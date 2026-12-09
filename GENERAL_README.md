# General info on our submissions
## Wednesday:

## Submitting:
- WRF
- llamacpp
- matlab
## Resubmitting
- HPL (better runs, best one is under [HPL](hpl/vendor-aocc5-ompi5-aocl) )
- HPCG (also improved runs, under [HPCG](hpcg/vendor-aocc5-ompi5-hpcg))
- IO500 (Valid run under [IO500](io500/os-gcc14-ompi5-sysopenblas))


Please note that we used a custom tool to do most of our building and running. The git repo is available [here](https://github.com/ShavirV/scc-26).

Essentially, we used this setup to abstract away and automate the majority of our compiling, benchmarking, tuning, and comparing between all the benchmarks and toolchains required.

Under the hood, it maintains a set of plug and play 'stacks', which are lmod modules. We built most of these on day 1, according to the libraries required per benchmark; as well as different permutations we can try out.

For example, HPL was built and run against stacks such as:
- `gcc14, openmpi5, and dnf openblas`
- `gcc14, openmpi5, and compiled openblas`, 
- `aocc5, openmpi5, and compiled aocl`

These stacks are plug and play, meaning with our tool, its one flag to determine what stack is used to run a benchmark.

For instance, with hpl as an example again:
- `hpc bench build hpl --stack os-gcc14-ompi5-openblas --trust-first-use` (build an HPL executable using the passed in stack)
- `hpc bench run hpl --stack os-gcc14-ompi5-openblas` (run the hpl binary that was built using that stack)
- `hpc bench run hpl --stack vendor-aocc5-ompi5-aocl`
- `hpc bench run hpl --all-stacks` (for all compatible stacks, we did a couple of these overnight)

When a run happens, it's queued up as a slurm job; and thus heads straight into the queue. Once a job is run; an automation takes over; sending all relevant files into timestamped folder. 

Everything including the slurm script, stdout/stderr, files produced by the application, input files/parameters, and results from a couple validation/aggregation scripts are included in this folder for reproducibility and thorough logging.

From here, if we have large number of runs among different software stacks, we don't really want to manually go through each run and figure out which ones failed and passed. 

To make this easier, we have some automation to get these results. All benchmarks can be compared with one another, using `hpc bench compare <benchmark>`.

For instance, ran against HPL: 

``` bash
$ hpc bench compare hpl --include-invalid
## hpl: gflops (GFLOPS, higher is better)
```

| preset (args) | stack | best | median | runs | vs best |
|---|---|---:|---:|---:|---:|
| cluster-48x1 (DEPTH=1 MEM_FRACTION=0.85 N=0 NB=320) | os-gcc14-ompi5-openblas | 3861 | 3861 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.8 N=0 NB=192) | os-gcc14-ompi5-openblas | 3172 | 3171 | 3 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.8 N=0 NB=192) | vendor-aocc5-ompi5-aocl | 3160 | 3159 | 3 | 99.6% |
| cluster-48x1 (MEM_FRACTION=0.8 N=0 NB=192) | os-gcc14-ompi5-sysopenblas | 3159 | 3158 | 3 | 99.6% |
| cluster-48x1 (MEM_FRACTION=0.8 N=40000 NB=192 REPORT_BINDINGS=1) | os-gcc14-ompi5-sysopenblas | 2564 | 2564 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.80 N=0 NB=256) | os-gcc14-ompi5-openblas | 3300 | 3300 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=192) | os-gcc14-ompi5-openblas | 3013 | 3013 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=256) | os-gcc14-ompi5-openblas | 3442 | 3442 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=320) | vendor-aocc5-ompi5-aocl | 3987 | 3987 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=320) | os-gcc14-ompi5-openblas | 3750 | 3750 | 1 | 94.1% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=384) | vendor-aocc5-ompi5-aocl | 4094 | 4094 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=384) | os-gcc14-ompi5-openblas | 3892 | 3892 | 1 | 95.1% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=448) | vendor-aocc5-ompi5-aocl | 3522 | 3522 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=448) | os-gcc14-ompi5-openblas | 3102 | 3102 | 1 | 88.1% |
| cluster-48x1 (MEM_FRACTION=0.85 N=0 NB=512) | os-gcc14-ompi5-openblas | 3299 | 3299 | 1 | 100.0% |
| cluster-48x1 (MEM_FRACTION=0.88 N=0 NB=320) | os-gcc14-ompi5-openblas | 3504 | 3504 | 1 | 100.0% |
| cluster-6x8 (MEM_FRACTION=0.8 N=0 NB=192) | os-gcc14-ompi5-openblas | 2889 | 2889 | 1 | 100.0% |
| cluster-6x8 (MEM_FRACTION=0.85 N=0 NB=320) | os-gcc14-ompi5-openblas | 3578 | 3578 | 1 | 100.0% |
| cluster-6x8 (MEM_FRACTION=0.85 N=0 NB=320) | vendor-aocc5-ompi5-aocl | 649 | 649 | 1 | 18.1% |
| cluster-6x8 (MEM_FRACTION=0.85 N=0 NB=448) | os-gcc14-ompi5-openblas | 3218 | 3218 | 1 | 100.0% |
| single-node (MEM_FRACTION=0.8 N=0 NB=192) | os-gcc14-ompi5-sysopenblas | 1575 | 1574 | 3 | 100.0% |
| single-node (MEM_FRACTION=0.8 N=0 NB=192) | os-gcc14-ompi5-openblas | 1575 | 1574 | 3 | 100.0% |
| single-node (MEM_FRACTION=0.8 N=0 NB=192) | vendor-aocc5-ompi5-aocl | 1574 | 1573 | 3 | 99.9% |
| smoke (N=8000 NB=192) | os-gcc14-ompi5-openblas | 303.6 | 303.6 | 1 | 100.0% |
| smoke (N=8000 NB=192) | os-gcc14-ompi5-sysopenblas | 299.8 | 299.6 | 2 | 98.8% |
| smoke (N=8000 NB=192) | vendor-aocc5-ompi5-aocl | 298.9 | 298.8 | 2 | 98.5% |
| workers-32x1 (MEM_FRACTION=0.8 MPI_FLAGS=--host compute1:16,compute2:16 --bind-to core -x LD_LIBRARY_PATH N=0 NB=192) | vendor-aocc5-ompi5-aocl | 2892 | 2892 | 1 | 100.0% |
| workers-32x1 (MEM_FRACTION=0.8 N=0 NB=192) | os-gcc14-ompi5-sysopenblas | 3131 | 3131 | 1 | 100.0% |
| workers-32x1 (MEM_FRACTION=0.85 N=0 NB=320) | os-gcc14-ompi5-openblas | 2391 | 2391 | 1 | 100.0% |
| workers-32x1 (MEM_FRACTION=0.85 N=0 NB=448) | os-gcc14-ompi5-openblas | 3000 | 3000 | 1 | 100.0% |

- The `--include-invalid` flag is used because the scripts to decide valid from invalid runs kind of sucks to be honest :(

- Each component of the tool including adding new stacks, benchmarks, libraries/versions, and job configurations are all templates, such that modifying or adding a new one is consistent and relatively easy; as well as being treated as a separate concern, meaning if it fails, nothing else should be brought down with it  
- There are more flags and functionalities built in, but that's the overview of the general workflow we used for the majority of these benchmarks. A couple more features that are included:
- `hpc sw stacks` - List all stacks that can be built
- `hpc bench collect <benchmark> --export <filename.csv`. Export comparison table as a .csv
- `hpc bench experiment <benchmark> --preset <preset> --repeat <n>` Attempt to build and run using a certain configuration or set of configs, n times.
- Flags can be added to runs with `--arg` or `--preset` for named presets
