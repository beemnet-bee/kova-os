# Distribution engineering

This area will define the Kova OS images, installer and recovery
configuration (phases 5–7):

- Containerfiles for Fedora bootc images in four variants: development,
  test, release candidate and stable.
- Kickstart or installer configuration (Anaconda/Calamares decision is made
  after validating compatibility with the image format).
- Boot configuration, initial setup, recovery and rollback facilities.

No image has been built. Builds require a Fedora environment with root or a
CI runner with container tooling, and the image configuration must be
validated before any ISO is produced. See `docs/DECISIONS.md`.
