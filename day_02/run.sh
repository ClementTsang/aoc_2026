#!/bin/bash

FILE="${1:-input.txt}"

if ! docker image inspect "bqn" > /dev/null 2>&1; then
    echo "Building bqn docker image..."
    docker build -t bqn .
fi

docker run --rm -v "$(pwd):/app" bqn solution.bqn "$FILE"
# docker run --rm -v "$(pwd):/app" bqn unreadable.bqn "$FILE"