// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "shellsettings.h"

#include <QQmlEngine>
#include <QSettings>

namespace Kova {

ShellSettings::ShellSettings(QObject* parent) : QObject(parent) {
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    m_themeMode = settings.value(QStringLiteral("themeMode"), QStringLiteral("system")).toString();
    if (m_themeMode != QLatin1String("system") && m_themeMode != QLatin1String("light") &&
        m_themeMode != QLatin1String("dark")) {
        m_themeMode = QStringLiteral("system");
    }
    m_hourMode = settings.value(QStringLiteral("hourMode"), 0).toInt();
    m_showSeconds = settings.value(QStringLiteral("showSeconds"), false).toBool();
    m_reducedTransparency = settings.value(QStringLiteral("reducedTransparency"), false).toBool();
    m_reducedMotion = settings.value(QStringLiteral("reducedMotion"), false).toBool();
    m_fontFamily = validFontFamily(
        settings.value(QStringLiteral("fontFamily"), QStringLiteral("Space Grotesk")).toString());
    m_clockStyle = settings.value(QStringLiteral("clockStyle"), QStringLiteral("classic")).toString();
    m_density = settings.value(QStringLiteral("density"), 0.85).toDouble();
    m_themePack = settings.value(QStringLiteral("themePack"), QStringLiteral("day")).toString();
    m_scratchpadText = settings.value(QStringLiteral("scratchpadText")).toString();
    m_widgetClock = settings.value(QStringLiteral("widgetClock"), false).toBool();
    m_widgetNotes = settings.value(QStringLiteral("widgetNotes"), false).toBool();
    m_widgetSystem = settings.value(QStringLiteral("widgetSystem"), false).toBool();
    const bool demo = qEnvironmentVariableIsSet("KOVA_SHELL_FIXTURES");
    m_launcherPinned =
        settings
            .value(QStringLiteral("launcherPinned"), demo ? demoLauncherPinned() : defaultLauncherPinned())
            .toStringList();
    m_dockPinned = settings.value(QStringLiteral("dockPinned"), demo ? demoDockPinned() : defaultDockPinned())
                       .toStringList();
    m_launcherShortcut =
        settings.value(QStringLiteral("launcherShortcut"), QStringLiteral("Ctrl+Space")).toString();
    settings.endGroup();
}

QObject* ShellSettings::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* instance = new ShellSettings(engine);
    QQmlEngine::setObjectOwnership(instance, QQmlEngine::CppOwnership);
    return instance;
}

QStringList ShellSettings::defaultLauncherPinned() {
    return {QStringLiteral("org.kovaos.Files"), QStringLiteral("org.kovaos.Terminal"),
            QStringLiteral("org.kovaos.Settings"), QStringLiteral("org.kovaos.Store")};
}

QStringList ShellSettings::defaultDockPinned() {
    return {QStringLiteral("org.kovaos.Files"), QStringLiteral("org.kovaos.Terminal"),
            QStringLiteral("org.kovaos.Settings"), QStringLiteral("org.kovaos.Store")};
}

//! Demo pinning (kova-shell --fixtures): the design sheet's application set.
QStringList ShellSettings::demoLauncherPinned() {
    return {QStringLiteral("org.example.Browser"),     QStringLiteral("org.example.Files"),
            QStringLiteral("org.example.Terminal"),    QStringLiteral("org.example.Settings"),
            QStringLiteral("org.example.Store"),       QStringLiteral("org.example.MusicPlayer"),
            QStringLiteral("org.example.VideoPlayer"), QStringLiteral("org.example.Photos"),
            QStringLiteral("org.example.Calendar"),    QStringLiteral("org.example.Weather")};
}

QStringList ShellSettings::demoDockPinned() {
    return {QStringLiteral("org.example.Browser"), QStringLiteral("org.example.Files"),
            QStringLiteral("org.example.Terminal"), QStringLiteral("org.example.Settings"),
            QStringLiteral("org.example.Store")};
}

QString ShellSettings::validFontFamily(const QString& family) {
    const QStringList known = {QStringLiteral("Space Grotesk"), QStringLiteral("Quicksand"),
                               QStringLiteral("Cascadia Mono")};
    return known.contains(family) ? family : QStringLiteral("Space Grotesk");
}

void ShellSettings::setFontFamily(const QString& family) {
    const QString valid = validFontFamily(family);
    if (valid == m_fontFamily)
        return;
    m_fontFamily = valid;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("fontFamily"), valid);
    settings.endGroup();
    Q_EMIT fontFamilyChanged();
}

void ShellSettings::setClockStyle(const QString& style) {
    const QStringList known = {QStringLiteral("classic"), QStringLiteral("minimal"),
                               QStringLiteral("analog")};
    const QString valid = known.contains(style) ? style : QStringLiteral("classic");
    if (valid == m_clockStyle)
        return;
    m_clockStyle = valid;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("clockStyle"), valid);
    settings.endGroup();
    Q_EMIT clockStyleChanged();
}

void ShellSettings::setDensity(double density) {
    const double clamped = qBound(0.70, density, 1.15);
    if (qFuzzyCompare(clamped, m_density))
        return;
    m_density = clamped;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("density"), m_density);
    settings.endGroup();
    Q_EMIT densityChanged();
}

void ShellSettings::setThemePack(const QString& pack) {
    if (pack == m_themePack)
        return;
    m_themePack = pack;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("themePack"), pack);
    settings.endGroup();
    Q_EMIT themePackChanged();
}

void ShellSettings::setWidgetClock(bool enabled) {
    if (enabled == m_widgetClock)
        return;
    m_widgetClock = enabled;
    saveWidgetFlags();
    Q_EMIT widgetsChanged();
}

void ShellSettings::setWidgetNotes(bool enabled) {
    if (enabled == m_widgetNotes)
        return;
    m_widgetNotes = enabled;
    saveWidgetFlags();
    Q_EMIT widgetsChanged();
}

void ShellSettings::setWidgetSystem(bool enabled) {
    if (enabled == m_widgetSystem)
        return;
    m_widgetSystem = enabled;
    saveWidgetFlags();
    Q_EMIT widgetsChanged();
}

void ShellSettings::saveWidgetFlags() {
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("widgetClock"), m_widgetClock);
    settings.setValue(QStringLiteral("widgetNotes"), m_widgetNotes);
    settings.setValue(QStringLiteral("widgetSystem"), m_widgetSystem);
    settings.endGroup();
}

void ShellSettings::setScratchpadText(const QString& text) {
    if (text == m_scratchpadText)
        return;
    m_scratchpadText = text;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("scratchpadText"), text);
    settings.endGroup();
    Q_EMIT scratchpadTextChanged();
}

void ShellSettings::setFavorites(const QStringList& ids) {
    if (ids == m_favorites)
        return;
    m_favorites = ids;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("favorites"), ids);
    settings.endGroup();
    Q_EMIT favoritesChanged();
}

void ShellSettings::setThemeMode(const QString& mode) {
    if (mode == m_themeMode)
        return;
    m_themeMode = mode;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("themeMode"), mode);
    settings.endGroup();
    Q_EMIT themeModeChanged();
}

void ShellSettings::setHourMode(int mode) {
    if (mode == m_hourMode)
        return;
    m_hourMode = qBound(0, mode, 2);
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("hourMode"), m_hourMode);
    settings.endGroup();
    Q_EMIT hourModeChanged();
}

void ShellSettings::setShowSeconds(bool show) {
    if (show == m_showSeconds)
        return;
    m_showSeconds = show;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("showSeconds"), show);
    settings.endGroup();
    Q_EMIT showSecondsChanged();
}

void ShellSettings::setReducedTransparency(bool reduced) {
    if (reduced == m_reducedTransparency)
        return;
    m_reducedTransparency = reduced;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("reducedTransparency"), reduced);
    settings.endGroup();
    Q_EMIT reducedTransparencyChanged();
}

void ShellSettings::setReducedMotion(bool reduced) {
    if (reduced == m_reducedMotion)
        return;
    m_reducedMotion = reduced;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("reducedMotion"), reduced);
    settings.endGroup();
    Q_EMIT reducedMotionChanged();
}

void ShellSettings::setLauncherPinned(const QStringList& ids) {
    if (ids == m_launcherPinned)
        return;
    m_launcherPinned = ids;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("launcherPinned"), ids);
    settings.endGroup();
    Q_EMIT launcherPinnedChanged();
}

void ShellSettings::setDockPinned(const QStringList& ids) {
    if (ids == m_dockPinned)
        return;
    m_dockPinned = ids;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("dockPinned"), ids);
    settings.endGroup();
    Q_EMIT dockPinnedChanged();
}

void ShellSettings::setLauncherShortcut(const QString& sequence) {
    if (sequence == m_launcherShortcut)
        return;
    m_launcherShortcut = sequence;
    QSettings settings;
    settings.beginGroup(QStringLiteral("shell"));
    settings.setValue(QStringLiteral("launcherShortcut"), sequence);
    settings.endGroup();
    Q_EMIT launcherShortcutChanged();
}

}  // namespace Kova
