// Kova OS - unit tests for system information.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "systeminfo.h"

#include <QDBusConnection>
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QtTest>

using namespace Kova;

class TestSystemInfo : public QObject {
    Q_OBJECT

private Q_SLOTS:
    void readsTheBatteryFromTheFixture() {
        SystemInfo info;
        QSignalSpy spy(&info, &SystemInfo::batteryChanged);
        info.setPowerSupplyRoot(QStringLiteral(KOVA_FIXTURES_DIR) + QStringLiteral("/power-supply"));

        QVERIFY(info.hasBattery());
        QCOMPARE(info.batteryPercent(), 87);
        QVERIFY(!info.batteryCharging());
        QCOMPARE(info.batteryStatusText(), QStringLiteral("Discharging"));
        QCOMPARE(spy.size(), 1);
    }

    void reportsNoBatteryWhenNoneIsPresent() {
        QTemporaryDir dir;
        SystemInfo info;
        info.setPowerSupplyRoot(dir.path());
        QVERIFY(!info.hasBattery());
    }

    void reportsMissingCapabilitiesHonestly() {
        SystemInfo info;
        // Without a system or session bus no service can be reached.
        const bool noBus =
            !QDBusConnection::systemBus().isConnected() && !QDBusConnection::sessionBus().isConnected();
        if (noBus) {
            QVERIFY(!info.networkAvailable());
            QVERIFY(!info.bluetoothAvailable());
            QVERIFY(!info.audioAvailable());
            QVERIFY(!info.mediaControlsAvailable());
        }
        QVERIFY(!info.userName().isEmpty());
        QVERIFY(!info.homePath().isEmpty());
    }

    void keepsTheClockInStepWithTheHourMode() {
        SystemInfo info;
        QSignalSpy spy(&info, &SystemInfo::clockChanged);
        info.setHourMode(2);
        QCOMPARE(info.hourMode(), 2);
        QVERIFY(spy.size() >= 1);
        QVERIFY(!info.timeText().isEmpty());
        QVERIFY(!info.longDateText().isEmpty());
        QVERIFY(!info.shortDateText().isEmpty());
        QCOMPARE(info.now().time().msec() >= 0, true);
        info.setShowSeconds(true);
        QVERIFY(info.showSeconds());
    }
};

QTEST_GUILESS_MAIN(TestSystemInfo)
#include "tst_systeminfo.moc"
