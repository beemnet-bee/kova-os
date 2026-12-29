# Distribution engineering

The Kova OS images are built with the bootc image architecture:

1. **RPM packages** are built from the staged installation tree in CI
   (`system/packaging/*.spec`).
2. **Container image** (`distribution/Containerfile`) layers the RPMs, KWin
   and SDDM onto the Fedora bootc base and is pushed to ghcr.io.
3. **Installer ISO and qcow2** are produced from the container image with
   `bootc-image-builder` in CI (`.github/workflows/image.yml`), together with
   checksums, an SBOM and release notes.

The pipeline is verified by a QEMU boot smoke test that boots the installer
ISO and waits for Anaconda.

Updates are atomic: the whole image is replaced by `bootc upgrade`, and the
previous image remains bootable for rollback. See `docs/INSTALL.md` and
`docs/RELEASE.md`.