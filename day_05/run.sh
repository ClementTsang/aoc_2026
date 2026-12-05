#!/bin/bash

set -e

DOCKER_IMAGE="eiffel/eiffel@sha256:c10e555b9bd33151c8669af52bf8604266f7afdeb0cfc2905a09a0a03671182e"
FILE="${1:-input.txt}"

docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" sh -c "ec -project_path /tmp -finalize -stop -c_compile solution.e && /tmp/EIFGENs/solution/F_code/solution /app/$FILE"
