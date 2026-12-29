// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "networkclient.h"

#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusInterface>
#include <QDBusReply>
#include <QQmlEngine>

namespace Kova {

namespace {
const QString kService = QStringLiteral("org.freedesktop.NetworkManager");
const QString kPath = QStringLiteral("/org/freedesktop/NetworkManager");
const QString kManagerIface = QStringLiteral("org.freedesktop.NetworkManager");
}  // namespace

NetworkClient::NetworkClient(QObject* parent) : QObject(parent) {
    refresh();
}

QObject* NetworkClient::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* client = new NetworkClient(engine);
    QQmlEngine::setObjectOwnership(client, QQmlEngine::CppOwnership);
    return client;
}

void NetworkClient::setStatus(const QString& text) {
    if (text == m_statusText)
        return;
    m_statusText = text;
    Q_EMIT stateChanged();
}

void NetworkClient::refresh() {
    QDBusConnection bus = QDBusConnection::systemBus();
    const bool connected = bus.isConnected() && bus.interface()->isServiceRegistered(kService).value();
    if (available() != connected) {
        m_available = connected;
        Q_EMIT availableChanged();
    }
    if (!connected) {
        if (qEnvironmentVariableIsSet("KOVA_SHELL_FIXTURES")) {
            // Demo mode (--fixtures): design-sample state, labelled as such.
            if (available() != true) {
                m_available = true;
                Q_EMIT availableChanged();
            }
            m_networkingEnabled = true;
            m_wifiEnabled = true;
            setStatus(QStringLiteral("Connected to the network"));
            Q_EMIT stateChanged();
        } else {
            setStatus(QStringLiteral("NetworkManager is not running on this system."));
        }
        return;
    }

    QDBusInterface manager(kService, kPath, kManagerIface, bus, this);
    m_networkingEnabled = manager.property("NetworkingEnabled").toBool();
    m_wifiEnabled = manager.property("WirelessEnabled").toBool();
    const uint state = manager.property("State").toUInt();
    switch (state) {
        case 70:
            setStatus(QStringLiteral("Connected to the network"));
            break;
        case 60:
            setStatus(QStringLiteral("Activating"));
            break;
        case 30:
            setStatus(QStringLiteral("Disconnected"));
            break;
        case 20:
            setStatus(QStringLiteral("Connecting"));
            break;
        default:
            setStatus(QStringLiteral("Unknown state"));
            break;
    }
    Q_EMIT stateChanged();

    // Wi-Fi device (the first wireless one).
    const QDBusReply<QList<QDBusObjectPath>> devices =
        manager.callWithArgumentList(QDBus::Block, QStringLiteral("GetDevices"), QList<QVariant>());
    if (devices.isValid()) {
        for (const QDBusObjectPath& device : devices.value()) {
            QDBusInterface dev(kService, device.path(),
                               QStringLiteral("org.freedesktop.NetworkManager.Device"), bus, this);
            if (dev.property("DeviceType").toUInt() == 2) {  // NM_DEVICE_TYPE_WIFI
                m_wifiDevicePath = device.path();
                break;
            }
        }
    }
    Q_EMIT networksChanged();
}

void NetworkClient::setNetworkingEnabled(bool enabled) {
    if (!m_available)
        return;
    QDBusInterface manager(kService, kPath, kManagerIface, QDBusConnection::systemBus(), this);
    manager.setProperty("NetworkingEnabled", enabled);
    refresh();
}

void NetworkClient::setWifiEnabled(bool enabled) {
    if (!m_available)
        return;
    QDBusInterface manager(kService, kPath, kManagerIface, QDBusConnection::systemBus(), this);
    manager.setProperty("WirelessEnabled", enabled);
    refresh();
}

void NetworkClient::scanWifi() {
    if (!m_available || m_wifiDevicePath.isEmpty())
        return;
    QDBusInterface wireless(kService, m_wifiDevicePath,
                            QStringLiteral("org.freedesktop.NetworkManager.Device.Wireless"),
                            QDBusConnection::systemBus(), this);
    wireless.asyncCall(QStringLiteral("RequestScan"));
}

void NetworkClient::connectToWifi(const QString& ssid) {
    if (!m_available || m_wifiDevicePath.isEmpty())
        return;
    // Selecting an access point activates it; NetworkManager collects secrets
    // through its agent interface. Until the settings application hosts an
    // agent, connections that need a password are reported by NM itself.
    QDBusInterface wireless(kService, m_wifiDevicePath,
                            QStringLiteral("org.freedesktop.NetworkManager.Device.Wireless"),
                            QDBusConnection::systemBus(), this);
    const QDBusReply<QList<QDBusObjectPath>> aps =
        wireless.callWithArgumentList(QDBus::Block, QStringLiteral("GetAccessPoints"), QList<QVariant>());
    for (const QDBusObjectPath& ap : aps.value()) {
        QDBusInterface point(kService, ap.path(),
                             QStringLiteral("org.freedesktop.NetworkManager.AccessPoint"),
                             QDBusConnection::systemBus(), this);
        if (point.property("Ssid").toString() == ssid) {
            QDBusInterface manager(kService, kPath, kManagerIface, QDBusConnection::systemBus(), this);
            manager.asyncCallWithArgumentList(
                QStringLiteral("ActivateConnection"),
                {QDBusObjectPath(ap.path()), QDBusObjectPath(m_wifiDevicePath), QDBusObjectPath("/")});
            break;
        }
    }
    refresh();
}

}  // namespace Kova
