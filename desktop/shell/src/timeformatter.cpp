// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "timeformatter.h"

#include <QRegularExpression>

namespace Kova {

bool TimeFormatter::localeUses12Hour(const QLocale& locale) {
    // Locale patterns mark the AM/PM field with "AP", "ap" or, in newer
    // locale data, a single "A" or "a". No other pattern letter collides.
    const QString format = locale.timeFormat(QLocale::ShortFormat);
    return format.contains(QLatin1Char('a'), Qt::CaseInsensitive);
}

QString TimeFormatter::timePattern(const QLocale& locale, HourMode mode, bool seconds) {
    QString pattern;
    switch (mode) {
        case HourMode::Twelve:
            pattern = seconds ? QStringLiteral("h:mm:ss AP") : QStringLiteral("h:mm AP");
            break;
        case HourMode::TwentyFour:
            pattern = seconds ? QStringLiteral("HH:mm:ss") : QStringLiteral("HH:mm");
            break;
        case HourMode::Locale:
        default:
            pattern = locale.timeFormat(QLocale::ShortFormat);
            if (seconds && !pattern.contains(QStringLiteral("ss"))) {
                // Insert seconds after the minutes field of the locale's format.
                static const QRegularExpression minutes(QStringLiteral("(mm+)"));
                const auto match = minutes.match(pattern);
                if (match.hasMatch())
                    pattern.insert(match.capturedEnd(), QStringLiteral(":ss"));
            } else if (!seconds) {
                // The C/POSIX locale includes seconds; the desktop clock does not.
                pattern.remove(QStringLiteral(":ss"));
            }
            break;
    }
    return pattern;
}

QString TimeFormatter::timeText(const QDateTime& dateTime, const QLocale& locale, HourMode mode,
                                bool seconds) {
    return locale.toString(dateTime.time(), timePattern(locale, mode, seconds));
}

QString TimeFormatter::longDateText(const QDateTime& dateTime, const QLocale& locale) {
    return locale.toString(dateTime, QStringLiteral("dddd, MMMM d, yyyy"));
}

QString TimeFormatter::shortDateText(const QDateTime& dateTime, const QLocale& locale) {
    return locale.toString(dateTime, QStringLiteral("ddd, MMM d"));
}

}  // namespace Kova
