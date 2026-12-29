#!/usr/bin/env bash
# Kova OS — run the test suite for the development preset.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# shellcheck source=/dev/null
if ! command -v ctest >/dev/null 2>&1; then
  ENV_FILE="${KOVA_TOOLCHAIN_DIR:-/tmp/kova-toolchain}/env.sh"
  # shellcheck source=/dev/null
  if [ -f "$ENV_FILE" ]; then source "$ENV_FILE"; else
    echo "error: ctest not found. Run scripts/bootstrap-toolchain.sh first." >&2; exit 1
  fi
fi

PRESET="${1:-dev}"
if [ ! -f "build/$PRESET/CMakeCache.txt" ]; then
  PRESET="dev"
fi
ctest --preset "$PRESET" --output-on-failure
