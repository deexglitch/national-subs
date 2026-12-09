## how our Test 3 servers and load balancer are set up

# Servers

- Node serving: hybrid (all 3 nodes working)
- Servers per node: 4 llama-server processes, 12 in total
- Threads per server: 8, pinned to 4 physical cores plus their hyperthreads
- Ports: 8081-8084 on every node
- Extra servers: 2 per node on 8 cores each (16 threads), ports 8091-8092
- Extra servers only get work when the two 4-core servers on the same cores are idle (the last 4 requests)
- Model files: gemma-3-4b-it-Q4_K_M.gguf and mmproj-model-f16.gguf, unmodified
- Flags: --metrics, --no-repack, 1 slot per server, 1024 context
- Starting: one Slurm job across 3 nodes, each server pinned with taskset, OMP_PROC_BIND=close

# Load balancer

- What: small asyncio python TCP balancer, my own script lbq.py
- Where: one process on compute1 port 8080 and URL in config.yaml points at it
- Policy: one central queue, each server gets one request at a time, the next waiting request goes to the first free server
- Rule compliance: forwards raw bytes in both directions without changing them so requests reach llama-server unchanged

Image reading dominates each request, 12 small servers handle the 32 parallel requests faster than 3 large ones by about 69 items/min against 42