// Kova OS - locale-aware time and date formatting.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QDateTime>
#include <QLocale>
#include <QString>

namespace Kova {

enum class HourMode {
    Locale = 0,      //!< follow the user's locale
    Twelve = 1,      //!< force 12-hour clock
    TwentyFour = 2,  //!< force 24-hour clock
};

//! Pure formatting helpers shared by the shell clock and the top bar.
class TimeFormatter {
public:
    static QString timeText(const QDateTime& dateTime, const QLocale& locale, HourMode mode, bool seconds);
    static QString longDateText(const QDateTime& dateTime, const QLocale& locale);
    static QString shortDateText(const QDateTime& dateTime, const QLocale& locale);

    static bool localeUses12Hour(const QLocale& locale);
    //! Time pattern (QLocale date-time syntax) for the given clock mode.
    static QString timePattern(const QLocale& locale, HourMode mode, bool seconds);
};

}  // namespace Kova
