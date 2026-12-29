# Architecture decision records

Significant choices are recorded here so that future contributors understand
why the system is the way it is. Each record has a status: **accepted**,
**provisional** (to be validated in a named milestone) or **superseded**.

## ADR-0001: Fedora bootc as the base — accepted (provisional on release)

**Decision.** Build Kova OS as a Fedora Linux image using the bootc
image-based architecture.

**Why.** Image-based updates give atomic upgrades and rollback, which a
commercial desktop needs. Fedora provides current kernels, firmware and a
large package set with clear licensing.

**Consequences.** Builds require container tooling; the exact Fedora release
and installer path are validated at the start of the distribution phase.
Fedora 43 reached end of life in December 2026, so the target is the newest
stable Fedora release at that time.

## ADR-0002: Qt 6, QML and C++ for the desktop — accepted

**Decision.** Write the desktop environment with Qt 6 (QML/Qt Quick for the
interface, C++ for system integration).

**Why.** Qt 6 is mature on Wayland, has first-class Linux desktop
integration (D-Bus, layer-shell, accessibility) and lets a small team build
a polished animated interface without writing a compositor or toolkit.

**Consequences.** Qt 6.8 LTS is the minimum API level. The code links Qt
dynamically, which satisfies Qt's LGPL terms for a GPL-licensed desktop.

## ADR-0003: KWin as the initial Wayland compositor — provisional (phase 2)

**Decision.** Run the shell on KWin, used as shipped and not forked.

**Why.** KWin is itself Qt 6, implements layer-shell, background blur,
foreign-toplevel window management and workspace protocols, supports
XWayland and screen sharing, and can run on software rendering for tests.

**Consequences.** KWin is a large dependency. The shell is written against
standard protocols so the compositor can be replaced. If KWin proves too
heavy on modest hardware, a wlroots-based compositor is the fallback; its
blur support must be evaluated first.

## ADR-0004: The shell frosts its own wallpaper layer — accepted

**Decision.** Panels draw a pre-blurred copy of the wallpaper region behind
them instead of relying on compositor blur.

**Why.** The effect works on every renderer, including the software
renderer used in tests and on machines without GPU acceleration, and costs
one blur at start-up.

**Consequences.** Other applications' windows behind a panel are not blurred
by this mechanism; compositor blur is added for that when the shell runs on
KWin. Users can turn transparency off (`reducedTransparency`).

## ADR-0005: Rust for new system services — accepted (phase 3)

**Decision.** Write Kova-owned daemons in Rust with narrow D-Bus interfaces
and Polkit authorization; C++ only where Qt integration requires it.

**Why.** Memory safety for privileged code and a strong async D-Bus
ecosystem.

**Consequences.** The repository gains a Rust toolchain requirement when the
first service lands; CI gains a Rust job.

## ADR-0006: CMake, Ninja and Qt's CMake API — accepted

**Decision.** CMake 3.21+ with Ninja; QML modules built with
`qt_add_qml_module` and linked statically.

**Why.** Standard for Qt projects; static linking yields a self-contained
`kova-shell` with all QML and assets embedded, which simplifies packaging.

**Consequences.** QML singletons must be declared with
`QT_QML_SINGLETON_TYPE`; image providers are registered from QML through
small registration objects so that every executable (shell and tests) gets
the same set-up.

## ADR-0007: Design tokens in one singleton — accepted

**Decision.** All colors, typography, spacing, radii, shadows, motion
durations and icon sizes live in `Theme` (`Kova.Ui`). Components never
hardcode values.

**Why.** Light and dark palettes, reduced transparency and motion, and
scaling are switches in one place. Tests check that text pairs meet WCAG
contrast ratios in both palettes.

## ADR-0008: Honest capability model — accepted

**Decision.** Every value shown by the desktop is read from the operating
system. When a service or device is absent, the interface shows an
unavailable state and, on activation, explains what is missing. No sample
data ships; development fixtures are only loaded with `--fixtures` and are
labelled as samples on screen.

**Why.** Simulated status (battery, Wi-Fi, weather, notifications) is
misleading and unacceptable for a product that claims reliability.

## ADR-0009: Licensing — accepted

**Decision.** Kova OS source code is licensed GPL-3.0-or-later.

**Why.** Compatible with Qt's licensing and with the Linux desktop
ecosystem; it keeps the project open while allowing commercial distribution.

**Consequences.** Every source file carries an SPDX identifier. Bundled
assets must be license-reviewed; the brand typeface is pending such a
review.

## ADR-0010: Product name — accepted

**Decision.** The product is named **Kova OS** (working name during early
development: Titan OS).

**Why.** "Titan OS" is already used for a smart-TV operating system sold by
another company, which would create trademark risk for a commercial product.

**Consequences.** Application identifiers use the `org.kovaos.` prefix until
a domain is registered; the identifier namespace must be finalized before
the first public release. A formal trademark search for "Kova" is still
required.

## ADR-0011: User-space toolchain bootstrap — accepted

**Decision.** `scripts/bootstrap-toolchain.sh` installs CMake 3.x, Ninja,
clang-format and Qt 6 (official binaries via `aqtinstall`) into a user
directory when the distribution packages are not available.

**Why.** Development and CI often run on machines without administrator
access. The script is idempotent and the build never depends on files that
happen to be on a developer's machine.

**Consequences.** On a normal Fedora workstation the distribution packages
are preferred; the script detects them and does nothing.

## ADR-0012: Testing strategy — accepted

**Decision.** Qt Test for C++ units, Qt Quick Test for QML components,
CTest for orchestration, and headless screenshots rendered with the offscreen
platform and the software renderer for visual verification.

**Why.** Fast feedback in CI without a display server; the same renderer is
available on every machine.
