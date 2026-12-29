// Kova OS - application icon lookup.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QStringList>

namespace Kova {

//! Resolves an application's `Icon` value to an image file.
//!
//! Supports absolute paths, the "hicolor" fallback theme (which freedesktop
//! recommends every application install into) and the legacy pixmaps
//! directory. Full icon-theme inheritance is added with the settings
//! application; until then icons only available in another theme are not found.
class IconLocator : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QStringList searchDirectories READ searchDirectories WRITE setSearchDirectories NOTIFY
                   searchDirectoriesChanged)

public:
    explicit IconLocator(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    QStringList searchDirectories() const { return m_searchDirectories; }
    void setSearchDirectories(const QStringList& directories);

    //! Returns the path of the best icon for `name`, or an empty string.
    Q_INVOKABLE QString locate(const QString& name, int size = 48) const;

    //! Directories that hold icon theme roots (each contains <theme>/<size>/apps).
    static QStringList defaultSearchDirectories();

Q_SIGNALS:
    void searchDirectoriesChanged();

private:
    QStringList m_searchDirectories;
};

}  // namespace Kova
