#!/bin/bash

set -euo pipefail

DOCKER_IMAGE="ghcr.io/gleam-lang/gleam@sha256:e125c71f3195b5683b9553209a82de30c40d9f179510c4789d99dff13a45a56e" # v1.19.2
FILE="${1:-input.txt}"

# Only needed to add dependencies.
# docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" gleam add gleam_stdlib
# docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" gleam add argv

# Technically only required for first run.
docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" gleam deps download
docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" gleam format
docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" gleam run -- "/app/$FILE"
