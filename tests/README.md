# Tests

- `unit/cpp/` — Qt Test unit tests for the shell's C++ services (desktop
  entry parsing, time formatting, the application model, icon lookup,
  system information, image providers).
- `unit/qml/` — Qt Quick Test component tests for the design system and the
  shell (tokens, panel state, launcher, quick settings, glass panels).
- `fixtures/` — sample desktop entries and power-supply data used by the
  tests and by `kova-shell --fixtures`.

Run everything with `./scripts/test.sh` (CTest, `dev` preset). Integration
and system tests (D-Bus, boot, installer, rollback) are added with their
phases.
