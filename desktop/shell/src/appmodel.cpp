// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "appmodel.h"

#include "iconlocator.h"

#include <QCollator>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QProcess>
#include <QSettings>
#include <QStandardPaths>
#include <QTextStream>

namespace Kova {

namespace {

constexpr int kMaxRecents = 8;
const QString kRecentsKey = QStringLiteral("recent/apps");
const QString kDesktopSuffix = QStringLiteral(".desktop");

//! Returns true when the entry must not be shown in Kova (NotShowIn).
//! Maps application categories to a bundled Kova app-style icon.
QString categoryIconFallback(const QStringList& categories) {
    static const QHash<QString, QString> mapping = {
        {QStringLiteral("WebBrowser"), QStringLiteral("app-browser")},
        {QStringLiteral("FileManager"), QStringLiteral("app-files")},
        {QStringLiteral("TerminalEmulator"), QStringLiteral("app-terminal")},
        {QStringLiteral("Settings"), QStringLiteral("app-settings")},
        {QStringLiteral("Audio"), QStringLiteral("app-music")},
        {QStringLiteral("Music"), QStringLiteral("app-music")},
        {QStringLiteral("Video"), QStringLiteral("app-videos")},
        {QStringLiteral("Graphics"), QStringLiteral("app-photos")},
        {QStringLiteral("Photography"), QStringLiteral("app-photos")},
        {QStringLiteral("Calendar"), QStringLiteral("app-calendar")},
        {QStringLiteral("Game"), QStringLiteral("app-game-hub")},
        {QStringLiteral("IDE"), QStringLiteral("app-code-studio")},
        {QStringLiteral("Development"), QStringLiteral("app-code-studio")},
        {QStringLiteral("InstantMessaging"), QStringLiteral("app-chat-lounge")},
        {QStringLiteral("Chat"), QStringLiteral("app-chat-lounge")},
        {QStringLiteral("Utility"), QStringLiteral("app-store")},
        {QStringLiteral("Weather"), QStringLiteral("app-weather")},
    };
    for (const QString& category : categories) {
        const auto it = mapping.constFind(category);
        if (it != mapping.constEnd())
            return QStringLiteral("qrc:/kova/icons/apps/") + it.value() + QStringLiteral(".svg");
    }
    return QString();
}

bool suppressedHere(const DesktopEntry& entry) {
    static const QStringList ourNames = {QStringLiteral("Kova"), QStringLiteral("KovaOS")};
    for (const QString& name : entry.notShowIn) {
        if (ourNames.contains(name, Qt::CaseInsensitive))
            return true;
    }
    if (!entry.onlyShowIn.isEmpty()) {
        bool found = false;
        for (const QString& name : entry.onlyShowIn)
            found = found || ourNames.contains(name, Qt::CaseInsensitive);
        if (!found)
            return true;
    }
    return false;
}

}  // namespace

AppModel::AppModel(QObject* parent) : QAbstractListModel(parent) {
    loadRecents();
    refresh();
}

QObject* AppModel::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* model = new AppModel(engine);
    QQmlEngine::setObjectOwnership(model, QQmlEngine::CppOwnership);
    return model;
}

QStringList AppModel::defaultDirectories() {
    QStringList directories;
    const QStringList locations = QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation);
    for (const QString& location : locations) {
        if (QDir(location).exists() && !directories.contains(location))
            directories << location;
    }
    return directories;
}

void AppModel::setError(const QString& message) {
    if (message == m_lastError)
        return;
    m_lastError = message;
    Q_EMIT lastErrorChanged();
}

void AppModel::loadRecents() {
    QSettings settings;
    m_recent = settings.value(kRecentsKey).toStringList();
}

void AppModel::saveRecents() {
    QSettings settings;
    settings.setValue(kRecentsKey, m_recent);
}

void AppModel::setAdditionalDirectories(const QStringList& directories) {
    if (directories == m_additionalDirectories)
        return;
    m_additionalDirectories = directories;
    Q_EMIT additionalDirectoriesChanged();
    refresh();
}

void AppModel::refresh() {
    QList<DesktopEntry> entries;
    QStringList directories = defaultDirectories() + m_additionalDirectories;
    directories.removeDuplicates();

    const QStringList languages = QLocale::system().uiLanguages();
    for (const QString& directory : std::as_const(directories)) {
        const QFileInfoList files = QDir(directory).entryInfoList({QStringLiteral("*.desktop")},
                                                                  QDir::Files | QDir::Readable, QDir::Name);
        for (const QFileInfo& file : files) {
            const auto entry = DesktopEntryParser::parseFile(file.absoluteFilePath(), languages);
            if (entry && entry->shouldDisplay() && !suppressedHere(*entry))
                entries << *entry;
        }
    }

    // A user's entry overrides a system entry with the same id.
    QHash<QString, int> byId;
    for (int i = 0; i < entries.size(); ++i) {
        const QString id = entries.at(i).id;
        if (!byId.contains(id))
            byId.insert(id, i);
    }
    QList<DesktopEntry> unique;
    for (auto it = byId.cbegin(); it != byId.cend(); ++it) unique << entries.at(it.value());

    QCollator collator(QLocale::system());
    std::sort(unique.begin(), unique.end(), [&](const DesktopEntry& a, const DesktopEntry& b) {
        return collator.compare(a.name, b.name) < 0;
    });

    beginResetModel();
    m_entries = unique;
    endResetModel();
    Q_EMIT countChanged();
}

int AppModel::rowCount(const QModelIndex& parent) const {
    return parent.isValid() ? 0 : static_cast<int>(m_entries.size());
}

QHash<int, QByteArray> AppModel::roleNames() const {
    return {
        {AppIdRole, QByteArrayLiteral("appId")},
        {NameRole, QByteArrayLiteral("name")},
        {GenericNameRole, QByteArrayLiteral("genericName")},
        {CommentRole, QByteArrayLiteral("comment")},
        {IconRole, QByteArrayLiteral("icon")},
        {IconPathRole, QByteArrayLiteral("iconPath")},
        {CategoriesRole, QByteArrayLiteral("categories")},
        {FileNameRole, QByteArrayLiteral("fileName")},
    };
}

QVariant AppModel::data(const QModelIndex& index, int role) const {
    if (!index.isValid() || index.row() < 0 || index.row() >= m_entries.size())
        return {};
    const DesktopEntry& entry = m_entries.at(index.row());
    switch (role) {
        case AppIdRole:
            return entry.id;
        case NameRole:
            return entry.name;
        case GenericNameRole:
            return entry.genericName;
        case CommentRole:
            return entry.comment;
        case IconRole:
            return entry.icon;
        case IconPathRole: {
            const QString path = m_locator.locate(entry.icon);
            if (!path.isEmpty())
                return QUrl::fromLocalFile(path);
            // Applications without a usable icon get a colorful Kova tile
            // that matches their category instead of a bare letter.
            return QUrl(categoryIconFallback(entry.categories));
        }
        case CategoriesRole:
            return entry.categories;
        case FileNameRole:
            return entry.fileName;
        default:
            return {};
    }
}

int AppModel::indexOf(const QString& appId) const {
    for (int i = 0; i < m_entries.size(); ++i) {
        if (m_entries.at(i).id == appId)
            return i;
    }
    return -1;
}

QVariantMap AppModel::app(const QString& appId) const {
    QVariantMap map;
    const int row = indexOf(appId);
    if (row < 0)
        return map;
    return at(row);
}

QVariantMap AppModel::at(int row) const {
    QVariantMap map;
    if (row < 0 || row >= m_entries.size())
        return map;
    const QModelIndex idx = index(row, 0);
    const QHash<int, QByteArray> names = roleNames();
    for (auto it = names.cbegin(); it != names.cend(); ++it)
        map.insert(QString::fromLatin1(it.value()), data(idx, it.key()));
    return map;
}

QString AppModel::defaultHandler(const QString& mimeType) const {
    // The MIME database uses keys that contain "/" (x-scheme-handler/http),
    // which QSettings would split into groups, so the file is read directly.
    QFile file(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) +
               QStringLiteral("/mimeapps.list"));
    if (!file.open(QIODevice::ReadOnly))
        return {};
    bool inGroup = false;
    const QString prefix = mimeType + QLatin1Char('=');
    QTextStream in(&file);
    while (!in.atEnd()) {
        const QString line = in.readLine().trimmed();
        if (line.startsWith(QLatin1Char('['))) {
            inGroup = line == QLatin1String("[Default Applications]");
            continue;
        }
        if (!inGroup || !line.startsWith(prefix))
            continue;
        const QString handler = line.mid(prefix.size()).split(QLatin1Char(';')).first().trimmed();
        if (handler.endsWith(kDesktopSuffix) && contains(handler.chopped(kDesktopSuffix.size())))
            return handler.chopped(kDesktopSuffix.size());
    }
    return {};
}

bool AppModel::launch(const QString& appId) {
    const int row = indexOf(appId);
    if (row < 0) {
        setError(tr("No installed application has the id \"%1\".").arg(appId));
        return false;
    }
    const DesktopEntry entry = m_entries.at(row);

    if (entry.terminal) {
        setError(tr("\"%1\" must run in a terminal, which the shell cannot open yet.").arg(entry.name));
        return false;
    }
    if (!entry.tryExec.isEmpty() && QStandardPaths::findExecutable(entry.tryExec).isEmpty()) {
        setError(
            tr("\"%1\" requires the program \"%2\", which is not installed.").arg(entry.name, entry.tryExec));
        return false;
    }
    QStringList arguments =
        DesktopEntryParser::expandExec(DesktopEntryParser::splitExec(entry.exec), entry.name, entry.icon);
    if (arguments.isEmpty()) {
        setError(tr("\"%1\" does not specify how to start it.").arg(entry.name));
        return false;
    }

    const QString program = arguments.takeFirst();
    if (QStandardPaths::findExecutable(program).isEmpty() && !QFileInfo(program).isExecutable()) {
        setError(tr("The program \"%1\" used by \"%2\" is not installed.").arg(program, entry.name));
        return false;
    }

    if (!QProcess::startDetached(program, arguments, QDir::homePath())) {
        setError(tr("\"%1\" could not be started.").arg(entry.name));
        return false;
    }

    m_recent.removeAll(appId);
    m_recent.prepend(appId);
    while (m_recent.size() > kMaxRecents) m_recent.removeLast();
    saveRecents();
    Q_EMIT recentAppsChanged();
    Q_EMIT launched(appId);
    setError({});
    return true;
}

}  // namespace Kova
