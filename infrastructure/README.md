# Infrastructure

Continuous integration and release automation.

- `.github/workflows/ci.yml` (at the repository root) runs formatting
  checks, the build with warnings as errors, the test suite and a headless
  screenshot.
- Release workflows, image build validation, SBOM generation, license
  audits and checksums are added with phases 7–8.

The CI workflow has not yet been executed on GitHub. See `docs/STATUS.md`.
