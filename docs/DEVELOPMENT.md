# Development guide

## Requirements

- Linux (Fedora, Debian or Ubuntu; other distributions work with the
  user-space toolchain)
- C++20 compiler (GCC 12+ or Clang 15+)
- Python 3.9+ (for the toolchain bootstrap and asset generators)
- Qt 6.8 or newer with QML, Quick Controls 2, Svg, DBus, Test and
  QuickTest; CMake 3.21+; Ninja; clang-format 18+

### Fedora (preferred)

```sh
sudo dnf install cmake ninja-build gcc-c++ qt6-qtbase-devel qt6-qtdeclarative-devel \
                 qt6-qtsvg-devel qt6-qtshadertools-devel clang-format
```

### Without administrator access

```sh
./scripts/bootstrap-toolchain.sh          # installs into /tmp/kova-toolchain
source /tmp/kova-toolchain/env.sh          # sets PATH and CMake variables
```

The bootstrap downloads the official Qt 6.8 binaries and the few system
libraries Qt needs on a minimal container. It is idempotent: run it again
after the directory is removed. Set `KOVA_TOOLCHAIN_DIR` to choose another
location.

## Build and test

```sh
./scripts/build.sh            # configures and builds the "dev" preset
./scripts/test.sh             # runs the test suite with CTest
./scripts/format.sh           # formats C++ sources (--check for CI mode)
./scripts/screenshot.sh       # headless renders into build/screenshots/
```

Build output lives in `build/dev/`. The shell executable is
`build/dev/bin/kova-shell`. Other presets: `release` (no tests) and `ci`
(warnings are errors).

## Running the shell

In this phase the shell opens as an ordinary window:

```sh
./build/dev/bin/kova-shell
```

On a machine without a display, render a screenshot instead:

```sh
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
  ./build/dev/bin/kova-shell --screenshot out.png --state quicksettings --fixtures
```

`--state` selects the initial panel (`desktop`, `launcher`, `allapps`,
`search`, `quicksettings`, `notifications`, `showcase`). Ctrl+` toggles the
scratchpad. `--fixtures` loads development
sample data (applications and notifications marked "Sample") so that layouts
can be checked with content; it is never used by default.

## Project conventions

- **QML modules.** Design system types live in `Kova.Ui`, shell types in
  `Kova.Shell`. Files inside a module import their own URI explicitly when
  they use the module's C++ types.
- **Singletons.** QML singletons need `QT_QML_SINGLETON_TYPE` in CMake.
  C++ singletons use `QML_SINGLETON` with a `create()` function.
- **System access.** All reads of system state go through the C++ classes in
  `desktop/shell/src` (`SystemInfo`, `AppModel`, `IconLocator`,
  `ShellSettings`). QML never reads files or environment variables.
- **Tokens.** Use `Theme.px()` for scalable sizes and `Theme.p.*` for colors.
- **Tests.** Add a C++ test for new C++ logic (`tests/unit/cpp`) and a QML
  test for new components (`tests/unit/qml`). Fixtures live in
  `tests/fixtures`.
- **Screenshots.** Add a state to `--state` when you add a panel.

## Regenerating assets

The logo, icon family and wallpapers are generated so that they stay
consistent:

```sh
python3 branding/icons/generate_icons.py
python3 branding/logo/generate_logo.py
python3 branding/wallpapers/generate_wallpapers.py
```

Commit both the generators and their output.

## Continuous integration

GitHub Actions (`.github/workflows/ci.yml`) runs formatting checks, the
build with warnings as errors, the test suite and a headless screenshot on
every push and pull request. The workflows have not yet been executed on
GitHub; see [STATUS.md](STATUS.md).

## Next milestones

Work is organised in phases. The current milestone and everything that is
known not to work are listed in [STATUS.md](STATUS.md).
