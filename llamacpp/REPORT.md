## Key choices per Test

# Tests 1 and 2:

- Model: Q3_K_M, quantised from the official F16 with llama-quantize
- Why: fastest quantisation whose ppl score stays under 17.71 (ours=17.51)
- Build: GCC 14, Release, OpenMP
- Threads: 16, pinned to physical cores, SMT has no gain

# Test 1:

- t1-a: -ub 1024 --repack 0
- Why: 1024 token prompt in one batch measured fastest
- t1-b: defaults and flash attention
- Why: generation limited by memory speed (we only have 4/12 channels on compute, 2/12 on head)

# Test 2:

- Large batches of -b/-ub 4096 and 2048, --no-repack, -npl 128 and 30
- Why: measured fastest in our sweeps, more parallel sequences per batch raise t/s

# Test 3:

- 4 small llama-server processes per node on all 3 nodes, each on 4 cores plus their hyperthreads
- Why: image reading dominates each request and one server reads one image at a time, so many small servers beat a few big ones
- Our own queue balancer, one request per server at a time
- Why: no server sits idle while another has requests waiting
- 2 extra 8-core servers per node for the last 4 requests
- Why: 100 items on 12 servers leaves 4 leftovers, the idle cores finish them faster
- Result: 42 to 69 items/min, accuracy still above the gate