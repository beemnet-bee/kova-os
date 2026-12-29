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

## Milestones 5–8 — distribution and release (current)

**Kova OS 0.1.0 is published**: the v0.1.0 tag run of
`.github/workflows/image.yml` completed end-to-end — RPM packaging in a
Fedora container (with the full test suite), a bootc container image pushed
to ghcr.io/beemnet-bee/kova-os, the Anaconda installer ISO and qcow2 disk
image produced by bootc-image-builder, ISO content verification, and the
GitHub release with SHA256 checksums, an SPDX SBOM and release notes.

- `kova-desktop` (shell, Kova session on KWin, SDDM entry) and `kova-apps`
  (the six applications with desktop entries, icons and the Welcome
  autostart file) are the two RPM packages layered onto the Fedora bootc
  base.
- The installer choice is bootc: atomic updates and rollback through
  `bootc upgrade` / `bootc rollback`.
- The ISO ships as two parts because GitHub release assets are limited to
  2 GiB each; the release notes carry the reassembly instructions.
- What real-hardware verification still covers: installing from the ISO on
  a UEFI machine, Wi-Fi/Bluetooth/audio on real devices, and dual-boot
  behaviour. Those tests need a machine with hardware, not CI.

## Milestone 1.2 — interface scale, typography and personalisation

- **Interface density**: every token scales through a density preference
  (Compact 0.78 / Standard 0.85 / Large 1.0, default Standard) — the whole
  desktop is smaller, including the dock and the desktop shortcuts, which
  were also redesigned with smaller tiles and glyphs.
- **Typefaces**: the UI uses Space Grotesk, switchable to Quicksand or
  Cascadia Mono in Personalisation (all SIL OFL, bundled).
- **Theme packs**: Day, Night, Nord, Rose, Violet and Forest switch accent
  colours, wallpaper and colour mode together (Omarchy-style theme
  switching), from the Personalisation panel behind the quick settings gear.
- **Desktop clock designs**: Classic, Minimal and Analog are selectable.
- **Partitioned top bar**: three floating frosted segments (identity and
  sections, search, status).
- **Scratchpad**: Ctrl+` toggles a dropdown panel with persistent quick
  notes (Omarchy-style); it will host the terminal application when it
  exists.
- **Animations**: panels fade and scale in and out; the launcher content and
  the wallpaper cross-fade when personalisation changes apply.

## Milestone 1.1 — design fidelity

The shell now follows the product design sheet closely: gradient top bar with
blue active section pill and search field, frosted launcher with a five-column
pinned grid, colorful application tiles, Recommended section, floating dock
with application icons, quick settings with the media card, notification rows
with relative times, a large desktop clock with the AM/PM suffix, and light
desktop shortcut tiles. The Inter typeface (SIL OFL) is bundled. A `showcase`
render (`kova-shell --state showcase --fixtures`) draws all panels together
for comparison against the design sheet.

Deliberate differences from the mockup:

- Application icons and names are original Kova artwork (`branding/icons/apps`)
  and neutral fixture names; third-party trademarks are not reproduced.
- The wallpaper is a procedural original (dawn palette). The mockup uses a
  photographic image; a clean wallpaper file can be dropped in for an exact
  match.
- Sample notifications carry a visible "Sample" badge, because the
  notification service is not connected yet.
- Live values (clock, battery, user name) come from the running system.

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

Verified on GitHub Actions (ubuntu-24.04): formatting, a warnings-as-errors
build against the bootstrapped Qt 6.8.3, the full test suite and the
headless screenshot rendering all pass (workflow runs for commits
f539c2c and later).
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

**M1.2 — theme and appearance settings.** Connect the dark mode preview,
reduced transparency and reduced motion to real controls in the shell and
start the lock screen design.
