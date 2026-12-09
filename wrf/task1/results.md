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