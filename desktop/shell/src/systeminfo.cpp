// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "systeminfo.h"

#include <pwd.h>
#include <unistd.h>

#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusInterface>
#include <QDBusReply>
#include <QDir>
#include <QFile>
#include <QRegularExpression>
#include <QTimer>

namespace Kova {

namespace {

constexpr int kBatteryPollIntervalMs = 30000;

bool serviceRunning(QDBusConnection bus, const QString& name) {
    if (!bus.isConnected())
        return false;
    return bus.interface()->isServiceRegistered(name).value();
}

//! Login name and real name of the current user from the password database.
QString readUserName() {
    struct passwd entry;
    struct passwd* result = nullptr;
    QByteArray buffer(4096, Qt::Uninitialized);
    if (getpwuid_r(geteuid(), &entry, buffer.data(), buffer.size(), &result) == 0 && result) {
        const QString gecos =
            QString::fromLocal8Bit(result->pw_gecos).section(QLatin1Char(','), 0, 0).trimmed();
        if (!gecos.isEmpty())
            return gecos;
        return QString::fromLocal8Bit(result->pw_name);
    }
    return qEnvironmentVariable("USER");
}

}  // namespace

SystemInfo::SystemInfo(QObject* parent)
    : QObject(parent),
      m_powerSupplyRoot(QStringLiteral("/sys/class/power_supply")),
      m_backlightRoot(QStringLiteral("/sys/class/backlight")) {
    m_userName = readUserName();
    m_clockTimer = new QTimer(this);
    m_clockTimer->setTimerType(Qt::PreciseTimer);
    connect(m_clockTimer, &QTimer::timeout, this, &SystemInfo::scheduleClock);

    m_batteryTimer = new QTimer(this);
    m_batteryTimer->setInterval(kBatteryPollIntervalMs);
    connect(m_batteryTimer, &QTimer::timeout, this, &SystemInfo::refreshBattery);

    // Capabilities are probed once at start-up; the integration phase adds
    // watchers so that services appearing later are picked up as well.
    const QDBusConnection system = QDBusConnection::systemBus();
    const QDBusConnection session = QDBusConnection::sessionBus();
    m_networkAvailable = serviceRunning(system, QStringLiteral("org.freedesktop.NetworkManager"));
    m_bluetoothAvailable = serviceRunning(system, QStringLiteral("org.bluez"));
    m_powerManagementAvailable = serviceRunning(system, QStringLiteral("org.freedesktop.UPower"));
    m_sessionControlAvailable = serviceRunning(system, QStringLiteral("org.freedesktop.login1"));
    m_audioAvailable = serviceRunning(session, QStringLiteral("org.pulseaudio"));
    m_notificationsAvailable = serviceRunning(session, QStringLiteral("org.freedesktop.Notifications"));
    if (session.isConnected()) {
        const QDBusReply<QStringList> names = session.interface()->registeredServiceNames();
        for (const QString& name : names.value()) {
            if (name.startsWith(QStringLiteral("org.mpris.MediaPlayer2."))) {
                m_mediaControlsAvailable = true;
                break;
            }
        }
    }

    refreshBattery();
    refreshBrightness();
    scheduleClock();
    m_batteryTimer->start();
}

QObject* SystemInfo::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* info = new SystemInfo(engine);
    QQmlEngine::setObjectOwnership(info, QQmlEngine::CppOwnership);
    return info;
}

QUrl SystemInfo::userAvatar() const {
    // AccountsService stores the user's picture, if one was chosen.
    const QString loginName = qEnvironmentVariable("USER");
    QFile picture(QStringLiteral("/var/lib/AccountsService/icons/") + loginName);
    return picture.exists() ? QUrl::fromLocalFile(picture.fileName()) : QUrl();
}

void SystemInfo::setPowerSupplyRoot(const QString& path) {
    m_powerSupplyRoot = path;
    refreshBattery();
}

void SystemInfo::setBacklightRoot(const QString& path) {
    m_backlightRoot = path;
    refreshBrightness();
}

void SystemInfo::refreshBrightness() {
    bool available = false;
    qreal level = 0;
    const QStringList devices = QDir(m_backlightRoot).entryList(QDir::Dirs | QDir::NoDotAndDotDot);
    for (const QString& device : devices) {
        QFile brightness(m_backlightRoot + QLatin1Char('/') + device + QStringLiteral("/brightness"));
        QFile maximum(m_backlightRoot + QLatin1Char('/') + device + QStringLiteral("/max_brightness"));
        if (!brightness.open(QIODevice::ReadOnly) || !maximum.open(QIODevice::ReadOnly))
            continue;
        const int value = QString::fromLatin1(brightness.readLine()).trimmed().toInt();
        const int limit = QString::fromLatin1(maximum.readLine()).trimmed().toInt();
        if (limit > 0) {
            available = true;
            level = qBound(0.0, value / qreal(limit), 1.0);
            break;
        }
    }
    if (available != m_brightnessAvailable || !qFuzzyCompare(level, m_brightnessLevel)) {
        m_brightnessAvailable = available;
        m_brightnessLevel = level;
        Q_EMIT brightnessChanged();
    }
}

QString SystemInfo::readPowerSupplyValue(const QString& device, const QString& file) const {
    QFile handle(m_powerSupplyRoot + QLatin1Char('/') + device + QLatin1Char('/') + file);
    if (!handle.open(QIODevice::ReadOnly))
        return {};
    return QString::fromLatin1(handle.readLine()).trimmed();
}

void SystemInfo::enableDemoMode(const QString& fixtureDirectory) {
    // Demo mode is only reachable through "kova-shell --fixtures"; it marks
    // the design sample services as available and reads the sample battery
    // from the fixture tree. Every caller site is labelled as a prototype.
    m_networkAvailable = true;
    m_bluetoothAvailable = true;
    m_audioAvailable = true;
    m_powerManagementAvailable = true;
    m_sessionControlAvailable = true;
    m_notificationsAvailable = true;
    m_mediaControlsAvailable = true;
    if (!fixtureDirectory.isEmpty())
        setPowerSupplyRoot(fixtureDirectory + QStringLiteral("/power-supply"));
    Q_EMIT batteryChanged();
    Q_EMIT capabilitiesChanged();
}

void SystemInfo::setBrightness(double level) {
    // logind adjusts backlight devices with polkit, which a desktop session
    // is authorised for. The written value is re-read from the kernel.
    QDBusConnection system = QDBusConnection::systemBus();
    if (!system.isConnected())
        return;
    QDBusInterface login(QStringLiteral("org.freedesktop.login1"), QStringLiteral("/org/freedesktop/login1"),
                         QStringLiteral("org.freedesktop.login1.Manager"), system, this);
    const QDBusReply<QList<QVariantMap>> sessions =
        login.callWithArgumentList(QDBus::Block, QStringLiteral("ListSessions"), QList<QVariant>());
    // Find our own session (same uid) and set the backlight brightness.
    for (const QVariantMap& session : sessions.value()) {
        if (session.value(QStringLiteral("uid")).toUInt() != geteuid())
            continue;
        const QDir backlights(QStringLiteral("/sys/class/backlight"));
        for (const QString& device : backlights.entryList(QDir::Dirs | QDir::NoDotAndDotDot)) {
            QFile maximum(backlights.filePath(device) + QStringLiteral("/max_brightness"));
            if (!maximum.open(QIODevice::ReadOnly))
                continue;
            const int limit = QString::fromLatin1(maximum.readLine()).trimmed().toInt();
            if (limit <= 0)
                continue;
            QDBusInterface sessionIface(QStringLiteral("org.freedesktop.login1"),
                                        session.value(QStringLiteral("session")).toString(),
                                        QStringLiteral("org.freedesktop.login1.Session"), system, this);
            sessionIface.asyncCallWithArgumentList(
                QStringLiteral("SetBrightness"),
                {QStringLiteral("backlight"), device, qRound(qBound(0.0, level, 1.0) * limit)});
            QTimer::singleShot(300, this, &SystemInfo::refreshBrightness);
            return;
        }
    }
}

void SystemInfo::refreshBattery() {
    // Pick the battery with the most remaining energy; some laptops expose
    // more than one. Values come from the kernel's power_supply class.
    bool found = false;
    int bestPercent = 0;
    bool charging = false;
    QString status;

    const QStringList devices = QDir(m_powerSupplyRoot).entryList(QDir::Dirs | QDir::NoDotAndDotDot);
    for (const QString& device : devices) {
        if (readPowerSupplyValue(device, QStringLiteral("type")) != QLatin1String("Battery"))
            continue;
        int percent = readPowerSupplyValue(device, QStringLiteral("capacity")).toInt();
        if (percent == 0) {
            const double now = readPowerSupplyValue(device, QStringLiteral("energy_now")).toDouble();
            const double full = readPowerSupplyValue(device, QStringLiteral("energy_full")).toDouble();
            if (now > 0 && full > 0)
                percent = qRound(now / full * 100.0);
        }
        percent = qBound(0, percent, 100);
        const QString deviceStatus = readPowerSupplyValue(device, QStringLiteral("status"));
        if (!found || percent > bestPercent) {
            found = true;
            bestPercent = percent;
            status = deviceStatus;
            charging = deviceStatus == QLatin1String("Charging");
        }
    }

    if (found != m_hasBattery || bestPercent != m_batteryPercent || charging != m_batteryCharging ||
        status != m_batteryStatus) {
        m_hasBattery = found;
        m_batteryPercent = bestPercent;
        m_batteryCharging = charging;
        m_batteryStatus = status;
        Q_EMIT batteryChanged();
    }
}

QDateTime SystemInfo::now() const {
    return QDateTime::currentDateTime();
}

QString SystemInfo::timeText() const {
    return TimeFormatter::timeText(now(), QLocale::system(), m_hourMode, m_showSeconds);
}

QString SystemInfo::timeMainText() const {
    // Split a trailing AM/PM marker off the formatted time for the large
    // desktop clock, which draws the suffix smaller.
    static const QRegularExpression suffix(QStringLiteral("\\s*[AaPp]\\.?[Mm]\\.?\\s*$"));
    const QString text = timeText();
    const auto match = suffix.match(text);
    return match.hasMatch() ? text.left(match.capturedStart()).trimmed() : text;
}

QString SystemInfo::timeSuffixText() const {
    static const QRegularExpression marker(QStringLiteral("[AaPp]\\.?[Mm]\\.?\\s*$"));
    const auto match = marker.match(timeText());
    return match.hasMatch() ? match.captured().trimmed().toUpper() : QString();
}

QString SystemInfo::longDateText() const {
    return TimeFormatter::longDateText(now(), QLocale::system());
}

QString SystemInfo::shortDateText() const {
    return TimeFormatter::shortDateText(now(), QLocale::system());
}

void SystemInfo::setHourMode(int mode) {
    const HourMode converted =
        mode == 1 ? HourMode::Twelve : (mode == 2 ? HourMode::TwentyFour : HourMode::Locale);
    if (converted == m_hourMode)
        return;
    m_hourMode = converted;
    Q_EMIT hourModeChanged();
    Q_EMIT clockChanged();
}

void SystemInfo::setShowSeconds(bool show) {
    if (show == m_showSeconds)
        return;
    m_showSeconds = show;
    Q_EMIT showSecondsChanged();
    scheduleClock();
    Q_EMIT clockChanged();
}

void SystemInfo::scheduleClock() {
    // Fire just after the next minute (or second) boundary so the display
    // changes exactly when the time does.
    const QDateTime current = now();
    const int unitMs = m_showSeconds ? 1000 : 60000;
    const int intoUnit =
        m_showSeconds ? current.time().msec() : (current.time().second() * 1000 + current.time().msec());
    m_clockTimer->start(qMax(50, unitMs - intoUnit + 20));
    Q_EMIT clockChanged();
}

}  // namespace Kova
