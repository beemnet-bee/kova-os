# Kova applications

This area contains the Kova system applications. None exist yet; they are
built in phase 4 of the roadmap:

| Application          | Identifier                  | Purpose                                      |
|----------------------|-----------------------------|----------------------------------------------|
| Kova Files           | `org.kovaos.Files`          | File browsing, search, copy, move, trash     |
| Kova Store           | `org.kovaos.Store`          | Flatpak application discovery and installation |
| Kova Settings        | `org.kovaos.Settings`       | Appearance, display, network, sound, power, privacy, updates |
| Kova Welcome         | `org.kovaos.Welcome`        | First-boot setup                             |
| Kova Terminal        | `org.kovaos.Terminal`       | Terminal using an established backend        |
| Kova System Monitor  | `org.kovaos.SystemMonitor`  | CPU, memory, storage, network, processes     |

Each application depends on `Kova.Ui` (the design system), never on the
shell, and is built with the same CMake presets as the rest of the project.
Status is tracked in `docs/STATUS.md`.
