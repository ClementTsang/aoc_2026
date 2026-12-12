#!/bin/bash

set -euo pipefail

DOCKER_IMAGE="leanprovercommunity/lean@sha256:500482284d5f05c21f559b81d61d1af26140f4f5a6b06aa818c2945c4b73872c"
FILE="${1:-input.txt}"

docker run --rm -v "$(pwd):/workspace" -w /workspace $DOCKER_IMAGE -c "lean --run solution.lean $FILE"