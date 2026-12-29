// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "iconlocator.h"

#include <QDir>
#include <QFileInfo>
#include <QQmlEngine>
#include <QStandardPaths>

namespace Kova {

namespace {

const QStringList kThemes = {QStringLiteral("hicolor")};
const QStringList kSizes = {QStringLiteral("scalable"), QStringLiteral("512x512"), QStringLiteral("256x256"),
                            QStringLiteral("128x128"),  QStringLiteral("96x96"),   QStringLiteral("64x64"),
                            QStringLiteral("48x48"),    QStringLiteral("32x32"),   QStringLiteral("24x24"),
                            QStringLiteral("16x16")};
const QStringList kExtensions = {QStringLiteral("svg"), QStringLiteral("png"), QStringLiteral("svgz"),
                                 QStringLiteral("xpm")};

}  // namespace

IconLocator::IconLocator(QObject* parent)
    : QObject(parent), m_searchDirectories(defaultSearchDirectories()) {}

QObject* IconLocator::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* locator = new IconLocator(engine);
    QQmlEngine::setObjectOwnership(locator, QQmlEngine::CppOwnership);
    return locator;
}

QStringList IconLocator::defaultSearchDirectories() {
    QStringList directories;
    const QString dataHome = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (!dataHome.isEmpty())
        directories << dataHome + QStringLiteral("/icons");

    const QString dataDirs =
        qEnvironmentVariable("XDG_DATA_DIRS", QStringLiteral("/usr/local/share:/usr/share"));
    const auto parts = dataDirs.split(QLatin1Char(':'), Qt::SkipEmptyParts);
    for (const QString& part : parts) {
        const QString root = QDir::cleanPath(part);
        if (root != dataHome)
            directories << root + QStringLiteral("/icons");
    }
    directories.removeDuplicates();
    return directories;
}

void IconLocator::setSearchDirectories(const QStringList& directories) {
    if (directories == m_searchDirectories)
        return;
    m_searchDirectories = directories;
    Q_EMIT searchDirectoriesChanged();
}

QString IconLocator::locate(const QString& name, int size) const {
    if (name.isEmpty())
        return {};

    if (QDir::isAbsolutePath(name) && QFileInfo::exists(name))
        return name;

    // Prefer the requested size, then fall back to other sizes.
    QStringList sizes;
    sizes << QStringLiteral("%1x%1").arg(size);
    for (const QString& candidate : kSizes) {
        if (!sizes.contains(candidate))
            sizes << candidate;
    }

    for (const QString& root : m_searchDirectories) {
        for (const QString& theme : kThemes) {
            for (const QString& sizeDir : sizes) {
                for (const QString& extension : kExtensions) {
                    const QString path = root + QLatin1Char('/') + theme + QLatin1Char('/') + sizeDir +
                                         QStringLiteral("/apps/") + name + QLatin1Char('.') + extension;
                    if (QFileInfo::exists(path))
                        return path;
                }
            }
        }
        // Legacy flat location.
        for (const QString& extension : kExtensions) {
            const QString path = root + QStringLiteral("/../pixmaps/") + name + QLatin1Char('.') + extension;
            if (QFileInfo::exists(path))
                return QDir::cleanPath(path);
        }
    }
    return {};
}

}  // namespace Kova
