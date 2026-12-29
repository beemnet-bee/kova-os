// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "desktopentry.h"

#include <QFile>
#include <QFileInfo>
#include <QHash>
#include <QRegularExpression>
#include <QStringList>

namespace Kova {

namespace {

QStringList valueCandidates(const QString& key, const QString& language) {
    // "en-US" -> en_US, en; "sr-Latn-RS" -> sr_Latn_RS, sr_Latn, sr
    QStringList candidates;
    const QString normalized = QString(language).replace(QLatin1Char('-'), QLatin1Char('_'));
    const QStringList parts = normalized.split(QLatin1Char('_'));
    for (int take = parts.size(); take > 0; --take)
        candidates << key + QLatin1Char('[') + parts.mid(0, take).join(QLatin1Char('_')) + QLatin1Char(']');
    return candidates;
}

QString unescape(const QString& argument) {
    // The specification only gives meaning to escaping reserved characters;
    //! other backslashes are literal.
    static const QString reserved = QStringLiteral(" \t\n\"'\\><~|&;$*?#()`");
    QString result;
    for (int i = 0; i < argument.size(); ++i) {
        const QChar ch = argument.at(i);
        if (ch == QLatin1Char('\\') && i + 1 < argument.size() && reserved.contains(argument.at(i + 1))) {
            result += argument.at(++i);
        } else {
            result += ch;
        }
    }
    return result;
}

bool isFieldCode(const QString& argument) {
    // Field codes are only meaningful as complete arguments.
    static const QStringList codes = {QStringLiteral("%f"), QStringLiteral("%F"), QStringLiteral("%u"),
                                      QStringLiteral("%U"), QStringLiteral("%d"), QStringLiteral("%D"),
                                      QStringLiteral("%n"), QStringLiteral("%N"), QStringLiteral("%v"),
                                      QStringLiteral("%m")};
    return codes.contains(argument);
}

}  // namespace

std::optional<DesktopEntry> DesktopEntryParser::parseFile(const QString& filePath,
                                                          const QStringList& languages) {
    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly))
        return std::nullopt;
    return parse(file.readAll(), filePath, languages);
}

std::optional<DesktopEntry> DesktopEntryParser::parse(const QByteArray& data, const QString& filePath,
                                                      const QStringList& languages) {
    QString text = QString::fromUtf8(data);
    if (text.startsWith(QChar(0xFEFF)))
        text.remove(0, 1);  // UTF-8 byte order mark

    QHash<QString, QString> values;
    bool inMainGroup = false;
    bool seenMainGroup = false;
    const QStringList lines = text.split(QRegularExpression(QStringLiteral("\\r\\n|\\n|\\r")));
    for (const QString& line : lines) {
        const QString trimmed = line.trimmed();
        if (trimmed.isEmpty() || trimmed.startsWith(QLatin1Char('#')))
            continue;
        if (trimmed.startsWith(QLatin1Char('['))) {
            const int end = trimmed.indexOf(QLatin1Char(']'));
            const QString group = end > 0 ? trimmed.mid(1, end - 1) : QString();
            inMainGroup = group == QLatin1String("Desktop Entry");
            seenMainGroup = seenMainGroup || inMainGroup;
            continue;
        }
        if (!inMainGroup)
            continue;
        const int equals = trimmed.indexOf(QLatin1Char('='));
        if (equals <= 0)
            continue;
        values.insert(trimmed.left(equals).trimmed(), trimmed.mid(equals + 1));
    }
    if (!seenMainGroup)
        return std::nullopt;

    // Localized value: the most specific matching UI language wins, then the
    // plain key.
    const auto pick = [&](const QString& key) -> QString {
        for (const QString& language : languages) {
            const QStringList candidates = valueCandidates(key, language);
            for (const QString& candidate : candidates) {
                if (values.contains(candidate))
                    return values.value(candidate);
            }
        }
        return values.value(key);
    };

    if (pick(QStringLiteral("Type")) != QLatin1String("Application"))
        return std::nullopt;

    DesktopEntry entry;
    entry.fileName = filePath;
    entry.id = QFileInfo(filePath).completeBaseName();
    entry.name = pick(QStringLiteral("Name"));
    entry.genericName = pick(QStringLiteral("GenericName"));
    entry.comment = pick(QStringLiteral("Comment"));
    entry.icon = pick(QStringLiteral("Icon"));
    entry.exec = pick(QStringLiteral("Exec"));
    entry.tryExec = pick(QStringLiteral("TryExec"));
    entry.categories = pick(QStringLiteral("Categories")).split(QLatin1Char(';'), Qt::SkipEmptyParts);
    entry.onlyShowIn = pick(QStringLiteral("OnlyShowIn")).split(QLatin1Char(';'), Qt::SkipEmptyParts);
    entry.notShowIn = pick(QStringLiteral("NotShowIn")).split(QLatin1Char(';'), Qt::SkipEmptyParts);
    entry.hidden = pick(QStringLiteral("Hidden")) == QLatin1String("true");
    entry.noDisplay = pick(QStringLiteral("NoDisplay")) == QLatin1String("true");
    entry.terminal = pick(QStringLiteral("Terminal")) == QLatin1String("true");
    if (entry.name.isEmpty())
        return std::nullopt;  // Name is required
    return entry;
}

QStringList DesktopEntryParser::splitExec(const QString& exec) {
    QStringList arguments;
    QString current;
    bool inQuotes = false;
    bool started = false;
    for (int i = 0; i < exec.size(); ++i) {
        const QChar ch = exec.at(i);
        if (ch == QLatin1Char('\\') && i + 1 < exec.size()) {
            current += ch;
            current += exec.at(++i);
            started = true;
        } else if (ch == QLatin1Char('"')) {
            inQuotes = !inQuotes;
            started = true;
        } else if (ch.isSpace() && !inQuotes) {
            if (started) {
                arguments << unescape(current);
                current.clear();
                started = false;
            }
        } else {
            current += ch;
            started = true;
        }
    }
    if (started)
        arguments << unescape(current);
    return arguments;
}

QStringList DesktopEntryParser::expandExec(const QStringList& arguments, const QString& name,
                                           const QString& icon) {
    QStringList result;
    for (const QString& argument : arguments) {
        if (argument == QLatin1String("%%")) {
            result << QStringLiteral("%");
        } else if (argument == QLatin1String("%c")) {
            if (!name.isEmpty())
                result << name;
        } else if (argument == QLatin1String("%i")) {
            if (!icon.isEmpty()) {
                result << QStringLiteral("--icon") << icon;
            }
        } else if (!isFieldCode(argument)) {
            result << argument;
        }
    }
    return result;
}

}  // namespace Kova
