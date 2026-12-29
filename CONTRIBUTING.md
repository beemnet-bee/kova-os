# Contributing to Kova OS

Thank you for helping build Kova OS. These rules keep the project honest and
maintainable; they apply to every change.

## Ground rules

1. **Never claim a feature is complete without testing it.** Every change
   that adds behaviour adds a test or a documented manual check.
2. **Never replace functionality with a visual placeholder.** If a control
   cannot work yet, it must say so (the shell shows "not available" states)
   and be listed as a prototype in `docs/STATUS.md`.
3. **Never hardcode system information.** Read it from the operating system.
   If it cannot be read, show that it is unavailable.
4. **Never run privileged commands from the desktop.** Privileged work goes
   through a narrow D-Bus interface guarded by Polkit.
5. **Never hide failures.** Errors are reported to the user and logged.
6. **Never invent APIs.** Verify that a library supports what you assume.
7. **Never ignore compiler errors or failing tests.**
8. **Never create monolithic files.** Keep components small and documented.
9. **Record architectural decisions** in `docs/DECISIONS.md`.
10. **Preserve working functionality** when you change something; run the
    test suite before you finish.

## Workflow

1. Pick up the next milestone from `docs/STATUS.md`.
2. Create a branch, make the change, and keep commits focused.
3. Format C++ with `./scripts/format.sh`.
4. Build and test: `./scripts/build.sh && ./scripts/test.sh`.
5. For user interface changes, run `./scripts/screenshot.sh` and inspect the
   renders.
6. Update `docs/STATUS.md` so the next contributor knows what is done.

## Commit messages

Use a short summary line in the imperative mood, optionally followed by a
paragraph explaining why. Reference the milestone, for example
`desktop: list installed applications in the launcher (M2.1)`.

## Code style

- C++20, formatted with `clang-format` using the repository `.clang-format`.
- QML: 4-space indentation, one property per line, `Theme` tokens instead of
  literal colours or sizes.
- Python for tooling; Bash for system scripts, checked with `shellcheck`
  where available.
- Every source file starts with a short description and the SPDX license
  identifier (`GPL-3.0-or-later`).

## Reporting security issues

Please follow [docs/SECURITY.md](docs/SECURITY.md).
