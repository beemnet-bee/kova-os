# Kova OS

<p align="center"><img src="branding/logo/kova-logo-scene.svg" alt="Kova OS" width="560"></p>


**A new desktop experience. Built on Linux.**

Kova OS is an in-development desktop operating system built on Fedora Linux
with an original desktop environment written in Qt 6 / QML. It aims to be a
bootable, installable, maintainable distribution for everyday computers.

> Kova OS is a prototype. Nothing in this repository is a finished operating
> system yet. See [docs/STATUS.md](docs/STATUS.md) for exactly what works.

## What is here today (Phase 0)

- **Kova Shell** — a Qt 6 / QML desktop with a translucent top bar, a
  centered launcher, a bottom dock, a desktop clock, desktop shortcuts, a
  quick settings panel and a notifications panel.
- **Kova design system** (`Kova.Ui`) — design tokens, an original icon
  family, glass surfaces and controls shared by all Kova applications.
- **Branding** — an original logo system and procedurally generated
  wallpapers.
- **Real system integration where it exists already** — the clock, date,
  user name, battery, installed applications and application launching are
  read from the operating system. Capabilities that are missing are shown
  as unavailable, never simulated.
- **Tests** — C++ unit tests and QML component tests run with CTest.
- **Toolchain bootstrap** — a script that provides CMake, Ninja and Qt 6 in
  user space on machines without administrator access.

## Try it in your browser

**[Try Kova OS in your browser](https://try-kova-l527.zai-ai.site)** — an
interactive simulation of the Kova desktop. Nothing to download: theme
packs, typefaces, the launcher, quick settings, the scratchpad and a demo
terminal all work in the page.

## Getting started

Requirements: Linux, a C++20 compiler, Python 3, and either the Qt 6
development packages or 2 GB of free disk space for the user-space toolchain.

```sh
./scripts/bootstrap-toolchain.sh     # once; skip if Qt 6 is installed system-wide
source /tmp/kova-toolchain/env.sh     # only needed after a user-space bootstrap
./scripts/build.sh
./scripts/test.sh
./build/dev/bin/kova-shell            # opens the desktop in a window
./scripts/screenshot.sh               # headless renders into build/screenshots/
```

Full instructions, including Fedora package names, are in
[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).

## Repository layout

| Directory        | Responsibility                                                   |
|------------------|------------------------------------------------------------------|
| `branding/`      | Logo system, icon family and wallpapers (generated SVG)          |
| `desktop/`       | Design system (`Kova.Ui`) and the shell (`Kova.Shell`)           |
| `apps/`          | Kova applications (Files, Store, Settings, ...)                   |
| `services/`      | Kova system services (session, power, updates, ...)              |
| `system/`        | RPM packaging, systemd units, Polkit and D-Bus policies           |
| `distribution/`  | Fedora image definitions, installer and recovery configuration    |
| `infrastructure/`| CI and release automation                                         |
| `tests/`         | Unit, integration and system tests, fixtures                      |
| `scripts/`       | Build, test, screenshot and toolchain scripts                     |
| `docs/`          | Architecture, decisions, development and status                   |

The architecture and the rules that keep these areas separate are described
in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md); significant choices are
recorded in [docs/DECISIONS.md](docs/DECISIONS.md).

## Roadmap

The project is delivered in phases: architecture and environment (current),
visual desktop, functional desktop, system integration, applications,
distribution, installation, production engineering and release. The phase
plan and the current milestone are tracked in
[docs/STATUS.md](docs/STATUS.md).

## Relationship to upstream projects

Kova OS is based on Fedora Linux and uses Qt. It is an independent project
and is not affiliated with or endorsed by the Fedora Project, Red Hat, Qt
Group or any other upstream project. Fedora and Qt are trademarks of their
respective owners.

## License

Kova OS source code is licensed under the GNU General Public License,
version 3 or later. See [LICENSE](LICENSE). Third-party components keep
their own licenses; a consolidated notice file is produced with the first
release image.
