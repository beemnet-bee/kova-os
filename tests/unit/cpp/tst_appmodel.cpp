// Kova OS - unit tests for the application model.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "appmodel.h"

#include <QDir>
#include <QFile>
#include <QSignalSpy>
#include <QStandardPaths>
#include <QCollator>
#include <QTemporaryDir>
#include <QtTest>

using namespace Kova;

namespace {

QString fixtureDir() {
    return QStringLiteral(KOVA_FIXTURES_DIR) + QStringLiteral("/desktop-files");
}

}  // namespace

class TestAppModel : public QObject {
    Q_OBJECT

private Q_SLOTS:
    void init() {
        QStandardPaths::setTestModeEnabled(true);
        QCoreApplication::setOrganizationName(QStringLiteral("Kova OS Tests"));
        QCoreApplication::setApplicationName(QStringLiteral("tst_appmodel"));
        // Every test starts without remembered recent applications.
        QSettings settings;
        settings.remove(QStringLiteral("recent/apps"));
    }

    void listsFixtureApplicationsInNameOrder() {
        AppModel model;
        QSignalSpy countSpy(&model, &AppModel::countChanged);
        model.setAdditionalDirectories({fixtureDir()});

        QCOMPARE(countSpy.size(), 1);
        QVERIFY(model.contains(QStringLiteral("org.example.TextEditor")));
        QVERIFY(model.contains(QStringLiteral("org.example.MusicPlayer")));
        // Entries that ask not to be displayed are left out.
        QVERIFY(!model.contains(QStringLiteral("org.example.HiddenApp")));

        QStringList names;
        for (int row = 0; row < model.count(); ++row)
            names << model.at(row).value(QStringLiteral("name")).toString();
        // The model orders with the locale's collator; mirror that here so
        // the expectation holds on every machine.
        QCollator collator(QLocale::system());
        QStringList sorted = names;
        std::sort(sorted.begin(), sorted.end(), [&](const QString& a, const QString& b) {
            return collator.compare(a, b) < 0;
        });
        QCOMPARE(names, sorted);
    }

    void exposesRolesAndProperties() {
        AppModel model;
        model.setAdditionalDirectories({fixtureDir()});
        const QVariantMap music = model.app(QStringLiteral("org.example.MusicPlayer"));
        QCOMPARE(music.value(QStringLiteral("name")).toString(), QStringLiteral("Music"));
        QCOMPARE(music.value(QStringLiteral("comment")).toString(), QStringLiteral("Listen to music"));
        QCOMPARE(music.value(QStringLiteral("categories")).toStringList(),
                 QStringList({QStringLiteral("AudioVideo"), QStringLiteral("Audio"), QStringLiteral("Player"),
                              QStringLiteral("Music")}));
        QCOMPARE(music.value(QStringLiteral("icon")).toString(), QStringLiteral("music-player"));
        // No theme installs the icon, so the category fallback supplies the
        // colorful Kova tile for music applications.
        const QUrl musicIcon = music.value(QStringLiteral("iconPath")).toUrl();
        QVERIFY2(musicIcon.toString().contains(QStringLiteral("app-music")),
                 qPrintable(musicIcon.toString()));
        // A category without a mapping yields no fallback icon.
        QVERIFY(model.app(QStringLiteral("org.example.TextEditor"))
                    .value(QStringLiteral("iconPath"))
                    .toUrl()
                    .isEmpty());
        QVERIFY(model.app(QStringLiteral("org.example.Missing")).isEmpty());
    }

    void refusesApplicationsItCannotStart() {
        AppModel model;
        model.setAdditionalDirectories({fixtureDir()});

        QVERIFY(!model.launch(QStringLiteral("org.example.Missing")));
        QVERIFY(!model.lastError().isEmpty());

        // The fixture asks for a terminal, which the shell cannot open yet.
        QVERIFY(!model.launch(QStringLiteral("org.example.TerminalEmulator")));
        QVERIFY2(model.lastError().contains(QStringLiteral("terminal")), qPrintable(model.lastError()));

        // The fixture's program does not exist on this system.
        QVERIFY(!model.launch(QStringLiteral("org.example.TextEditor")));
        QVERIFY2(model.lastError().contains(QStringLiteral("texteditor")), qPrintable(model.lastError()));

        QVERIFY(model.recentApps().isEmpty());
    }

    void startsAnApplicationAndRemembersItAsRecent() {
        QTemporaryDir dir;
        QVERIFY(dir.isValid());
        QFile file(dir.filePath(QStringLiteral("org.example.True.desktop")));
        QVERIFY(file.open(QIODevice::WriteOnly));
        file.write("[Desktop Entry]\nType=Application\nName=True\nExec=/bin/true\n");
        file.close();

        AppModel model;
        model.setAdditionalDirectories({dir.path()});
        QSignalSpy launchedSpy(&model, &AppModel::launched);
        QSignalSpy recentSpy(&model, &AppModel::recentAppsChanged);

        QVERIFY2(model.launch(QStringLiteral("org.example.True")), qPrintable(model.lastError()));
        QCOMPARE(launchedSpy.size(), 1);
        QCOMPARE(recentSpy.size(), 1);
        QCOMPARE(model.recentApps(), QStringList({QStringLiteral("org.example.True")}));
        QVERIFY(model.lastError().isEmpty());

        // A fresh model reads the same recents from the settings store.
        AppModel again;
        QCOMPARE(again.recentApps(), QStringList({QStringLiteral("org.example.True")}));
    }

    void resolvesTheDefaultHandlerFromMimeApps() {
        const QString configDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        QDir().mkpath(configDir);
        QFile file(configDir + QStringLiteral("/mimeapps.list"));
        QVERIFY(file.open(QIODevice::WriteOnly));
        file.write("[Default Applications]\nx-scheme-handler/http=org.example.Browser.desktop\n");
        file.close();

        AppModel model;
        model.setAdditionalDirectories({fixtureDir()});
        QVERIFY(model.contains(QStringLiteral("org.example.Browser")));
        QCOMPARE(model.defaultHandler(QStringLiteral("x-scheme-handler/http")),
                 QStringLiteral("org.example.Browser"));
        QVERIFY(model.defaultHandler(QStringLiteral("x-scheme-handler/unknown")).isEmpty());
    }
};

QTEST_GUILESS_MAIN(TestAppModel)
#include "tst_appmodel.moc"
