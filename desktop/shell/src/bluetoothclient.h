// Kova OS - BlueZ client: adapter power and known devices.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QObject>
#include <QQmlEngine>

namespace Kova {

class BluetoothClient : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool available READ available NOTIFY availableChanged)
    Q_PROPERTY(bool powered READ powered NOTIFY stateChanged)
    Q_PROPERTY(QVariantList devices READ devices NOTIFY devicesChanged)

public:
    explicit BluetoothClient(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    bool available() const { return m_available; }
    bool powered() const { return m_powered; }
    QVariantList devices() const { return m_devices; }

    Q_INVOKABLE void setPowered(bool powered);
    void refresh();

Q_SIGNALS:
    void availableChanged();
    void stateChanged();
    void devicesChanged();

private:
    bool m_available = false;
    bool m_powered = false;
    QVariantList m_devices;
    QString m_adapterPath;
};

}  // namespace Kova
