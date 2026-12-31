# RPM spec for the Kova OS desktop shell and session.
# Built from the staged installation tree produced by the CI build job.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

Name:           kova-desktop
Version:        0.2.0
Release:        1%{?dist}
Summary:        Kova OS desktop shell and session
License:        GPL-3.0-or-later
URL:            https://github.com/beemnet-bee/kova-os
Source0:        kova-staged.tar.gz
BuildArch:      x86_64
%define debug_package %{nil}
Requires:       qt6-qtdeclarative
Requires:       qt6-qtsvg
Requires:       qt6-qtwayland
Requires:       kwin
Requires:       sddm
Requires:       kova-apps = %{version}-%{release}

%description
The Kova OS desktop shell: top bar, launcher, dock, quick settings and
notifications, plus the Kova Wayland session (KWin compositor unmodified,
with the shell as its client) and the SDDM session entry.

%prep
%setup -c

%install
mkdir -p %{buildroot}/usr/bin %{buildroot}/usr/share/wayland-sessions
install -m 755 usr/bin/kova-shell %{buildroot}/usr/bin/kova-shell
install -m 755 usr/bin/kova-session %{buildroot}/usr/bin/kova-session
install -m 644 usr/share/wayland-sessions/kova.desktop \
    %{buildroot}/usr/share/wayland-sessions/kova.desktop

%files
/usr/bin/kova-shell
/usr/bin/kova-session
/usr/share/wayland-sessions/kova.desktop
