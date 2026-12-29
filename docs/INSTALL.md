# Installing Kova OS

Kova OS 0.1.0 is development software. Install it on a test machine or in a
virtual machine, not on a production computer.

## What you need

- A computer with an x86_64 UEFI firmware (or a VM with an EFI loader)
- At least 4 GB of RAM and 20 GB of disk
- The installer ISO: `KovaOS-0.1.0-x86_64.iso` from the project's GitHub
  releases, verified against `KovaOS-0.1.0-SHA256SUMS.txt`

## Steps

1. **Write the ISO** to a USB drive with a tool such as
   [Fedora Media Writer](https://flathub.org/apps/org.fedoraproject.MediaWriter),
   `dd`, or balenaEtcher. In a VM, attach the ISO as a CD drive.
2. **Boot from the media.** The installer boots into Anaconda, the same
   installer Fedora uses.
3. **Follow the installer**: choose language, destination disk and create
   your user. Kova OS installs as an atomic bootc image.
4. **Reboot.** The login screen is SDDM; choose the **Kova OS** session
   (selected by default) and log in.

## First run

The Welcome guide opens on the first login and walks through theme,
typeface and network choices. Open the launcher with `Ctrl+Space` (or the
grid button in the dock), search with `Ctrl+K`, and toggle the scratchpad
with ``Ctrl+` ``.

## Updates and rollback

The system is a bootc image. Updates replace the whole image atomically and
the previous image stays available for rollback at boot time:

```sh
sudo bootc upgrade    # fetch and stage the next image
sudo bootc rollback   # boot the previous image instead
```

## Troubleshooting

- If SDDM shows only a black screen, select "Kova OS" from the session
  menu in the top-left corner of the login screen.
- Services that are missing (Wi-Fi, Bluetooth) show "unavailable" in the
  interface instead of pretending to work; report issues on GitHub.
