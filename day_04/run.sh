#!/bin/bash

set -e

DOCKER_IMAGE="ghcr.io/dlang-dockerized/dmd@sha256:230ba91838564c6704d3db50766a46377ba014174d5c545d64e628ced1eb092b"
FILE="${1:-input.txt}"

docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" dmd -run main.d "/app/$FILE"
# docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" bash -c "dmd -run fifthglyph.d < /app/$FILE"
