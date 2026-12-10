#!/bin/bash

set -euo pipefail

FILE="${1:-input.txt}"

if ! docker image inspect "jlang" > /dev/null 2>&1; then
    echo "Building jlang docker image..."
    docker build -t jlang .
fi


docker run --rm -v "$(pwd):/app" -w /app jlang solution.ijs "$FILE"

