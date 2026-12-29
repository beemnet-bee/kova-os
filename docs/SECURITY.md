# Security policy (draft)

This document will become the published security policy when Kova OS has
users. Until then it records the rules the project follows.

## Principles

- **Least privilege.** Graphical applications, including the shell, run as
  the logged-in user and never as root. Privileged operations live in
  system services.
- **Narrow interfaces.** Services expose small, purpose-specific D-Bus
  interfaces. No service offers generic command execution. Every input is
  validated; errors are structured and logged.
- **Authorization.** Privileged operations require Polkit authorization
  appropriate to their risk; destructive operations always require an
  explicit administrator or user confirmation.
- **Isolation.** Third-party applications are distributed as Flatpaks and
  run in their sandboxes.
- **Authentication.** Kova OS uses the operating system's authentication
  (PAM through logind and the session service). The desktop never stores
  passwords and never implements its own authentication scheme.
- **Updates.** Release artifacts are signed, update sources are
  authenticated, and an update is only reported successful after the new
  deployment has been verified. Rollback is always available.
- **Secure Boot.** Boot artifacts are compatible with Secure Boot where the
  hardware supports it.
- **Secrets.** No secret is committed to the repository. Signing keys live
  only in protected CI variables or hardware tokens.
- **Privacy.** No telemetry by default. Optional cloud features require
  explicit permission. Diagnostic reporting is opt-in. There is no hidden
  background processing of user data.

## What is not implemented yet

Signing infrastructure, Secure Boot integration, the sandboxed application
runtime, the firewall integration and audit logging are planned for phases
5–7. Until then Kova OS must be treated as development software and not
installed on a production machine.

## Reporting a vulnerability

Until a dedicated address exists, please report suspected vulnerabilities
through a private GitHub security advisory on the project repository rather
than a public issue. Include the affected component, the steps to reproduce
and the impact.
