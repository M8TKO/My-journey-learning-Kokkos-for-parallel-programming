#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./rebuild.sh <target> [-- <program-args...>] [extra -D cmake flags...]
#   ./rebuild.sh -c <target> ...

if [ $# -lt 1 ]; then
  echo "Usage: ./rebuild.sh <target> [-- <program-args...>] [extra -D flags...]"
  sed -n 's/^[[:space:]]*add_executable(\([^[:space:]]\+\).*/\1/p' CMakeLists.txt | sort -u || true
  exit 1
fi

CLEAN=0
if [ "$1" = "-c" ]; then
  CLEAN=1; shift
fi

TARGET="$1"; shift || true

# Split cmake flags vs program args (after --)
declare -a CMAKE_FLAGS=()
declare -a PROG_ARGS=()
SEP_SEEN=0
for a in "$@"; do
  if [ "$a" = "--" ]; then SEP_SEEN=1; continue; fi
  if [ $SEP_SEEN -eq 0 ]; then CMAKE_FLAGS+=("$a"); else PROG_ARGS+=("$a"); fi
done

CLANGPP="/opt/homebrew/opt/llvm/bin/clang++"

[ $CLEAN -eq 1 ] && rm -rf build
cmake -S . -B build -G Ninja \
  -DCMAKE_CXX_COMPILER="$CLANGPP" \
  -DCMAKE_BUILD_TYPE=Release \
  -DKokkos_ENABLE_OPENMP=ON \
  -DKokkos_ENABLE_SERIAL=ON \
  ${#CMAKE_FLAGS[@]:+${CMAKE_FLAGS[@]}}

cmake --build build -j -- --quiet

if [ -x "./build/$TARGET" ]; then
  if [ ${#PROG_ARGS[@]} -gt 0 ]; then
    ./build/"$TARGET" "${PROG_ARGS[@]}"
  else
    ./build/"$TARGET"
  fi
else
  echo "❌ Target '$TARGET' not found. Check CMake target names."
  exit 1
fi
