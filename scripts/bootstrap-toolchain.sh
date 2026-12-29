#!/usr/bin/env bash
# Kova OS — development toolchain bootstrap.
#
# Provides CMake, Ninja and Qt 6 without requiring root, for environments where
# the distribution packages cannot be installed (containers, shared machines).
# On a normal developer workstation prefer the distribution packages instead:
#
#   Fedora:  sudo dnf install cmake ninja-build gcc-c++ qt6-qtbase-devel \
#                        qt6-qtdeclarative-devel qt6-qtshadertools-devel
#
# Everything is installed under $KOVA_TOOLCHAIN_DIR (default: /tmp/kova-toolchain)
# and the script is idempotent: re-running it only installs what is missing.
# After it finishes, source the generated environment file:
#
#   source "${KOVA_TOOLCHAIN_DIR:-/tmp/kova-toolchain}/env.sh"
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

set -euo pipefail

PREFIX="${KOVA_TOOLCHAIN_DIR:-/tmp/kova-toolchain}"
QT_VERSION="${KOVA_QT_VERSION:-6.8.3}"
QT_ARCH="linux_gcc_64"
QT_MODULES="${KOVA_QT_MODULES:-qtshadertools}"
PYTHON="${KOVA_PYTHON:-python3}"

log()  { printf '\033[1;34m[bootstrap]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[bootstrap]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[bootstrap]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<EOF
Usage: $0 [--prefix DIR] [--qt VERSION]

Environment:
  KOVA_TOOLCHAIN_DIR   installation prefix (default: /tmp/kova-toolchain)
  KOVA_QT_VERSION      Qt version to install (default: ${QT_VERSION})
  KOVA_QT_MODULES      extra aqt modules (default: qtshadertools)
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --prefix) PREFIX="$2"; shift 2 ;;
    --qt)     QT_VERSION="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage; die "unknown argument: $1" ;;
  esac
done

# ---------------------------------------------------------------------------
# 1. Decide whether a system toolchain can be used as-is.
# ---------------------------------------------------------------------------
if [ "${KOVA_FORCE_USER_TOOLCHAIN:-0}" != "1" ] && command -v cmake >/dev/null 2>&1 \
   && [ -f /usr/lib64/cmake/Qt6/Qt6Config.cmake -o -f /usr/lib/cmake/Qt6/Qt6Config.cmake ]; then
  log "Found CMake $(cmake --version | head -1 | awk '{print $3}') and a system Qt 6; nothing to install."
  log "Add the Qt bin directory to CMAKE_PREFIX_PATH if CMake cannot find it."
  exit 0
fi

QT_DIR="$PREFIX/Qt/$QT_VERSION/gcc_64"
VENV_DIR="$PREFIX/venv"
SYSROOT_DIR="$PREFIX/sysroot"

mkdir -p "$PREFIX"

# ---------------------------------------------------------------------------
# 2. Python environment with CMake, Ninja and the Qt installer.
# ---------------------------------------------------------------------------
if [ ! -x "$VENV_DIR/bin/cmake" ] || [ ! -x "$VENV_DIR/bin/ninja" ]; then
  log "Creating Python environment in $VENV_DIR"
  [ -d "$VENV_DIR" ] || "$PYTHON" -m venv "$VENV_DIR"
  "$VENV_DIR/bin/pip" install --quiet --upgrade pip
  # CMake 3.x: Qt 6.8's CMake files predate CMake 4 and are validated on 3.x.
  "$VENV_DIR/bin/pip" install --quiet "cmake>=3.21,<4.0" "ninja>=1.10" "aqtinstall>=3.1" "clang-format>=18"
else
  log "Using existing Python environment in $VENV_DIR"
fi
CMAKE_BIN="$VENV_DIR/bin/cmake"
NINJA_BIN="$VENV_DIR/bin/ninja"
AQT_BIN="$VENV_DIR/bin/aqt"
log "CMake $("$CMAKE_BIN" --version | head -1 | awk '{print $3}'), Ninja $("$NINJA_BIN" --version)"

# ---------------------------------------------------------------------------
# 3. Qt 6 (official binary packages, installed into the prefix).
# ---------------------------------------------------------------------------
if [ ! -f "$QT_DIR/lib/cmake/Qt6/Qt6Config.cmake" ]; then
  log "Installing Qt $QT_VERSION ($QT_ARCH, modules: $QT_MODULES) into $PREFIX/Qt"
  "$AQT_BIN" install-qt linux desktop "$QT_VERSION" "$QT_ARCH" \
      --outputdir "$PREFIX/Qt" --modules $QT_MODULES
else
  log "Qt $QT_VERSION already present in $QT_DIR"
fi
[ -f "$QT_DIR/lib/cmake/Qt6/Qt6Config.cmake" ] || die "Qt installation incomplete: $QT_DIR"

# ---------------------------------------------------------------------------
# 4. Runtime libraries that the Qt platform plugins expect from the system.
#    The official Qt binaries are built against a generic Linux stack; a
#    minimal container may lack some X11/EGL libraries. When the user cannot
#    install packages, fetch them with apt-get download (no root needed) and
#    unpack them into a private sysroot.
# ---------------------------------------------------------------------------
soname_to_package() {
  case "$1" in
    libEGL.so.1|libGLX.so.0)        echo "libegl1 libglx0" ;;
    libOpenGL.so.0)                 echo "libopengl0" ;;
    libGL.so.1)                     echo "libgl1" ;;
    libxkbcommon-x11.so.0)          echo "libxkbcommon-x11-0" ;;
    libxcb-cursor.so.0)             echo "libxcb-cursor0" ;;
    libxcb-icccm.so.4)              echo "libxcb-icccm4" ;;
    libxcb-image.so.0)              echo "libxcb-image0" ;;
    libxcb-keysyms.so.1)            echo "libxcb-keysyms1" ;;
    libxcb-render-util.so.0)        echo "libxcb-render-util0" ;;
    libxcb-util.so.1)               echo "libxcb-util1" ;;
    libxcb-xkb.so.1)                echo "libxcb-xkb1" ;;
    libxcb-randr.so.0)              echo "libxcb-randr0" ;;
    libxcb-shm.so.0)                echo "libxcb-shm0" ;;
    libxcb-xinerama.so.0)           echo "libxcb-xinerama0" ;;
    libxcb-xfixes.so.0)             echo "libxcb-xfixes0" ;;
    libxcb-sync.so.1)               echo "libxcb-sync1" ;;
    libxcb-shape.so.0)              echo "libxcb-shape0" ;;
    libxcb-xkb.so.1)                echo "libxcb-xkb1" ;;
    libxkbcommon.so.0)              echo "libxkbcommon0" ;;
    libinput.so.10)                 echo "libinput10" ;;
    libmtdev.so.1)                  echo "libmtdev1" ;;
    libts.so.0)                     echo "libts0" ;;
    libwayland-cursor.so.0)         echo "libwayland-cursor0" ;;
    libwayland-egl.so.1)            echo "libwayland-egl1" ;;
    libwayland-client.so.0)         echo "libwayland-client0" ;;
    *)                              echo "" ;;
  esac
}

missing_sonames() {
  local plugin
  for plugin in "$QT_DIR/plugins/platforms"/libqoffscreen.so "$QT_DIR/plugins/platforms"/libqxcb.so; do
    [ -f "$plugin" ] && LD_LIBRARY_PATH="$SYSROOT_DIR/usr/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH:-}" \
        ldd "$plugin" 2>/dev/null | awk '/not found/ {print $1}'
  done | sort -u
}

MISSING="$(missing_sonames | tr '\n' ' ')"
if [ -n "$MISSING" ]; then
  log "Qt platform plugins are missing system libraries: $MISSING"
  if [ "$(id -u)" -eq 0 ] && command -v dnf >/dev/null 2>&1; then
    die "Install them with dnf, for example: dnf install libglvnd-glx libglvnd-egl libxkbcommon-x11 libxcb-util libxcb-util-wm libxcb-util-image libxcb-util-keysyms libxcb-util-renderutil libxcb-util-cursor"
  elif command -v apt-get >/dev/null 2>&1 && command -v dpkg-deb >/dev/null 2>&1; then
    # Unpacked libraries may themselves depend on further packages, so repeat
    # the check until the platform plugins resolve completely (bounded).
    mkdir -p "$SYSROOT_DIR"
    for pass in 1 2 3; do
      PACKAGES="$(for s in $MISSING; do soname_to_package "$s"; done | tr ' ' '\n' | sort -u | tr '\n' ' ')"
      [ -n "$PACKAGES" ] || die "No package mapping known for: $MISSING"
      log "Downloading without root: $PACKAGES"
      TMP_DEBS="$(mktemp -d)"
      ( cd "$TMP_DEBS" && apt-get download $PACKAGES >/dev/null 2>&1 ) \
          || die "apt-get download failed for: $PACKAGES"
      for deb in "$TMP_DEBS"/*.deb; do dpkg-deb -x "$deb" "$SYSROOT_DIR"; done
      rm -rf "$TMP_DEBS"
      MISSING="$(missing_sonames | tr '\n' ' ')"
      [ -z "$MISSING" ] && break
      log "Still missing: $MISSING (resolving dependencies, pass $pass)"
    done
    [ -z "$MISSING" ] || warn "Still missing after download: $MISSING"
  else
    warn "Cannot install missing libraries automatically; platform plugins may fail to load."
  fi
else
  log "All system libraries required by the Qt platform plugins are present."
fi

# ---------------------------------------------------------------------------
# 4b. OpenGL development files. Configuring against Qt 6 (Qt6Gui) requires
#     CMake's FindOpenGL to locate <GL/gl.h>, libOpenGL.so and libGLX.so. On a
#     normal workstation these come from the distribution's development
#     packages (Fedora: glvnd-devel libglvnd-glx-devel mesa-libGL-devel).
# ---------------------------------------------------------------------------
INITIAL_CACHE="$PREFIX/initial-cache.cmake"
rm -f "$INITIAL_CACHE"
if [ ! -f /usr/include/GL/gl.h ] || [ ! -e /usr/lib/x86_64-linux-gnu/libOpenGL.so ]; then
  if command -v apt-get >/dev/null 2>&1 && command -v dpkg-deb >/dev/null 2>&1; then
    DEV_PACKAGES="libgl-dev libglx-dev libopengl-dev libgl1 libopengl0 libglx0 libegl1 libglvnd0"
    log "Downloading OpenGL development files without root: $DEV_PACKAGES"
    TMP_DEBS="$(mktemp -d)"
    ( cd "$TMP_DEBS" && apt-get download $DEV_PACKAGES >/dev/null 2>&1 ) \
        || die "apt-get download failed for: $DEV_PACKAGES"
    mkdir -p "$SYSROOT_DIR"
    for deb in "$TMP_DEBS"/*.deb; do dpkg-deb -x "$deb" "$SYSROOT_DIR"; done
    rm -rf "$TMP_DEBS"
    cat > "$INITIAL_CACHE" <<EOF
# Generated by scripts/bootstrap-toolchain.sh: OpenGL from the private sysroot.
set(OpenGL_GL_PREFERENCE "GLVND" CACHE STRING "")
set(OPENGL_INCLUDE_DIR "$SYSROOT_DIR/usr/include" CACHE PATH "")
set(OPENGL_GLX_INCLUDE_DIR "$SYSROOT_DIR/usr/include" CACHE PATH "")
set(OPENGL_opengl_LIBRARY "$SYSROOT_DIR/usr/lib/x86_64-linux-gnu/libOpenGL.so" CACHE FILEPATH "")
set(OPENGL_glx_LIBRARY "$SYSROOT_DIR/usr/lib/x86_64-linux-gnu/libGLX.so" CACHE FILEPATH "")
set(OPENGL_gl_LIBRARY "$SYSROOT_DIR/usr/lib/x86_64-linux-gnu/libGL.so" CACHE FILEPATH "")
EOF
    log "OpenGL development files installed in $SYSROOT_DIR (see $INITIAL_CACHE)"
  else
    warn "OpenGL development files are missing; install them before configuring."
  fi
fi

# ---------------------------------------------------------------------------
# 5. Environment file for build and run scripts.
# ---------------------------------------------------------------------------
ENV_FILE="$PREFIX/env.sh"
cat > "$ENV_FILE" <<EOF
# Generated by scripts/bootstrap-toolchain.sh — source this file.
export KOVA_TOOLCHAIN_DIR="$PREFIX"
export PATH="$VENV_DIR/bin:\$PATH"
export KOVA_QT_DIR="$QT_DIR"
export CMAKE_PREFIX_PATH="$QT_DIR\${CMAKE_PREFIX_PATH:+:\$CMAKE_PREFIX_PATH}"
export LD_LIBRARY_PATH="$QT_DIR/lib:$SYSROOT_DIR/usr/lib/x86_64-linux-gnu\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
export QT_PLUGIN_PATH="$QT_DIR/plugins"
export QML2_IMPORT_PATH="$QT_DIR/qml"
export QT_QPA_PLATFORM_PLUGIN_PATH="$QT_DIR/plugins/platforms"
EOF

log "Toolchain ready."
log "  Run:  source $ENV_FILE"
log "  Then: ./scripts/build.sh && ./scripts/test.sh"
