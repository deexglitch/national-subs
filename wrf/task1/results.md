results using the best of the 2 runs for each node count where speedup is relative to the 1-node run at 868.3s.

| Nodes | Ranks | Decomposition (`nproc_x` x `nproc_y`) | Wall-clock (s) | Mean s/step | Speedup | Efficiency |
|---|---|---|---|---|---|---|
| 1 | 16 | 4 x 4 | 868.3 | 1.399 | 1.0 | 100% |
| 2 | 32 | 4 x 8 | 499.8| 0.796 | 1.74| 87% |
| 3 | 48 | 6 x 8 | 515.4 | 0.825 | 1.68| 56% |

Below is a tuned table for 3 nodes, best of each pair.

| Setting (3 nodes) | Decomposition | Wall-clock, both runs (s) | Best (s) | Speedup vs 1 node |
|---|---|---|---|---|---|
| default (untuned) | 6 x 8 | 515.4, 525.7 | 515.4 | 1.68 |
| NPROC 6 x 8 | 6 x 8 | 497.5, 492.5 | 492.5 | 1.76 |
| NPROC 8 x 6 | 8 x 6 | 595.0, 486.7 | 486.7 | 1.78 |
| NPROC 4 x 12 | 4 x 12 | 507.8, 458.2 | 458.2 | 1.89 |
| I/O quilting 1,3 | 5 x 9 | 425.0, 394.3 | 394.3 | 2.20 (73%) |

Quilting uses 3 of the 48 ranks for output, so 45 ranks do the weather (5 x 9).