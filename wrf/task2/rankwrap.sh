#!/bin/bash
# runs on every rank's node: raise the stack limit, then start the real command
ulimit -s unlimited
exec "$@"
