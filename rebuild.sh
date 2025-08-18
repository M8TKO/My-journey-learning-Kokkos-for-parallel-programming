#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./rebuild.sh <target> [-- <program-args...>] [extra -D cmake flags...]
#   ./rebuild.sh -c <target> ...
#   ./rebuild.sh all -- 10000000 7   # run all variants (OpenMP, CUDA, Kokkos-OpenMP, Kokkos-CUDA)

if [ $# -lt 1 ]; then
  echo "Usage: ./rebuild.sh <target> [-- <program-args...>] [extra -D flags...]"
  sed -n 's/^[[:space:]]*add_executable(\([^[:space:]]\+\).*/\1/p' CMakeLists.txt | sort -u || true
  echo "Special target: all (runs OpenMP, CUDA, Kokkos-OpenMP, Kokkos-CUDA)"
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

# Where to build
BUILD_DIR=build

# -------------------------------------------------
# Function: build & run with cmake backend options
# -------------------------------------------------
build_and_run() {
  local label="$1"; shift
  local compiler="$1"; shift
  local flags=("$@")

  echo "========== $label =========="
  rm -rf "$BUILD_DIR"
  cmake -S . -B "$BUILD_DIR" -G Ninja \
    -DCMAKE_CXX_COMPILER="$compiler" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CUDA_FLAGS="--allow-unsupported-compiler -w" \
    "${flags[@]}" \
    "${CMAKE_FLAGS[@]}" >/dev/null
  cmake --build "$BUILD_DIR" -j >/dev/null
  "$BUILD_DIR/$TARGET" "${PROG_ARGS[@]}"
  echo
}

# -------------------------------------------------
# Special case: run all
# -------------------------------------------------
if [ "$TARGET" = "all" ]; then
  # Ensure all executables are built
  cmake --build build -j --target measuringTime_openmp measuringTime_cuda measuringTime_kokkos 

  echo "========== OpenMP =========="
  ./build/measuringTime_openmp "${PROG_ARGS[@]}"

  echo "========== CUDA =========="
  ./build/measuringTime_cuda "${PROG_ARGS[@]}"

  echo "========== Kokkos =========="
  ./build/measuringTime_kokkos "${PROG_ARGS[@]}"

  exit 0
fi
