#!/bin/bash

set -euo pipefail

DOCKER_IMAGE="hhvm/hhvm@sha256:54683d5ca43b8bb3ca5ffd52cb5814e7dfad8ab5bb3eef9e7f9293aa1e728536" # 2023.02.17
FILE="${1:-input.txt}"

docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" hackfmt -i solution.hack
docker run --rm -v "$(pwd)":/app -w /app "$DOCKER_IMAGE" hhvm solution.hack "/app/$FILE"
