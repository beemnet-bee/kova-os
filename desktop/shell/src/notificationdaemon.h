// Kova OS - org.freedesktop.Notifications server.
//
// The shell hosts the standard notification service on the session bus, so
// any application can call Notify() and the message appears in the Kova
// notification panel. Dismissing a notification in the panel emits
// NotificationClosed back to the caller.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QDBusContext>
#include <QMap>
#include <QObject>
#include <QQmlEngine>

namespace Kova {

class NotificationDaemon : public QObject, protected QDBusContext {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool ownsService READ ownsService CONSTANT)

public:
    explicit NotificationDaemon(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    //! True when this process owns the org.freedesktop.Notifications name.
    bool ownsService() const { return m_ownsService; }

    // org.freedesktop.Notifications methods (exported on the session bus).
    Q_SCRIPTABLE QStringList GetCapabilities();
    Q_SCRIPTABLE uint Notify(const QString& app_name, uint replaces_id, const QString& app_icon,
                             const QString& summary, const QString& body, const QStringList& actions,
                             const QVariantMap& hints, int expire_timeout);
    Q_SCRIPTABLE void CloseNotification(uint id);

    //! The user dismissed `id` in the panel (reason 3: closed by the user).
    Q_INVOKABLE void closedFromUi(uint id);

Q_SIGNALS:
    // org.freedesktop.Notifications signals.
    void NotificationClosed(uint id, uint reason);
    void ActionInvoked(uint id, const QString& action_key);

    //! A notification arrived over D-Bus; the panel displays it.
    void incoming(const QString& appName, const QString& summary, const QString& body,
                  const QString& variant);

private:
    uint m_nextId = 1;
    bool m_ownsService = false;
    QMap<uint, QString> m_summaries;  //!< id -> summary, for ActionInvoked targets
};

}  // namespace Kova
