# MATLAB

## Versions

- **Matlab:** R2026b
- **Operating System:** Rocky 9.9
- **Scheduler:** slurm 25.11.6

## Method

A baseline test with the unmodified source code was scheduled using slurm on one node to figure out the base throughput. After, a secondary parallel slurm job was submitted with the modified source code as a benchmark and its results are compared to the baseline.

The MATLAB parallel server license was used to allow parallel compute of the simulation. Matlab MJS server was used to authenticate every node for parallel compute and distribute 48 workers (16 workers per node) in order to speed up simulation.

## Results

### Baseline

Across a single node (head node)

|Run Number| Satellite Count | Elapsed Time (s) | Throughput (satellites/s) |
| :--- | :--- | :---: | :---: |
| 1 | 1e5 | 112.731 | 887.1 | 
| 2 | 1e5 | 112.812	| 886.4 |
| 3 | 1e5 | 112.366 | 890.0 |
| 4 | 1e5 | 112.366 | 890.0 |


### Parallel Runs

Across the whole cluster

| Run Number |  Workers | Satellite Count | Elapsed Time (s) | Throughput (satellites/s) | Speedup vs. Baseline |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 1 | 16 threads (`workers`) | 1e5 | 4.609 | 21696.1 | 24.4x |
| 2 | 16 processes (`workers`) | 1e5 | 1.667 | 59975.3 | 67.4x |
| 3 | 16 processes (`workers`) | 1e5 | 1.605 | 62292.3 | 70.0x |
| 4 | **48** threads (`workers`) | 1e5 | 0.876 | 114209.6 | 128.3x |

> [!Note]
> First 3 use 16 workers across one node while the **48 worker** runs across all nodes.

## Bonus Marks Satisfaction

* Each run includes visualization images of the simulation satisfying the bonus mark for visualization
* At least one run had 48 workers that used matlab parallel compute satisfying another bonus mark for parallel distributed computing

## Evidence

* You can view all the logs and results of the runs under [./results](./results).
* You can also view all the modified source code under [./source](./source)

