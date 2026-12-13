#!/usr/bin/env bash
# Build every listing and (optionally) run each once.
# Mirrors the shell loop suggested in the book's Appendix B.
#
# Usage:
#   scripts/build_all.sh              # build + run all listings
#   scripts/build_all.sh --build-only # build only
#   BUILD_DIR=out scripts/build_all.sh
#   BUILD_TYPE=Debug scripts/build_all.sh

set -euo pipefail

cd "$(dirname "$0")/.."

BUILD_DIR="${BUILD_DIR:-build}"
BUILD_TYPE="${BUILD_TYPE:-Release}"
RUN=1
if [[ "${1:-}" == "--build-only" ]]; then
    RUN=0
fi

cmake -S . -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE="$BUILD_TYPE"
cmake --build "$BUILD_DIR" --parallel

if [[ "$RUN" -eq 0 ]]; then
    exit 0
fi

echo
echo "== Running listings =="
shopt -s nullglob
for exe in "$BUILD_DIR"/bin/*; do
    [[ -x "$exe" && -f "$exe" ]] || continue
    echo "----- $(basename "$exe") -----"
    "$exe" || echo "(exit $?)"
    echo
done
