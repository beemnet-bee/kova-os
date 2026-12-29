// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "bluetoothclient.h"

#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusInterface>
#include <QDBusObjectPath>
#include <QDBusReply>
#include <QQmlEngine>

namespace Kova {

namespace {
const QString kService = QStringLiteral("org.bluez");
const QString kRoot = QStringLiteral("/");
}  // namespace

BluetoothClient::BluetoothClient(QObject* parent) : QObject(parent) {
    refresh();
}

QObject* BluetoothClient::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* client = new BluetoothClient(engine);
    QQmlEngine::setObjectOwnership(client, QQmlEngine::CppOwnership);
    return client;
}

void BluetoothClient::refresh() {
    QDBusConnection bus = QDBusConnection::systemBus();
    const bool connected = bus.isConnected() && bus.interface()->isServiceRegistered(kService).value();
    if (available() != connected) {
        m_available = connected;
        Q_EMIT availableChanged();
    }
    if (!connected) {
        if (qEnvironmentVariableIsSet("KOVA_SHELL_FIXTURES")) {
            // Demo mode (--fixtures): design-sample state.
            m_available = true;
            m_powered = true;
            Q_EMIT availableChanged();
            Q_EMIT stateChanged();
        }
        return;
    }

    // Find the adapter and enumerate devices through the ObjectManager.
    QDBusInterface objects(kService, kRoot, QStringLiteral("org.freedesktop.DBus.ObjectManager"), bus, this);
    const QDBusReply<QMap<QDBusObjectPath, QVariantMap>> managed =
        objects.callWithArgumentList(QDBus::Block, QStringLiteral("GetManagedObjects"), QList<QVariant>());
    if (!managed.isValid())
        return;

    const QString adapterIface = QStringLiteral("org.bluez.Adapter1");
    const QString deviceIface = QStringLiteral("org.bluez.Device1");

    QVariantList devices;
    for (auto it = managed.value().cbegin(); it != managed.value().cend(); ++it) {
        const QVariantMap& interfaces = it.value();
        if (interfaces.contains(adapterIface)) {
            m_adapterPath = it.key().path();
            const QVariantMap adapterProps = interfaces.value(adapterIface).toMap();
            m_powered = adapterProps.value(QStringLiteral("Powered")).toBool();
        } else if (interfaces.contains(deviceIface)) {
            const QVariantMap props = interfaces.value(deviceIface).toMap();
            devices.append(QVariantMap{
                {QStringLiteral("name"), props.value(QStringLiteral("Name")).toString()},
                {QStringLiteral("address"), props.value(QStringLiteral("Address")).toString()},
                {QStringLiteral("connected"), props.value(QStringLiteral("Connected")).toBool()},
                {QStringLiteral("paired"), props.value(QStringLiteral("Paired")).toBool()},
            });
        }
    }
    m_devices = devices;
    Q_EMIT stateChanged();
    Q_EMIT devicesChanged();
}

void BluetoothClient::setPowered(bool powered) {
    if (!m_available || m_adapterPath.isEmpty())
        return;
    QDBusInterface adapter(kService, m_adapterPath, QStringLiteral("org.bluez.Adapter1"),
                           QDBusConnection::systemBus(), this);
    adapter.setProperty("Powered", powered);
    refresh();
}

}  // namespace Kova
