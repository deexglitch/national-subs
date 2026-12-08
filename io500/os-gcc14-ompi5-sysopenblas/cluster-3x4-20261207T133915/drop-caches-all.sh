#!/bin/bash
for h in $(scontrol show hostnames "compute[1-2],headnode"); do
    ssh -o BatchMode=yes "$h" 'sync; sudo -n bash -c "echo 3 > /proc/sys/vm/drop_caches"' &
done
wait
