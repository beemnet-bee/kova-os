# Kova OS 0.1.0 — first public development build

**A new desktop experience. Built on Linux.**

This is the first bootable, installable build of Kova OS, an original desktop
environment built on Fedora Linux. It is development software: install it in a
VM or on a test machine, not on a production computer.

## What is in this build

- The Kova desktop: top bar, launcher, dock, quick settings, notifications,
  desktop widgets (clock, notes, system monitor), scratchpad (Ctrl+`)
- Six launchable applications: Settings, Files, Terminal, System Monitor,
  Store (Flatpak), Welcome
- Theme packs (Day, Night, Nord, Rose, Violet, Forest), three typefaces,
  three desktop clock designs, an interface density setting
- The shell hosts the standard notification service on the session bus
- Session: KWin compositor (unmodified) with the Kova shell, SDDM login
- Atomic updates and rollback through the bootc image architecture

## Known limitations

- Wi-Fi, Bluetooth and brightness controls need hardware that this build
  cannot be verified against; services that are absent show honest
  "unavailable" states instead of fake data.
- The lock screen and workspace switching require the session service
  milestone (not included in 0.1.0).
- The Store requires the `flatpak` package and a configured remote.
- Kova OS is an independent project, based on Fedora Linux, and is not
  affiliated with the Fedora Project, Red Hat or the Qt Company.

## Try it first — no download needed

Open the interactive browser simulation of the Kova desktop:
**https://try-kova-l527.zai-ai.site** — theme packs, typefaces, the
launcher, quick settings and a demo terminal all work right in the page.

## Installation

1. Reassemble the ISO (GitHub limits each download to 2 GiB):

   ```sh
   cat KovaOS-0.1.0-x86_64.iso.part-00 KovaOS-0.1.0-x86_64.iso.part-01 \
       > KovaOS-0.1.0-x86_64.iso
   sha256sum -c KovaOS-0.1.0-SHA256SUMS.txt
   ```

2. Write `KovaOS-0.1.0-x86_64.iso` to a USB drive (or attach it to a VM).
3. Boot it; the installer (Anaconda) guides the disk setup and user creation.
4. Reboot, log in through SDDM, choose **Kova OS** as the session.

The `qcow2` image is a ready-to-run virtual machine disk (attach it to QEMU
or GNOME Boxes directly).
