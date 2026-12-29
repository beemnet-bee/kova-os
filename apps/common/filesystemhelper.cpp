// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "filesystemhelper.h"

#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QQmlEngine>
#include <QStandardPaths>
#include <sys/statvfs.h>

namespace Kova {

FileSystemHelper::FileSystemHelper(QObject* parent) : QObject(parent) {}

QObject* FileSystemHelper::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* helper = new FileSystemHelper(engine);
    QQmlEngine::setObjectOwnership(helper, QQmlEngine::CppOwnership);
    return helper;
}

QVariantMap FileSystemHelper::storageInfo(const QString& path) const {
    struct statvfs fs;
    const QByteArray volume = QFileInfo(path).canonicalFilePath().toUtf8();
    QVariantMap map;
    if (::statvfs(volume.isEmpty() ? path.toUtf8().constData() : volume.constData(), &fs) != 0 ||
        fs.f_blocks == 0)
        return map;
    const qulonglong total = static_cast<qulonglong>(fs.f_blocks * fs.f_frsize);
    const qulonglong freeBytes = static_cast<qulonglong>(fs.f_bfree * fs.f_frsize);
    map.insert(QStringLiteral("totalGb"), total >> 30);
    map.insert(QStringLiteral("freeGb"), freeBytes >> 30);
    map.insert(QStringLiteral("usedGb"), (total - freeBytes) >> 30);
    map.insert(QStringLiteral("percent"), qBound(0.0, (total - freeBytes) * 100.0 / total, 100.0));
    return map;
}

bool FileSystemHelper::exists(const QString& path) const {
    return QFileInfo::exists(path);
}

bool FileSystemHelper::makeDirectory(const QString& path) {
    return QDir().mkpath(path);
}

bool FileSystemHelper::remove(const QString& path) {
    QFileInfo info(path);
    if (info.isDir())
        return QDir(path).rmdir(path);  // empty directories only, by design
    return QFile::remove(path);
}

bool FileSystemHelper::rename(const QString& from, const QString& to) {
    if (QFileInfo::exists(to))
        return false;
    return QFile::rename(from, to);
}

bool FileSystemHelper::open(const QUrl& url) const {
    return QDesktopServices::openUrl(url);
}

bool FileSystemHelper::moveToTrash(const QString& path) {
    // The freedesktop trash specification: ~/.local/share/Trash/files with a
    // matching info/<name>.trashinfo record.
    const QString trashRoot = QStandardPaths::writableLocation(QStandardPaths::HomeLocation)
        + QStringLiteral("/.local/share/Trash");
    QDir filesDir(trashRoot + QStringLiteral("/files"));
    QDir infoDir(trashRoot + QStringLiteral("/info"));
    if (!filesDir.exists() && !QDir().mkpath(filesDir.absolutePath()))
        return false;
    if (!infoDir.exists() && !QDir().mkpath(infoDir.absolutePath()))
        return false;

    const QFileInfo info(path);
    QString target = filesDir.filePath(info.fileName());
    int counter = 1;
    while (QFileInfo::exists(target)) {
        const QString base = info.completeBaseName();
        const QString suffix = info.suffix();
        target = filesDir.filePath(QStringLiteral("%1.%2.%3").arg(base).arg(counter++)
                                   + (suffix.isEmpty() ? QString() : QStringLiteral(".") + suffix));
    }
    if (!QFile::rename(path, target))
        return false;

    QFile record(infoDir.filePath(QFileInfo(target).fileName() + QStringLiteral(".trashinfo")));
    if (record.open(QIODevice::WriteOnly | QIODevice::Text)) {
        QTextStream stream(&record);
        stream << "[Trash Info]\nPath="
               << QString::fromUtf8(QUrl::fromLocalFile(info.absoluteFilePath()).toEncoded())
               << "\nDeletionDate=" << QDateTime::currentDateTime().toString(Qt::ISODate) << "\n";
    }
    return true;
}

}  // namespace Kova
