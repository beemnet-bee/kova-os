// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "notificationdaemon.h"

#include <QDBusConnection>
#include <QDBusConnectionInterface>

namespace Kova {

NotificationDaemon::NotificationDaemon(QObject* parent) : QObject(parent) {
    QDBusConnection bus = QDBusConnection::sessionBus();
    if (!bus.isConnected())
        return;
    // Exporting all contents publishes the slots as D-Bus methods with
    // introspection generated from the moc metadata.
    bus.registerObject(QStringLiteral("/org/freedesktop/Notifications"), this,
                       QDBusConnection::ExportAllContents);
    bus.interface()->registerService(QStringLiteral("org.freedesktop.Notifications"));
    m_ownsService =
        bus.interface()->isServiceRegistered(QStringLiteral("org.freedesktop.Notifications")).value();
}

QObject* NotificationDaemon::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* daemon = new NotificationDaemon(engine);
    QQmlEngine::setObjectOwnership(daemon, QQmlEngine::CppOwnership);
    return daemon;
}

QStringList NotificationDaemon::GetCapabilities() {
    return {QStringLiteral("actions"), QStringLiteral("body"), QStringLiteral("body-markup"),
            QStringLiteral("icon-static")};
}

uint NotificationDaemon::Notify(const QString& app_name, uint replaces_id, const QString& app_icon,
                                const QString& summary, const QString& body, const QStringList& actions,
                                const QVariantMap& hints, int expire_timeout) {
    Q_UNUSED(app_icon)
    Q_UNUSED(actions)
    Q_UNUSED(hints)
    Q_UNUSED(expire_timeout)

    uint id = replaces_id;
    if (id == 0 || !m_summaries.contains(id))
        id = m_nextId++;
    m_summaries.insert(id, summary);

    // Body markup is shown as plain text; the panel keeps the message intact.
    Q_EMIT incoming(app_name.isEmpty() ? QStringLiteral("Application") : app_name, summary, body,
                    QStringLiteral("update"));
    return id;
}

void NotificationDaemon::CloseNotification(uint id) {
    if (!m_summaries.contains(id))
        return;
    m_summaries.remove(id);
    Q_EMIT NotificationClosed(id, 3);  // 3: closed by the calling application
}

void NotificationDaemon::closedFromUi(uint id) {
    if (!m_summaries.contains(id))
        return;
    m_summaries.remove(id);
    Q_EMIT NotificationClosed(id, 2);  // 2: dismissed by the user
}

}  // namespace Kova
