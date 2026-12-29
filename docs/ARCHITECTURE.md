# Architecture

Kova OS is a Fedora Linux distribution whose desktop environment is written in
Qt 6 / QML. This document describes the parts of the system, their
responsibilities and the rules that keep them separate. It describes the
target architecture; what exists today is tracked in
[STATUS.md](STATUS.md).

## Layers

```
┌────────────────────────────────────────────────────────────────────┐
│ Applications        Kova Files, Store, Settings, Terminal, ...      │
│                     (Flatpak applications run alongside)            │
├────────────────────────────────────────────────────────────────────┤
│ Desktop session     Kova Shell (panels, launcher, dock, lock        │
│                     screen) on a Wayland compositor (KWin)          │
├────────────────────────────────────────────────────────────────────┤
│ System services     systemd, NetworkManager, PipeWire, Polkit,      │
│                     D-Bus, UPower, logind + Kova services           │
│                     (session, power, updates)                      │
├────────────────────────────────────────────────────────────────────┤
│ Base operating      Fedora Linux (bootc image): kernel, firmware,   │
│ system              drivers, bootloader, RPM packages               │
└────────────────────────────────────────────────────────────────────┘
```

Each layer only talks to the layer directly below it. Applications never
touch the base system directly; the shell never runs privileged commands.

## Repository areas

| Area                | Responsibility                                                       | Depends on                      |
|---------------------|----------------------------------------------------------------------|---------------------------------|
| `branding/`         | Logos, icon family, wallpapers. Generated SVG, no code at run time.  | nothing                         |
| `desktop/designsystem/` | The `Kova.Ui` QML module: design tokens, icons, glass surfaces, controls. Pure presentation. | branding assets (embedded) |
| `desktop/shell/`    | The `kova-shell` executable and the `Kova.Shell` module: panels, launcher, dock, clock; C++ services for system information and application discovery. | `Kova.Ui`, Qt, D-Bus   |
| `apps/`             | Kova applications. Each depends on `Kova.Ui`, never on the shell.   | `Kova.Ui`                       |
| `services/`         | Kova daemons (Rust where suitable): session, power, updates. No GUI. | systemd, D-Bus, Polkit          |
| `system/`           | RPM specs, systemd units, D-Bus and Polkit policies, defaults.       | the built components            |
| `distribution/`     | Containerfiles for the Fedora bootc images, kickstarts, installer    | `system/`                       |
| `infrastructure/`   | CI workflows, image-build and release scripts.                       | everything                      |
| `tests/`            | Unit, integration and system tests with fixtures.                    | the components under test       |

Dependency rules:

- `desktop/designsystem` never imports the shell, applications or services.
- Applications never import the shell.
- Services never link a GUI toolkit.
- Nothing in the desktop executes arbitrary root commands; privileged work
  happens in a service behind a narrow D-Bus interface with Polkit checks.
- Assets are embedded at build time; no component reads files from the
  source tree at run time.

## Desktop session

The shell runs as the session's **layer-shell** client on the Wayland
compositor (phase 2). It owns the wallpaper, the top bar, the launcher, the
dock, quick settings, notifications and the lock screen. Application windows
are regular Wayland surfaces managed by the compositor; the shell learns
about them through the compositor's window-management protocols.

In the current phase the shell runs as an ordinary window so it can be
developed and verified anywhere, including headless environments.

### Interfaces used by the shell

| Need                      | Interface                                                        |
|---------------------------|------------------------------------------------------------------|
| Panels on the desktop     | `wlr-layer-shell` (Qt `LayerShellQt`)                             |
| Background blur behind panels | compositor blur protocol (KWin); today the shell frosts its own wallpaper layer |
| Open windows, focus, close | `wlr-foreign-toplevel-management` / `ext-foreign-toplevel-list` |
| Workspaces                | compositor workspace protocol                                     |
| Applications              | freedesktop `.desktop` entries in `$XDG_DATA_DIRS/applications`    |
| Icons                     | freedesktop icon theme spec, `hicolor` fallback                     |
| Network, Bluetooth, power | D-Bus services (NetworkManager, BlueZ, UPower), read-only in the shell; changes go through Kova services |
| Audio                     | PipeWire (through its PulseAudio-compatible D-Bus interface)      |
| Notifications             | `org.freedesktop.Notifications`                                    |
| Media controls            | MPRIS `org.mpris.MediaPlayer2.*`                                   |
| Session and power actions | `logind` through a Kova session service                             |

### Shell components (`desktop/shell`)

| Component          | Type        | Responsibility                                            |
|--------------------|-------------|-----------------------------------------------------------|
| `Theme`            | QML singleton (Kova.Ui) | Design tokens: colors, type, spacing, radii, shadows, motion |
| `ShellState`       | QML singleton | Which panel is open, search text, notifications, toasts   |
| `Main.qml`         | scene root   | Layers, global shortcuts, preferences bindings             |
| `TopBar`           | panel        | Identity, sections, search, status, clock, user            |
| `StartMenu`        | panel        | Favorites, all apps, categories, search results, power menu |
| `Dock`             | panel        | Launcher, pinned applications, trash                        |
| `QuickSettings`    | panel        | Appearance toggle; placeholders for integrated controls     |
| `NotificationsPanel` | panel      | Notification history                                        |
| `DesktopClock`, `DesktopIcons`, `Toast`, `Wallpaper` | widgets | |
| `SystemInfo`       | C++ singleton | Clock, user, battery, brightness, service availability     |
| `AppModel`         | C++ singleton | Installed applications, launching, recents, default handlers |
| `IconLocator`      | C++ singleton | Resolves application icons to files                        |
| `ShellSettings`    | C++ singleton | Persistent user preferences (`QSettings`)                   |
| `WallpaperProvider`, `IconImageProvider` | image providers | Frosted backdrop and tinted icons |

## System services

Kova-owned services are introduced incrementally and reuse existing daemons
wherever possible:

| Service         | Responsibility                                     | Status      |
|-----------------|----------------------------------------------------|-------------|
| `kova-sessiond` | Lock, unlock, logout, switch user, power actions   | planned     |
| `kova-powerd`   | Brightness, power profiles, battery saver          | planned     |
| `kova-updated`  | Update checks, staging, rollback with bootc        | planned     |
| `kova-appsd`    | Flatpak install/remove/update for the Store        | planned     |

Rules for every service: run as the least privileged user that works, expose
a narrow D-Bus interface, validate every input, return structured errors,
guard privileged operations with Polkit, and log security-relevant actions.
No service exposes a generic command-execution API.

## Distribution

The operating system is a **Fedora bootc image** built from a Containerfile
with standard container tooling and installed with the bootc installer. The
image layers the Fedora base, the kernel and firmware, RPM packages for the
desktop and Kova components, and Flatpak runtime for applications. Updates
are full image deployments that can be rolled back. The exact Fedora release
and installer workflow are validated when the distribution phase starts; see
[DECISIONS.md](DECISIONS.md).

## Build system

CMake (3.21+) with Ninja. The top-level project sets the language standard
(C++20), finds Qt 6.8 and adds each area. QML modules are built with Qt's
CMake API (`qt_add_qml_module`) and linked statically into the executables,
so the shell is a single binary with all QML, icons and wallpapers embedded.
Presets (`dev`, `release`, `ci`) are defined in `CMakePresets.json`.
