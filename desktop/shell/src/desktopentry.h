// Kova OS - desktop entry parsing (freedesktop.org desktop entry specification).
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QString>
#include <QStringList>

#include <optional>

namespace Kova {

//! One parsed `*.desktop` file of Type=Application.
struct DesktopEntry {
    QString id;        //!< file name without the ".desktop" suffix
    QString fileName;  //!< absolute path
    QString name;
    QString genericName;
    QString comment;
    QString icon;
    QString exec;
    QString tryExec;
    QStringList categories;
    QStringList onlyShowIn;
    QStringList notShowIn;
    bool hidden = false;
    bool noDisplay = false;
    bool terminal = false;

    bool shouldDisplay() const { return !hidden && !noDisplay && !exec.isEmpty(); }
};

class DesktopEntryParser {
public:
    //! Parses an application entry. `languages` are UI languages in BCP 47
    //! form (for example "en-US", "en") used to pick localized values.
    //! Returns nullopt for unreadable files, other types, or invalid entries.
    static std::optional<DesktopEntry> parseFile(const QString& filePath, const QStringList& languages);
    static std::optional<DesktopEntry> parse(const QByteArray& data, const QString& filePath,
                                             const QStringList& languages);

    //! Splits an Exec string into arguments (quotes and escapes handled).
    static QStringList splitExec(const QString& exec);

    //! Removes field codes from an argument list and substitutes the ones
    //! that depend on the entry (%c -> name, %i -> "--icon <icon>").
    static QStringList expandExec(const QStringList& arguments, const QString& name, const QString& icon);
};

}  // namespace Kova
