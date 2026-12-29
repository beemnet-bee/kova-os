// Kova OS - file operations helper for Kova Files.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QVariantMap>

namespace Kova {

class FileSystemHelper : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

public:
    explicit FileSystemHelper(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    //! Storage statistics for the volume holding `path`.
    Q_INVOKABLE QVariantMap storageInfo(const QString& path) const;
    //! True when a file or directory exists.
    Q_INVOKABLE bool exists(const QString& path) const;
    Q_INVOKABLE bool makeDirectory(const QString& path);
    //! Removes empty directories or files (never a recursive tree).
    Q_INVOKABLE bool remove(const QString& path);
    Q_INVOKABLE bool rename(const QString& from, const QString& to);
    //! Opens the path with the system's default application.
    Q_INVOKABLE bool open(const QUrl& url) const;
    //! Moves a file into the user's trash directory (the desktop Recycle
    //! Bin), keeping the name unique. Returns false when no trash exists.
    Q_INVOKABLE bool moveToTrash(const QString& path);
};

}  // namespace Kova
