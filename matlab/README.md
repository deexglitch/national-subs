# MATLAB

## Versions

- **Matlab:** R2026b
- **Operating System:** Rocky 9.9
- **Scheduler:** slurm 25.11.6

## Method

A baseline test with the unmodified source code was scheduled using slurm on one node to figure out the base throughput. After, a secondary parallel slurm job was submitted with the modified source code as a benchmark and its results are compared to the baseline.

## Results

### Baseline

|Run Number| Satellite Count | Elapsed Time (s) | Throughput (satellites/s) |
| :--- | :--- | :---: | :---: |
| 1 | 1e5 | 112.366 | 890.0 |
| 2 | 1e5 | 112.812	| 886.4 |
| 3 | 1e5 | 112.731 | 887.1 | 

### Parallel Runs

| Run Number |  Workers | Satellite Count | Elapsed Time (s) | Throughput (satellites/s) | Speedup vs. Baseline |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 1 | 16 processes (`workers`) | 1e5 | 1.605 | 62292.3 | 70.0x |
| 2 | 16 processes (`workers`) | 1e5 | 1.667 | 59975.3 | 67.4x |
| 3 | 16 threads (`workers`) | 1e5 | 4.609 | 21696.1 | 24.4x |


## Evidence & Bonus Visualization

You can view all the logs and results of the runs under [./results](./results).
