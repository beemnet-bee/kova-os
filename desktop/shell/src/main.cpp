// Kova OS - shell entry point.
//
// Phase 0: the shell runs as a regular window so that it can be developed and
// verified on any desktop and in headless environments. Running as the
// session's layer-shell surface on the Wayland compositor is added in the
// functional-desktop phase.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "shellsetup.h"

#include <QCommandLineParser>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QTimer>

#ifndef KOVA_FIXTURES_DIR
#define KOVA_FIXTURES_DIR ""
#endif

using Kova::ShellSetup::earlyInit;
using Kova::ShellSetup::prepareEngine;

namespace {

//! Options passed to the QML scene at start-up.
class StartupOptions : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString initialState READ initialState CONSTANT)
    Q_PROPERTY(bool fixtures READ fixtures CONSTANT)
    Q_PROPERTY(QString fixturesDirectory READ fixturesDirectory CONSTANT)

public:
    StartupOptions(QString state, bool useFixtures, QObject* parent = nullptr)
        : QObject(parent), m_initialState(std::move(state)), m_fixtures(useFixtures) {}

    QString initialState() const { return m_initialState; }
    bool fixtures() const { return m_fixtures; }
    QString fixturesDirectory() const { return QStringLiteral(KOVA_FIXTURES_DIR); }

private:
    const QString m_initialState;
    const bool m_fixtures;
};

}  // namespace

int main(int argc, char* argv[]) {
    QGuiApplication app(argc, argv);
    app.setApplicationVersion(QStringLiteral(KOVA_VERSION));

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Kova OS desktop shell"));
    parser.addHelpOption();
    parser.addVersionOption();

    const QCommandLineOption screenshotOption(
        QStringLiteral("screenshot"), QStringLiteral("Render the desktop once, save it to <file> and exit."),
        QStringLiteral("file"));
    const QCommandLineOption stateOption(
        QStringLiteral("state"),
        QStringLiteral(
            "Initial panel state: desktop, launcher, allapps, search, quicksettings or notifications."),
        QStringLiteral("name"), QStringLiteral("desktop"));
    const QCommandLineOption sizeOption(QStringLiteral("size"),
                                        QStringLiteral("Window size for screenshots (default 1920x1080)."),
                                        QStringLiteral("WxH"), QStringLiteral("1920x1080"));
    const QCommandLineOption fixturesOption(
        QStringLiteral("fixtures"),
        QStringLiteral("Load development fixture data (sample applications and notifications). "
                       "For development and screenshots only."));
    parser.addOptions({screenshotOption, stateOption, sizeOption, fixturesOption});
    parser.process(app);

    earlyInit();

    QQmlApplicationEngine engine;
    prepareEngine(engine);

    if (parser.isSet(fixturesOption))
        qputenv("KOVA_SHELL_FIXTURES", "1");
    StartupOptions options(parser.value(stateOption), parser.isSet(fixturesOption));
    engine.rootContext()->setContextProperty(QStringLiteral("kovaStartup"), &options);

    engine.loadFromModule(QStringLiteral("Kova.Shell"), QStringLiteral("Main"));
    if (engine.rootObjects().isEmpty())
        return 1;

    QQuickWindow* window = qobject_cast<QQuickWindow*>(engine.rootObjects().first());
    if (!window)
        return 1;

    if (parser.isSet(sizeOption)) {
        const QStringList parts = parser.value(sizeOption).split(QLatin1Char('x'));
        if (parts.size() == 2)
            window->resize(parts.at(0).toInt(), parts.at(1).toInt());
    }
    window->show();

    if (parser.isSet(screenshotOption)) {
        const QString path = parser.value(screenshotOption);
        // Give images, fonts and the initial layout time to settle.
        QTimer::singleShot(2500, window, [window, path, &app]() {
            const QImage image = window->grabWindow();
            if (image.isNull() || !image.save(path)) {
                qCritical("kova-shell: could not save screenshot to %s", qPrintable(path));
                QCoreApplication::exit(2);
                return;
            }
            qInfo("kova-shell: screenshot saved to %s", qPrintable(path));
            QCoreApplication::exit(0);
        });
    }

    return app.exec();
}

#include "main.moc"
