// Kova OS - real system information for the shell.
//
// Every value exposed here is read from the operating system. When a service
// or piece of hardware is absent, the matching "available" property is false
// and the interface shows an unavailable state instead of a made-up value.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include "timeformatter.h"

#include <QDateTime>
#include <QDir>
#include <QObject>
#include <QQmlEngine>
#include <QTimer>
#include <QUrl>

namespace Kova {

class SystemInfo : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString userName READ userName NOTIFY identityChanged)
    Q_PROPERTY(QString homePath READ homePath CONSTANT)
    Q_PROPERTY(QUrl userAvatar READ userAvatar NOTIFY identityChanged)
    Q_PROPERTY(bool brightnessAvailable READ brightnessAvailable NOTIFY brightnessChanged)
    Q_PROPERTY(qreal brightnessLevel READ brightnessLevel NOTIFY brightnessChanged)
    Q_PROPERTY(bool hasBattery READ hasBattery NOTIFY batteryChanged)
    Q_PROPERTY(int batteryPercent READ batteryPercent NOTIFY batteryChanged)
    Q_PROPERTY(bool batteryCharging READ batteryCharging NOTIFY batteryChanged)
    Q_PROPERTY(QString batteryStatusText READ batteryStatusText NOTIFY batteryChanged)
    Q_PROPERTY(bool networkAvailable READ networkAvailable NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool bluetoothAvailable READ bluetoothAvailable NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool audioAvailable READ audioAvailable NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool powerManagementAvailable READ powerManagementAvailable NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool sessionControlAvailable READ sessionControlAvailable NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool notificationsAvailable READ notificationsAvailable NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool mediaControlsAvailable READ mediaControlsAvailable NOTIFY capabilitiesChanged)
    Q_PROPERTY(QDateTime now READ now NOTIFY clockChanged)
    Q_PROPERTY(QString timeText READ timeText NOTIFY clockChanged)
    //! The time without an AM/PM suffix, for the large desktop clock.
    Q_PROPERTY(QString timeMainText READ timeMainText NOTIFY clockChanged)
    //! "AM"/"PM" when the active clock format is 12-hour, otherwise empty.
    Q_PROPERTY(QString timeSuffixText READ timeSuffixText NOTIFY clockChanged)
    Q_PROPERTY(QString longDateText READ longDateText NOTIFY clockChanged)
    Q_PROPERTY(QString shortDateText READ shortDateText NOTIFY clockChanged)
    Q_PROPERTY(int hourMode READ hourMode WRITE setHourMode NOTIFY hourModeChanged)
    Q_PROPERTY(bool showSeconds READ showSeconds WRITE setShowSeconds NOTIFY showSecondsChanged)

public:
    explicit SystemInfo(QObject* parent = nullptr);

    //! One system-information object per engine.
    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    QString userName() const { return m_userName; }
    QString homePath() const { return QDir::homePath(); }
    QUrl userAvatar() const;
    bool brightnessAvailable() const { return m_brightnessAvailable; }
    qreal brightnessLevel() const { return m_brightnessLevel; }
    bool hasBattery() const { return m_hasBattery; }
    int batteryPercent() const { return m_batteryPercent; }
    bool batteryCharging() const { return m_batteryCharging; }
    QString batteryStatusText() const { return m_batteryStatus; }

    bool networkAvailable() const { return m_networkAvailable; }
    bool bluetoothAvailable() const { return m_bluetoothAvailable; }
    bool audioAvailable() const { return m_audioAvailable; }
    bool powerManagementAvailable() const { return m_powerManagementAvailable; }
    bool sessionControlAvailable() const { return m_sessionControlAvailable; }
    bool notificationsAvailable() const { return m_notificationsAvailable; }
    bool mediaControlsAvailable() const { return m_mediaControlsAvailable; }

    QDateTime now() const;
    QString timeText() const;
    QString timeMainText() const;
    QString timeSuffixText() const;
    QString longDateText() const;
    QString shortDateText() const;

    int hourMode() const { return static_cast<int>(m_hourMode); }
    void setHourMode(int mode);
    bool showSeconds() const { return m_showSeconds; }
    void setShowSeconds(bool show);

    //! Re-reads the battery state. Called on a timer and by tests.
    void refreshBattery();
    //! Re-reads the display brightness from the kernel's backlight class.
    void refreshBrightness();
    //! Reads battery state from an alternative power-supply directory.
    void setPowerSupplyRoot(const QString& path);
    //! Reads brightness from an alternative backlight directory.
    void setBacklightRoot(const QString& path);
    //! Development/demo mode (kova-shell --fixtures): reports the design
    //! sample services as available so layouts can be compared. Never used
    //! by the default run.
    Q_INVOKABLE void enableDemoMode(const QString& fixtureDirectory);
    //! Sets the backlight through logind's SetBrightness (real sessions).
    Q_INVOKABLE void setBrightness(double level);

private:
    void scheduleClock();
    QString readPowerSupplyValue(const QString& device, const QString& file) const;

    QString m_powerSupplyRoot;
    QString m_backlightRoot;
    QString m_userName;
    bool m_brightnessAvailable = false;
    qreal m_brightnessLevel = 0;
    bool m_hasBattery = false;
    int m_batteryPercent = 0;
    bool m_batteryCharging = false;
    QString m_batteryStatus;

    bool m_networkAvailable = false;
    bool m_bluetoothAvailable = false;
    bool m_audioAvailable = false;
    bool m_powerManagementAvailable = false;
    bool m_sessionControlAvailable = false;
    bool m_notificationsAvailable = false;
    bool m_mediaControlsAvailable = false;

    HourMode m_hourMode = HourMode::Locale;
    bool m_showSeconds = false;
    QTimer* m_clockTimer = nullptr;
    QTimer* m_batteryTimer = nullptr;

Q_SIGNALS:
    void capabilitiesChanged();
    void identityChanged();
    void batteryChanged();
    void brightnessChanged();
    void clockChanged();
    void hourModeChanged();
    void showSecondsChanged();
};

}  // namespace Kova
