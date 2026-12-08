#!/bin/bash

set -euo pipefail

FILE="${1:-input.txt}"

if ! docker image inspect "futhark" > /dev/null 2>&1; then
    echo "Building futhark docker image..."
    docker build -t futhark .
fi

# I pull in a sort library because oh my god I'm not writing this from scratch
# docker run --rm -v "$(pwd):/app" -w /app futhark pkg add github.com/diku-dk/segmented
# Same with this for expand...
# docker run --rm -v "$(pwd):/app" -w /app futhark pkg add github.com/diku-dk/sorts
docker run --rm -v "$(pwd):/app" -w /app futhark pkg sync

# The python script here converts a text file into binary such that
# futhark can read it.
# docker run --rm -v "$(pwd):/app" -w /app futhark fmt solution.fut
docker run --rm -v "$(pwd):/app" -w /app futhark c solution.fut
cat "$FILE" | python txt2fut.py | ./solution
[[ -f "./solution" ]] && rm ./solution
[[ -f "./solution.c" ]] && rm ./solution.c
