#!/usr/bin/env bash
# List, build and run a single listing.
#
# Usage:
#   scripts/run.sh                                  # list available listings
#   scripts/run.sh ch01_001_perceptron              # build + run that target
#   scripts/run.sh listings/ch01/001_perceptron.c   # path form, also accepted
#
# Env:
#   BUILD_DIR=build         # CMake build directory
#   BUILD_TYPE=Release      # Release | Debug | RelWithDebInfo

set -euo pipefail
cd "$(dirname "$0")/.."

BUILD_DIR="${BUILD_DIR:-build}"
BUILD_TYPE="${BUILD_TYPE:-Release}"

name_of() {
    # listings/ch01/001_perceptron.c -> ch01_001_perceptron
    local rel="${1#listings/}"
    rel="${rel%.c}"
    printf '%s' "${rel//\//_}"
}

SOURCES=()
while IFS= read -r src; do
    SOURCES+=("$src")
done < <(find listings -type f -name '*.c' | LC_ALL=C sort)

if [[ ${#SOURCES[@]} -eq 0 ]]; then
    echo "No listings found under listings/" >&2
    exit 1
fi

if [[ $# -eq 0 ]]; then
    echo "Available listings (${#SOURCES[@]}):"
    for src in "${SOURCES[@]}"; do
        printf "  %-40s  %s\n" "$(name_of "$src")" "$src"
    done
    echo
    echo "Run one with:  scripts/run.sh <name>"
    exit 0
fi

ARG="$1"
if [[ "$ARG" == listings/*.c || "$ARG" == listings/*/*.c ]]; then
    ARG="$(name_of "$ARG")"
fi

MATCH=""
for src in "${SOURCES[@]}"; do
    if [[ "$(name_of "$src")" == "$ARG" ]]; then
        MATCH="$src"
        break
    fi
done
if [[ -z "$MATCH" ]]; then
    echo "Unknown listing: $ARG" >&2
    echo "Run scripts/run.sh with no arguments to see what is available." >&2
    exit 2
fi

cmake -S . -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE="$BUILD_TYPE" >/dev/null
cmake --build "$BUILD_DIR" --target "$ARG" --parallel

HEADER="---------- $ARG ----------"
echo
echo "$HEADER"
"$BUILD_DIR/bin/$ARG"
printf '%*s\n' "${#HEADER}" '' | tr ' ' '-'
