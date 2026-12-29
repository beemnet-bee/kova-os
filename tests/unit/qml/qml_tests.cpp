// Kova OS - QML component tests for the design system and the shell.
//
// Runs every tst_*.qml file next to this source with the Qt Quick Test
// framework. The static QML modules of the shell are linked into this
// executable, so the components are tested exactly as they ship.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include <QtQuickTest/quicktest.h>

#include "shellsetup.h"
#include "wallpaperprovider.h"

#include <QCoreApplication>
#include <QQmlEngine>
#include <QQmlExtensionPlugin>
#include <QStandardPaths>

// The static QML plugins of the design system and the shell are imported by
// CMake's executable finalization (kova_shelllibplugin, kova_uiplugin).

//! Exposes the fixture directory to the QML tests as `TestEnv.fixturesDirectory`.
class TestEnvironment : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString fixturesDirectory READ fixturesDirectory CONSTANT)

public:
    QString fixturesDirectory() const { return QStringLiteral(KOVA_FIXTURES_DIR); }
};

//! Runs before the test engine is created; registers the shell's image
//! providers with the test engine when it is created.
class Setup : public QObject {
    Q_OBJECT

public:
    Setup() {
        connect(this, &Setup::qmlEngineCreated, this, [](QQmlEngine* engine) {
            const QString provider = QString::fromLatin1(Kova::WallpaperProvider::kProviderId);
            if (!engine->imageProvider(provider))
                engine->addImageProvider(provider, new Kova::WallpaperProvider);
        });
        QStandardPaths::setTestModeEnabled(true);
        Kova::ShellSetup::earlyInit();
        QCoreApplication::setOrganizationName(QStringLiteral("Kova OS Tests"));
        QCoreApplication::setApplicationName(QStringLiteral("tst_shell_qml"));

        static TestEnvironment environment;
        qmlRegisterSingletonInstance("Kova.Testing", 1, 0, "TestEnv", &environment);
    }

Q_SIGNALS:
    //! Emitted by the Quick Test framework for each engine it creates.
    void qmlEngineCreated(QQmlEngine* engine);
};

QUICK_TEST_MAIN_WITH_SETUP(tst_shell_qml, Setup)

#include "qml_tests.moc"
