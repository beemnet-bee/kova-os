// Kova OS - NetworkManager client.
//
// Reads the real state from org.freedesktop.NetworkManager and can toggle
// networking and Wi-Fi. On systems without NetworkManager everything
// reports unavailable instead of pretending.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QObject>
#include <QQmlEngine>

namespace Kova {

class NetworkClient : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool available READ available NOTIFY availableChanged)
    Q_PROPERTY(bool networkingEnabled READ networkingEnabled NOTIFY stateChanged)
    Q_PROPERTY(bool wifiEnabled READ wifiEnabled NOTIFY stateChanged)
    Q_PROPERTY(QString statusText READ statusText NOTIFY stateChanged)
    Q_PROPERTY(QVariantList wifiNetworks READ wifiNetworks NOTIFY networksChanged)

public:
    explicit NetworkClient(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    bool available() const { return m_available; }
    bool networkingEnabled() const { return m_networkingEnabled; }
    bool wifiEnabled() const { return m_wifiEnabled; }
    QString statusText() const { return m_statusText; }
    QVariantList wifiNetworks() const { return m_wifiNetworks; }

    //! Toggles networking globally (NetworkManager D-Bus property).
    Q_INVOKABLE void setNetworkingEnabled(bool enabled);
    //! Toggles the wireless radios.
    Q_INVOKABLE void setWifiEnabled(bool enabled);
    //! Requests a wireless scan and refreshes the network list.
    Q_INVOKABLE void scanWifi();
    //! Activates the access point with the given SSID on the first Wi-Fi
    //! device (NetworkManager asks for secrets through its agent, which the
    //! settings application will host).
    Q_INVOKABLE void connectToWifi(const QString& ssid);

    void refresh();

Q_SIGNALS:
    void availableChanged();
    void stateChanged();
    void networksChanged();

private:
    void setStatus(const QString& text);

    bool m_available = false;
    bool m_networkingEnabled = false;
    bool m_wifiEnabled = false;
    QString m_statusText;
    QVariantList m_wifiNetworks;
    QString m_wifiDevicePath;
};

}  // namespace Kova
