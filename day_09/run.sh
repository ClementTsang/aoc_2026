#!/bin/bash

set -euo pipefail

DOCKER_IMAGE="dgellow/idris2@sha256:ba7639db0a551a49df204bd3e7e6904e2055cd1018810d13f849f68027fa152a" # v0.8.0
FILE="${1:-input.txt}"

docker run --rm -v "$(pwd)":/app -w /app --entrypoint sh "$DOCKER_IMAGE" -c "idris2 Solution.idr -o solution && ./build/exec/solution /app/$FILE"
