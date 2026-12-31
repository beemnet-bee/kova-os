# RPM spec for the Kova applications (Settings, Files, Terminal, System
# Monitor, Store, Welcome) and their desktop integration.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

Name:           kova-apps
Version:        0.2.0
Release:        1%{?dist}
Summary:        Applications for the Kova OS desktop
License:        GPL-3.0-or-later
URL:            https://github.com/beemnet-bee/kova-os
Source0:        kova-staged.tar.gz
BuildArch:      x86_64
%define debug_package %{nil}
Requires:       qt6-qtdeclarative
Requires:       qt6-qtsvg

%description
The Kova applications: Settings, Files, Terminal, System Monitor, Store
and the first-run Welcome guide, with their desktop entries, icons and the
Welcome autostart file.

%prep
%setup -c

%install
mkdir -p %{buildroot}/usr/bin \
    %{buildroot}/usr/share/applications \
    %{buildroot}/usr/share/icons/hicolor/scalable/apps \
    %{buildroot}/etc/xdg/autostart
for app in settings files terminal systemmonitor store welcome; do
    install -m 755 usr/bin/kova-$app %{buildroot}/usr/bin/kova-$app
    install -m 644 usr/share/applications/org.kovaos.$app.desktop \
        %{buildroot}/usr/share/applications/org.kovaos.$app.desktop
    install -m 644 usr/share/icons/hicolor/scalable/apps/org.kovaos.$app.svg \
        %{buildroot}/usr/share/icons/hicolor/scalable/apps/org.kovaos.$app.svg
done
install -m 644 etc/xdg/autostart/org.kovaos.welcome.desktop \
    %{buildroot}/etc/xdg/autostart/org.kovaos.welcome.desktop

%files
/usr/bin/kova-settings
/usr/bin/kova-files
/usr/bin/kova-terminal
/usr/bin/kova-systemmonitor
/usr/bin/kova-store
/usr/bin/kova-welcome
/usr/share/applications/org.kovaos.settings.desktop
/usr/share/applications/org.kovaos.files.desktop
/usr/share/applications/org.kovaos.terminal.desktop
/usr/share/applications/org.kovaos.systemmonitor.desktop
/usr/share/applications/org.kovaos.store.desktop
/usr/share/applications/org.kovaos.welcome.desktop
/usr/share/icons/hicolor/scalable/apps/org.kovaos.settings.svg
/usr/share/icons/hicolor/scalable/apps/org.kovaos.files.svg
/usr/share/icons/hicolor/scalable/apps/org.kovaos.terminal.svg
/usr/share/icons/hicolor/scalable/apps/org.kovaos.systemmonitor.svg
/usr/share/icons/hicolor/scalable/apps/org.kovaos.store.svg
/usr/share/icons/hicolor/scalable/apps/org.kovaos.welcome.svg
/etc/xdg/autostart/org.kovaos.welcome.desktop
