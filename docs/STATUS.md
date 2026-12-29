# Status

Honest record of what exists, what is verified and what is not. Updated at
the end of every milestone. Nothing here is a finished operating system.

## Phase plan

| Phase | Scope                                                   | Status        |
|-------|---------------------------------------------------------|---------------|
| 0     | Architecture, build system, CI foundation, minimal shell | **in progress** |
| 1     | Visual desktop: branding, shell, top bar, launcher, dock, clock, widgets | not started |
| 2     | Functional desktop: app launching, windows, shortcuts, notifications, session | not started |
| 3     | System integration: network, audio, brightness, power, Bluetooth | not started |
| 4     | Applications: Files, Store, Welcome, Settings, Terminal, System Monitor | not started |
| 5     | Distribution: Fedora image, packaging, boot, initial setup | not started |
| 6     | Installation: installer, partitioning, UEFI, dual boot  | not started |
| 7     | Production engineering: signed updates, rollback, recovery, SBOM, audits | not started |
| 8     | Release: ISO, VM image, documentation, public beta      | not started |

## Milestone 0 — current state

### Functional (reads or changes real state)

| Component | Behaviour | Verified by |
|-----------|-----------|-------------|
| Clock and date | System clock, user locale, 12/24-hour preference, optional seconds | `tst_timeformatter`, `tst_systeminfo`, screenshots |
| User identity | Account name from the password database; avatar from AccountsService when present | `tst_systeminfo`, screenshots |
| Battery | Charge level and charging state from `/sys/class/power_supply`; hidden when absent | `tst_systeminfo` |
| Brightness level | Current backlight level from `/sys/class/backlight`; shown when present | `tst_systeminfo` |
| Service availability | NetworkManager, BlueZ, UPower, logind, audio, notifications, MPRIS probed over D-Bus | `tst_systeminfo` |
| Application discovery | Freedesktop `.desktop` entries, localized names, `NoDisplay`/`Hidden`, sorted | `tst_desktopentry`, `tst_appmodel`, `tst_StartMenu` |
| Application launching | Starts applications, expands field codes, refuses terminal and missing programs | `tst_appmodel` |
| Application icons | Absolute paths and `hicolor` theme lookup | `tst_iconlocator` |
| Recent applications | Remembered across sessions | `tst_appmodel` |
| Default browser | From `mimeapps.list` | `tst_appmodel` |
| Launcher navigation | Favorites, all apps, categories present among installed apps, search filtering, arrow keys, Enter, Escape | `tst_StartMenu`, `tst_ShellState` |
| Top bar sections | Home, Apps and System open or close panels; Media opens notifications | screenshots |
| Dark mode | Toggle in top bar and quick settings, persisted | `tst_ShellComponents` |
| Settings persistence | Theme, clock, transparency, motion, pinned apps, launcher shortcut | `tst_appmodel`, `tst_ShellComponents` |
| Home and trash shortcuts | Open through the registered system handlers when one exists | manual |
| Design tokens | Light/dark palettes, contrast ratios, scaling, reduced effects | `tst_Theme` |
| Glass surfaces | Frosted wallpaper backdrop, opaque with reduced transparency | `tst_imageproviders`, `tst_ShellComponents` |

### Visual prototypes (shown, but their action is not implemented)

These controls are visible and report that they are not yet connected when
activated. They never display invented values.

- Quick settings: Wi-Fi, Bluetooth and sound toggles (disabled and dimmed
  when the service is absent); brightness and volume sliders (show `—`);
  airplane mode and battery saver; the media card ("No media playing").
- Power menu in the launcher: Lock, Log Out, Restart, Power Off.
- Top bar sections Media (opens notifications) and Tools (reports not
  available).
- Desktop shortcuts "This PC" and "Kova Store" (the applications do not
  exist yet).
- Dock: running-application indicators (need the compositor window list).
- Notifications panel: empty until the notification service is connected;
  sample entries appear only with `--fixtures` and are labelled "Sample".
- The lock screen does not exist yet.

### Not started

Applications, services, RPM packaging, the Fedora image, the installer,
updates, recovery and everything in phases 1–8 beyond what is listed above.

## Verification of this milestone

Verified in a Debian 13 container without root, using the user-space
toolchain (Qt 6.8.3, CMake 3.31, Ninja, GCC 14):

- `./scripts/build.sh` — builds `kova-shell` and the tests without errors.
- `./scripts/test.sh` — 7 test programs pass (6 C++ unit tests, 1 QML
  component test program with 29 cases).
- `./scripts/format.sh --check` — passes.
- `./scripts/screenshot.sh` — renders desktop, launcher, all apps, search,
  quick settings and notifications; inspected for layout.

Not verified here:

- The GitHub Actions workflow has not been run on GitHub (no repository
  credentials in the development environment).
- Rendering with the OpenGL scene graph or under a Wayland compositor: the
  container has no GPU or display server. Screenshots use the software
  renderer.
- Anything Fedora-specific: RPM builds, bootc images, ISO generation,
  installation and booting need a Fedora environment with root or a CI
  runner with containers.
- Multiple resolutions other than 1920×1080 (the scaling logic is unit
  tested).

## Known limitations

- Icon lookup supports absolute paths and the `hicolor` fallback theme only;
  applications that install icons only into another theme show a lettered
  tile.
- Applications that must run in a terminal cannot be started yet.
- The shell runs as an ordinary window; the layer-shell integration with
  the compositor comes with phase 2.
- Brand typeface not bundled (licensing review pending); the platform
  default sans-serif is used.
- "Kova" has not been checked by a formal trademark search.

## Next milestone

**M0.2 — finish Phase 0 on GitHub.** Push the repository, run the CI
workflow for the first time and fix whatever it finds, then start Phase 1
(M1.1: wallpaper and theme settings in the shell, lock screen design).
