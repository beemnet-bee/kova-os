// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "shellsetup.h"

#include "wallpaperprovider.h"

#include <QCoreApplication>
#include <QQmlEngine>
#include <QQuickStyle>

namespace Kova {
namespace ShellSetup {

void earlyInit() {
    QCoreApplication::setOrganizationName(QStringLiteral("Kova OS"));
    // Reverse-DNS style identifier for the project; replaced by a real
    // domain once one is registered for the project.
    QCoreApplication::setOrganizationDomain(QStringLiteral("org.kovaos"));
    QCoreApplication::setApplicationName(QStringLiteral("kova-shell"));

    // The shell draws its own controls with the Kova design system; the Basic
    // style keeps Qt Quick Controls free of platform-specific styling.
    QQuickStyle::setStyle(QStringLiteral("Basic"));
}

void prepareEngine(QQmlEngine& engine) {
    const QString provider = QString::fromLatin1(WallpaperProvider::kProviderId);
    if (!engine.imageProvider(provider))
        engine.addImageProvider(provider, new WallpaperProvider);
}

}  // namespace ShellSetup

ShellRegistration::ShellRegistration(QObject* parent) : QObject(parent) {}

void ShellRegistration::componentComplete() {
    QQmlEngine* engine = qmlEngine(this);
    const QString provider = QString::fromLatin1(WallpaperProvider::kProviderId);
    if (engine && !engine->imageProvider(provider))
        engine->addImageProvider(provider, new WallpaperProvider);
}

}  // namespace Kova
