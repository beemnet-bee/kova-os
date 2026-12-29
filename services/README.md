# Kova system services

Kova-owned daemons are introduced incrementally in phase 3 and reuse
existing system daemons (NetworkManager, PipeWire, UPower, logind) wherever
possible. Planned services:

| Service        | Responsibility                                              |
|----------------|-------------------------------------------------------------|
| `kova-sessiond`| Lock, unlock, logout, user switching and power actions      |
| `kova-powerd`  | Display brightness, power profiles, battery saver           |
| `kova-updated` | Update checks, staged deployments and rollback (bootc)      |
| `kova-appsd`   | Flatpak installation and updates for Kova Store             |

Rules: Rust where suitable, C++ only for Qt integration; narrow D-Bus
interfaces; Polkit for privileged operations; validated inputs; structured
errors; logging of security-relevant operations; never a generic
command-execution API. See `docs/ARCHITECTURE.md` and `docs/SECURITY.md`.
