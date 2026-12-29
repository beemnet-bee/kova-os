#!/usr/bin/env bash
# Kova OS - format the C++ sources (or check that they are formatted).
#
#   scripts/format.sh          apply clang-format in place
#   scripts/format.sh --check  fail if any file would change
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# A user-space toolchain may provide clang-format in its Python environment.
if ! command -v clang-format >/dev/null 2>&1; then
  ENV_FILE="${KOVA_TOOLCHAIN_DIR:-/tmp/kova-toolchain}/env.sh"
  # shellcheck disable=SC1090
  [ -f "$ENV_FILE" ] && source "$ENV_FILE"
fi
if ! command -v clang-format >/dev/null 2>&1; then
  echo "error: clang-format not found (CI installs it; locally: pip install clang-format)" >&2
  exit 1
fi

mapfile -t FILES < <(find desktop tests -type f \( -name '*.cpp' -o -name '*.h' \) -not -path '*/build/*')
if [ "${1:-}" = "--check" ]; then
  FAILED=0
  for file in "${FILES[@]}"; do
    if ! diff -q <(clang-format "$file") "$file" >/dev/null; then
      echo "needs formatting: $file"
      FAILED=1
    fi
  done
  exit "$FAILED"
fi

clang-format -i "${FILES[@]}"
echo "Formatted ${#FILES[@]} files"
