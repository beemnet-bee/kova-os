// Kova OS - unit tests for application icon lookup.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "iconlocator.h"

#include <QFile>
#include <QTemporaryDir>
#include <QtTest>

using namespace Kova;

class TestIconLocator : public QObject {
    Q_OBJECT

private Q_SLOTS:
    void findsIconsInTheFallbackTheme() {
        QTemporaryDir root;
        QVERIFY(root.isValid());
        const QString apps = root.path() + QStringLiteral("/icons/hicolor/128x128/apps");
        QDir().mkpath(apps);
        QFile file(apps + QStringLiteral("/example.svg"));
        QVERIFY(file.open(QIODevice::WriteOnly));
        file.write("<svg xmlns=\"http://www.w3.org/2000/svg\"/>");
        file.close();

        IconLocator locator;
        locator.setSearchDirectories({root.path() + QStringLiteral("/icons")});
        QCOMPARE(locator.locate(QStringLiteral("example"), 128), apps + QStringLiteral("/example.svg"));
        // Falls back to another size when the requested one is missing.
        QCOMPARE(locator.locate(QStringLiteral("example"), 48), apps + QStringLiteral("/example.svg"));
        QVERIFY(locator.locate(QStringLiteral("missing"), 48).isEmpty());
        QVERIFY(locator.locate(QString(), 48).isEmpty());
    }

    void acceptsAbsolutePaths() {
        QTemporaryDir dir;
        const QString path = dir.filePath(QStringLiteral("icon.png"));
        QFile file(path);
        QVERIFY(file.open(QIODevice::WriteOnly));
        file.write("png");
        file.close();

        IconLocator locator;
        locator.setSearchDirectories({});
        QCOMPARE(locator.locate(path, 48), path);
        QVERIFY(locator.locate(QStringLiteral("/nonexistent/icon.png"), 48).isEmpty());
    }

    void defaultsToTheFreedesktopDirectories() {
        const QStringList directories = IconLocator::defaultSearchDirectories();
        QVERIFY(directories.contains(QStringLiteral("/usr/share/icons")) ||
                directories.contains(QDir::cleanPath(QStringLiteral("/usr/share/icons"))));
    }
};

QTEST_GUILESS_MAIN(TestIconLocator)
#include "tst_iconlocator.moc"
