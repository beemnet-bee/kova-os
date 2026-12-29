// Kova OS - unit tests for time and date formatting.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "timeformatter.h"

#include <QtTest>

using namespace Kova;

class TestTimeFormatter : public QObject {
    Q_OBJECT

private Q_SLOTS:
    void detectsTwelveHourLocales() {
        QVERIFY(TimeFormatter::localeUses12Hour(QLocale(QStringLiteral("en_US"))));
        QVERIFY(!TimeFormatter::localeUses12Hour(QLocale(QStringLiteral("de_DE"))));
        QVERIFY(!TimeFormatter::localeUses12Hour(QLocale::c()));
    }

    void followsTheLocaleByDefault() {
        const QDateTime moment(QDate(2026, 6, 14), QTime(14, 5, 9));
        QCOMPARE(TimeFormatter::timeText(moment, QLocale::c(), HourMode::Locale, false),
                 QStringLiteral("14:05"));
        QCOMPARE(TimeFormatter::timeText(moment, QLocale::c(), HourMode::Locale, true),
                 QStringLiteral("14:05:09"));
        const QString english =
            TimeFormatter::timeText(moment, QLocale(QStringLiteral("en_US")), HourMode::Locale, false);
        QVERIFY2(english.startsWith(QStringLiteral("2:05")) && english.endsWith(QStringLiteral("PM")),
                 qPrintable(english));
    }

    void forcesTwelveAndTwentyFourHourClocks() {
        const QDateTime morning(QDate(2026, 6, 14), QTime(9, 7));
        const QDateTime afternoon(QDate(2026, 6, 14), QTime(15, 7));
        QCOMPARE(TimeFormatter::timeText(afternoon, QLocale::c(), HourMode::Twelve, false),
                 QStringLiteral("3:07 PM"));
        QCOMPARE(TimeFormatter::timeText(morning, QLocale::c(), HourMode::Twelve, false),
                 QStringLiteral("9:07 AM"));
        QCOMPARE(
            TimeFormatter::timeText(morning, QLocale(QStringLiteral("en_US")), HourMode::TwentyFour, false),
            QStringLiteral("09:07"));
        QCOMPARE(
            TimeFormatter::timeText(afternoon, QLocale(QStringLiteral("en_US")), HourMode::TwentyFour, true),
            QStringLiteral("15:07:00"));
    }

    void formatsDatesWithTheLocale() {
        const QDateTime moment(QDate(2026, 6, 14), QTime(10, 24));
        QCOMPARE(TimeFormatter::longDateText(moment, QLocale::c()), QStringLiteral("Sunday, June 14, 2026"));
        QCOMPARE(TimeFormatter::shortDateText(moment, QLocale::c()), QStringLiteral("Sun, Jun 14"));
        const QLocale german(QStringLiteral("de_DE"));
        const QString germanDate = TimeFormatter::longDateText(moment, german);
        QVERIFY2(germanDate.contains(QStringLiteral("Sonntag")) &&
                     germanDate.contains(QStringLiteral("Juni")) &&
                     germanDate.contains(QStringLiteral("2026")),
                 qPrintable(germanDate));
    }
};

QTEST_GUILESS_MAIN(TestTimeFormatter)
#include "tst_timeformatter.moc"
