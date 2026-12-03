#!/bin/bash

set -e

DOCKER_IMAGE="docker.io/ceylon/ceylon@sha256:90447b40ad6a7638adbcb82e16898ffcffd080945d99826ba3fb71938a0c5926"
FILE="${1:-input.txt}"

docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" \
    sh -c "ceylon compile --out=/tmp/modules app && \
    ceylon run --cwd=/tmp --rep=/tmp/modules --run app::run app/1.0.0 /app/$FILE"
