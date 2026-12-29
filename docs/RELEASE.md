# Release process

Kova OS releases are produced end-to-end by `.github/workflows/image.yml`:

1. **Packages** — a Fedora container compiles the desktop and applications,
   runs the test suite, stages the installation tree and builds the RPM
   packages with `system/packaging/*.spec`.
2. **Container image** — the bootc image is built from
   `distribution/Containerfile` and pushed to `ghcr.io/beemnet-bee/kova-os`.
   An SPDX SBOM of the image is generated with Syft.
3. **Images** — `bootc-image-builder` produces the Anaconda installer ISO
   (`KovaOS-0.1.0-x86_64.iso`) and a qcow2 disk image from the container.
4. **Smoke test** — QEMU boots the ISO; the run passes only when the Linux
   kernel and Anaconda appear on the serial console.
5. **Release** — the ISO, qcow2, SHA256SUMS, SBOM and release notes are
   published as a GitHub release (`v0.1.0`, marked pre-release).

## Running a release

Dispatch the `Image` workflow from GitHub (Actions → Image → Run
workflow). On `main` pushes only the packages and container image jobs run;
the image, smoke test and release jobs run on `workflow_dispatch` or on
version tags (`v*`).

## Signing (planned, phase 7)

Release artifacts are unsigned in 0.1.0. The signing step (GPG detached
signatures for the ISO and qcow2, and signed container images with cosign)
is added with the production-engineering milestone; no signing secrets are
stored in the repository.
