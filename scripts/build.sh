#!/usr/bin/env bash
# Kova OS — configure and build a CMake preset (default: dev).
#
# Uses the toolchain from scripts/bootstrap-toolchain.sh when the system does
# not already provide CMake and Qt 6. Extra arguments are passed to the build.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# Always load the user-space toolchain environment when it exists: it puts
# CMake on the PATH and points CMAKE_PREFIX_PATH at the installed Qt, even on
# machines (such as CI runners) that also have a system CMake.
ENV_FILE="${KOVA_TOOLCHAIN_DIR:-/tmp/kova-toolchain}/env.sh"
# shellcheck source=/dev/null
if [ -f "$ENV_FILE" ]; then
  source "$ENV_FILE"
fi
if ! command -v cmake >/dev/null 2>&1; then
  echo "error: CMake not found. Run scripts/bootstrap-toolchain.sh first," >&2
  echo "       or install cmake, ninja and Qt 6 development packages." >&2
  exit 1
fi

PRESET="${1:-dev}"
if [ $# -gt 0 ]; then shift; fi

# A user-space toolchain may need to point CMake at its private libraries.
INITIAL_CACHE_ARGS=()
if [ -n "${KOVA_TOOLCHAIN_DIR:-}" ] && [ -f "${KOVA_TOOLCHAIN_DIR}/initial-cache.cmake" ]; then
  INITIAL_CACHE_ARGS=(-C "${KOVA_TOOLCHAIN_DIR}/initial-cache.cmake")
fi

cmake --preset "$PRESET" "${INITIAL_CACHE_ARGS[@]}"
cmake --build --preset "$PRESET" "$@"
