// Kova OS - model of installed applications.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include "desktopentry.h"
#include "iconlocator.h"

#include <QAbstractListModel>
#include <QQmlEngine>
#include <QStringList>
#include <QUrl>

namespace Kova {

//! Lists applications from the freedesktop `*.desktop` files installed on the
//! system and launches them. The shell never invents entries: if nothing is
//! installed, the model is empty.
class AppModel : public QAbstractListModel {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    Q_PROPERTY(QStringList additionalDirectories READ additionalDirectories WRITE setAdditionalDirectories
                   NOTIFY additionalDirectoriesChanged)
    Q_PROPERTY(QStringList recentApps READ recentApps NOTIFY recentAppsChanged)
    Q_PROPERTY(QString lastError READ lastError NOTIFY lastErrorChanged)

public:
    enum Roles {
        AppIdRole = Qt::UserRole + 1,
        NameRole,
        GenericNameRole,
        CommentRole,
        IconRole,
        IconPathRole,
        CategoriesRole,
        FileNameRole
    };

    explicit AppModel(QObject* parent = nullptr);

    //! One application model per engine.
    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    int count() const { return static_cast<int>(m_entries.size()); }
    QStringList additionalDirectories() const { return m_additionalDirectories; }
    void setAdditionalDirectories(const QStringList& directories);
    QStringList recentApps() const { return m_recent; }
    QString lastError() const { return m_lastError; }

    //! Re-reads the application directories. Also used after the store
    //! installs or removes an application.
    Q_INVOKABLE void refresh();

    Q_INVOKABLE int indexOf(const QString& appId) const;
    //! True when `appId` is installed and displayable.
    Q_INVOKABLE bool contains(const QString& appId) const { return indexOf(appId) >= 0; }
    //! Properties of one application keyed by role name.
    Q_INVOKABLE QVariantMap app(const QString& appId) const;
    //! Properties of the application at `row`, keyed by role name.
    Q_INVOKABLE QVariantMap at(int row) const;
    //! Resolves the default handler for a MIME type or URI scheme such as
    //! "x-scheme-handler/http" from the user's mimeapps.list.
    Q_INVOKABLE QString defaultHandler(const QString& mimeType) const;

    //! Starts the application detached. Returns false and sets lastError
    //! when the application cannot be launched.
    Q_INVOKABLE bool launch(const QString& appId);

    //! Directories scanned by default ($XDG_DATA_* applications directories).
    static QStringList defaultDirectories();

Q_SIGNALS:
    void countChanged();
    void additionalDirectoriesChanged();
    void recentAppsChanged();
    void lastErrorChanged();
    void launched(const QString& appId);

private:
    void setError(const QString& message);
    void loadRecents();
    void saveRecents();

    QList<DesktopEntry> m_entries;
    IconLocator m_locator;
    QStringList m_additionalDirectories;
    QStringList m_recent;
    QString m_lastError;
};

}  // namespace Kova
