#!/bin/bash

DOCKER_IMAGE="docker.io/dyalog/dyalog@sha256:d9c0dda7c53b3505b726a41709d5136ddcf15a441fdf572e2c439c69602ceb32"
FILE="${1:-input.txt}"

# Latter part is needed otherwise it'll swallow all the outputs and then clear it :/
docker run --rm --entrypoint dyalogscript -v "$(pwd)":/app "$DOCKER_IMAGE" /app/solution.apls "/app/$FILE" | tr '\r' '\n'

# Ensure it returns the same results:
# docker run --rm --entrypoint dyalogscript -v "$(pwd)":/app "$DOCKER_IMAGE" /app/unreadable.apls "/app/$FILE" | tr '\r' '\n'
