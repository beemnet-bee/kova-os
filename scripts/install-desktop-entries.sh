#!/usr/bin/env bash
# Install the Kova application desktop entries into the user's applications
# directory, pointing at the freshly built binaries. Used in development so
# the launcher discovers the real Kova applications.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

BIN_DIR="${1:-build/dev/bin}"
APPS_DIR="$HOME/.local/share/applications"
mkdir -p "$APPS_DIR"

for app in settings files terminal systemmonitor store welcome; do
  if [ ! -x "$BIN_DIR/kova-$app" ]; then
    echo "error: $BIN_DIR/kova-$app is not built" >&2
    exit 1
  fi
  sed "s|^Exec=kova-$app|Exec=$(cd "$(dirname "$BIN_DIR")" && pwd)/$(basename "$BIN_DIR")/kova-$app|" \
      "apps/data/org.kovaos.$app.desktop" > "$APPS_DIR/org.kovaos.$app.desktop"
  echo "installed $APPS_DIR/org.kovaos.$app.desktop"
done
