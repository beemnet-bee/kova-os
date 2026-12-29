// Kova OS - persistent shell settings.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QStringList>

namespace Kova {

//! User preferences of the shell, stored with QSettings so that the Kova
//! Settings application (and any other tool) can read and write the same keys.
class ShellSettings : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString themeMode READ themeMode WRITE setThemeMode NOTIFY themeModeChanged)
    Q_PROPERTY(int hourMode READ hourMode WRITE setHourMode NOTIFY hourModeChanged)
    Q_PROPERTY(bool showSeconds READ showSeconds WRITE setShowSeconds NOTIFY showSecondsChanged)
    Q_PROPERTY(bool reducedTransparency READ reducedTransparency WRITE setReducedTransparency NOTIFY
                   reducedTransparencyChanged)
    Q_PROPERTY(bool reducedMotion READ reducedMotion WRITE setReducedMotion NOTIFY reducedMotionChanged)
    Q_PROPERTY(
        QStringList launcherPinned READ launcherPinned WRITE setLauncherPinned NOTIFY launcherPinnedChanged)
    Q_PROPERTY(QStringList dockPinned READ dockPinned WRITE setDockPinned NOTIFY dockPinnedChanged)
    Q_PROPERTY(QStringList favorites READ favorites WRITE setFavorites NOTIFY favoritesChanged)
    Q_PROPERTY(QString fontFamily READ fontFamily WRITE setFontFamily NOTIFY fontFamilyChanged)
    Q_PROPERTY(QString clockStyle READ clockStyle WRITE setClockStyle NOTIFY clockStyleChanged)
    Q_PROPERTY(double density READ density WRITE setDensity NOTIFY densityChanged)
    Q_PROPERTY(QString themePack READ themePack WRITE setThemePack NOTIFY themePackChanged)
    Q_PROPERTY(
        QString scratchpadText READ scratchpadText WRITE setScratchpadText NOTIFY scratchpadTextChanged)
    Q_PROPERTY(QString launcherShortcut READ launcherShortcut WRITE setLauncherShortcut NOTIFY
                   launcherShortcutChanged)

public:
    explicit ShellSettings(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    //! Application ids shown in the launcher when installed.
    static QStringList defaultLauncherPinned();
    //! Application ids shown in the dock when installed.
    static QStringList defaultDockPinned();
    //! Pinning for the design-sheet demo (kova-shell --fixtures).
    static QStringList demoLauncherPinned();
    static QStringList demoDockPinned();

    QString themeMode() const { return m_themeMode; }
    void setThemeMode(const QString& mode);
    int hourMode() const { return m_hourMode; }
    void setHourMode(int mode);
    bool showSeconds() const { return m_showSeconds; }
    void setShowSeconds(bool show);
    bool reducedTransparency() const { return m_reducedTransparency; }
    void setReducedTransparency(bool reduced);
    bool reducedMotion() const { return m_reducedMotion; }
    void setReducedMotion(bool reduced);
    QStringList launcherPinned() const { return m_launcherPinned; }
    void setLauncherPinned(const QStringList& ids);
    QStringList dockPinned() const { return m_dockPinned; }
    QStringList favorites() const { return m_favorites; }
    void setFavorites(const QStringList& ids);
    QString fontFamily() const { return m_fontFamily; }
    void setFontFamily(const QString& family);
    //! Maps an unknown typeface to the default (Space Grotesk).
    static QString validFontFamily(const QString& family);
    QString clockStyle() const { return m_clockStyle; }
    void setClockStyle(const QString& style);
    double density() const { return m_density; }
    void setDensity(double density);
    QString themePack() const { return m_themePack; }
    void setThemePack(const QString& pack);
    QString scratchpadText() const { return m_scratchpadText; }
    void setScratchpadText(const QString& text);
    bool widgetClock() const { return m_widgetClock; }
    void setWidgetClock(bool enabled);
    bool widgetNotes() const { return m_widgetNotes; }
    void setWidgetNotes(bool enabled);
    bool widgetSystem() const { return m_widgetSystem; }
    void setWidgetSystem(bool enabled);
    void saveWidgetFlags();
    void setDockPinned(const QStringList& ids);
    QString launcherShortcut() const { return m_launcherShortcut; }
    void setLauncherShortcut(const QString& sequence);

Q_SIGNALS:
    void themeModeChanged();
    void hourModeChanged();
    void showSecondsChanged();
    void reducedTransparencyChanged();
    void reducedMotionChanged();
    void launcherPinnedChanged();
    void dockPinnedChanged();
    void favoritesChanged();
    void fontFamilyChanged();
    void clockStyleChanged();
    void densityChanged();
    void themePackChanged();
    void scratchpadTextChanged();
    void widgetsChanged();
    void launcherShortcutChanged();

private:
    QString m_themeMode;
    int m_hourMode = 0;
    bool m_showSeconds = false;
    bool m_reducedTransparency = false;
    bool m_reducedMotion = false;
    QStringList m_launcherPinned;
    QStringList m_dockPinned;
    QStringList m_favorites;
    QString m_fontFamily;
    QString m_clockStyle;
    double m_density;
    QString m_themePack;
    QString m_scratchpadText;
    bool m_widgetClock = false;
    bool m_widgetNotes = false;
    bool m_widgetSystem = false;
    QString m_launcherShortcut;
};

}  // namespace Kova
