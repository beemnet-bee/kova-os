#!/usr/bin/env bash
# Kova OS - render the shell in each panel state and save screenshots.
#
# Runs the shell headless (offscreen platform, software rendering) and writes
# PNG files to build/screenshots/. Development fixture data is used for the
# panel states so that the layouts can be checked with content.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PRESET="${1:-dev}"
BINARY="build/$PRESET/bin/kova-shell"
if [ ! -x "$BINARY" ]; then
  PRESET="dev"
  BINARY="build/dev/bin/kova-shell"
fi
if [ ! -x "$BINARY" ]; then
  echo "error: $BINARY not built. Run scripts/build.sh first." >&2
  exit 1
fi

ENV_FILE="${KOVA_TOOLCHAIN_DIR:-/tmp/kova-toolchain}/env.sh"
if [ ! -f "$ENV_FILE" ]; then
  ENV_FILE="/tmp/kova-toolchain/env.sh"
fi
# shellcheck disable=SC1090
[ -f "$ENV_FILE" ] && source "$ENV_FILE"

OUT="build/screenshots"
mkdir -p "$OUT"

export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-offscreen}"
export QT_QUICK_BACKEND="${QT_QUICK_BACKEND:-software}"

render() {
  local state="$1"
  shift
  echo "Rendering $state -> $OUT/$state.png"
  "$BINARY" --screenshot "$OUT/$state.png" --state "$state" "$@"
}

render desktop
render launcher --fixtures
render allapps --fixtures
render search --fixtures
render quicksettings --fixtures
render notifications --fixtures

echo "Done: $(ls "$OUT"/*.png | wc -l) screenshots in $OUT"
