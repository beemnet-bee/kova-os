# Kova OS 0.2.0 — branded development build

**A new desktop experience. Built on Linux.**

The second bootable, installable build of Kova OS. Still development
software: install it in a VM or on a test machine, not on a production
computer.

## What changed since 0.1.0

- New brand identity: the logo is now a typed pixel "KOVA" wordmark in the
  stepped mint-to-teal theme, generated as vector art and shipped through
  the bootc image; it appears in the top bar, the start menu, Settings,
  Store and Welcome at the correct aspect
- The start menu is larger (at least three quarters of the screen height)
  with the same keyboard navigation and live search
- The Settings app, Store, Welcome and the shell top bar render the new
  wordmark; theme packs, typefaces, clock designs and the density setting
  are unchanged and still live
- Packaging version bumped to 0.2.0; release artifacts are named from the
  pushed tag automatically

## What is in this build

- The Kova desktop: top bar, launcher, dock, quick settings, notifications,
  desktop widgets (clock, notes, system monitor), scratchpad (Ctrl+`)
- Six launchable applications: Settings, Files, Terminal, System Monitor,
  Store (Flatpak), Welcome
- Theme packs (Day, Night, Nord, Rose, Violet, Forest), three typefaces,
  three desktop clock designs, an interface density setting
- Session: KWin compositor (unmodified) with the Kova shell, SDDM login
- Atomic updates and rollback through the bootc image architecture

## Known limitations

- Wi-Fi, Bluetooth and brightness controls need hardware that this build
  cannot be verified against; services that are absent show honest
  "unavailable" states instead of fake data.
- The Store requires the `flatpak` package and a configured remote.
- Window tiling is provided by KWin's built-in snapping and tiling
  shortcuts; the shell does not add its own tiling yet.
- Kova OS is an independent project, based on Fedora Linux, and is not
  affiliated with the Fedora Project, Red Hat or the Qt Company.
