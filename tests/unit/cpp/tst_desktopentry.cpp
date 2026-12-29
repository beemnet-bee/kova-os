// Kova OS - unit tests for desktop entry parsing.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "desktopentry.h"

#include <QtTest>

using namespace Kova;

class TestDesktopEntry : public QObject {
    Q_OBJECT

private Q_SLOTS:
    void parsesRequiredFields() {
        const QByteArray data =
            "[Desktop Entry]\n"
            "Type=Application\n"
            "Name=Text Editor\n"
            "GenericName=Editor\n"
            "Comment=Edit text\n"
            "Icon=accessories-text-editor\n"
            "Exec=editor %U\n"
            "Categories=Utility;TextEditor;\n"
            "Terminal=false\n";
        const auto entry = DesktopEntryParser::parse(data, QStringLiteral("/tmp/org.example.Editor.desktop"),
                                                     {QStringLiteral("en")});
        QVERIFY(entry.has_value());
        QCOMPARE(entry->id, QStringLiteral("org.example.Editor"));
        QCOMPARE(entry->name, QStringLiteral("Text Editor"));
        QCOMPARE(entry->genericName, QStringLiteral("Editor"));
        QCOMPARE(entry->comment, QStringLiteral("Edit text"));
        QCOMPARE(entry->icon, QStringLiteral("accessories-text-editor"));
        QCOMPARE(entry->exec, QStringLiteral("editor %U"));
        QCOMPARE(entry->categories, QStringList({QStringLiteral("Utility"), QStringLiteral("TextEditor")}));
        QVERIFY(entry->shouldDisplay());
    }

    void rejectsOtherTypesAndMissingNames() {
        QVERIFY(!DesktopEntryParser::parse(
                     "[Desktop Entry]\nType=Link\nName=Somewhere\nURL=https://example.org\n",
                     QStringLiteral("x.desktop"), {})
                     .has_value());
        QVERIFY(!DesktopEntryParser::parse("[Desktop Entry]\nType=Application\nExec=editor\n",
                                           QStringLiteral("x.desktop"), {})
                     .has_value());
        QVERIFY(!DesktopEntryParser::parse("[Other Group]\nType=Application\nName=X\n",
                                           QStringLiteral("x.desktop"), {})
                     .has_value());
    }

    void honoursHiddenAndNoDisplay() {
        const QByteArray hidden = "[Desktop Entry]\nType=Application\nName=X\nExec=x\nHidden=true\n";
        const auto hiddenEntry = DesktopEntryParser::parse(hidden, QStringLiteral("x.desktop"), {});
        QVERIFY(hiddenEntry.has_value());
        QVERIFY(hiddenEntry->hidden);
        QVERIFY(!hiddenEntry->shouldDisplay());

        const QByteArray noDisplay = "[Desktop Entry]\nType=Application\nName=X\nExec=x\nNoDisplay=true\n";
        const auto noDisplayEntry = DesktopEntryParser::parse(noDisplay, QStringLiteral("x.desktop"), {});
        QVERIFY(noDisplayEntry.has_value());
        QVERIFY(noDisplayEntry->noDisplay);
        QVERIFY(!noDisplayEntry->shouldDisplay());
    }

    void picksLocalizedValuesByUiLanguage() {
        const QByteArray data =
            "[Desktop Entry]\n"
            "Type=Application\n"
            "Name=Browser\n"
            "Name[de]=Webbrowser\n"
            "Name[de_AT]=Internet\n"
            "Name[fr]=Navigateur\n"
            "Exec=browser\n";
        const auto german = DesktopEntryParser::parse(data, QStringLiteral("x.desktop"),
                                                      {QStringLiteral("de-DE"), QStringLiteral("de")});
        QCOMPARE(german->name, QStringLiteral("Webbrowser"));
        const auto austrian =
            DesktopEntryParser::parse(data, QStringLiteral("x.desktop"), {QStringLiteral("de-AT")});
        QCOMPARE(austrian->name, QStringLiteral("Internet"));
        const auto french =
            DesktopEntryParser::parse(data, QStringLiteral("x.desktop"), {QStringLiteral("fr")});
        QCOMPARE(french->name, QStringLiteral("Navigateur"));
        const auto other =
            DesktopEntryParser::parse(data, QStringLiteral("x.desktop"), {QStringLiteral("ja")});
        QCOMPARE(other->name, QStringLiteral("Browser"));
    }

    void ignoresCommentsAndHandlesByteOrderMark() {
        const QByteArray data =
            "\xEF\xBB\xBF[Desktop Entry]\n# a comment\nType=Application\nName=X\nExec=x\n\n";
        const auto entry = DesktopEntryParser::parse(data, QStringLiteral("x.desktop"), {});
        QVERIFY(entry.has_value());
        QCOMPARE(entry->name, QStringLiteral("X"));
    }

    void splitsExecArguments() {
        QCOMPARE(
            DesktopEntryParser::splitExec(QStringLiteral("/opt/my\\ app/run --name \"A B\" file\\ name.pdf")),
            QStringList({QStringLiteral("/opt/my app/run"), QStringLiteral("--name"), QStringLiteral("A B"),
                         QStringLiteral("file name.pdf")}));
        // Unquoted whitespace separates arguments; "" is an empty argument.
        QCOMPARE(DesktopEntryParser::splitExec(QStringLiteral("plain   args\t\"\"")),
                 QStringList({QStringLiteral("plain"), QStringLiteral("args"), QString()}));
    }

    void expandsFieldCodes() {
        const QStringList arguments =
            DesktopEntryParser::splitExec(QStringLiteral("editor %U --file %f --name %c %i %% %filename"));
        const QStringList expanded = DesktopEntryParser::expandExec(arguments, QStringLiteral("My Editor"),
                                                                    QStringLiteral("editor-icon"));
        QCOMPARE(expanded, QStringList({QStringLiteral("editor"), QStringLiteral("--file"),
                                        QStringLiteral("--name"), QStringLiteral("My Editor"),
                                        QStringLiteral("--icon"), QStringLiteral("editor-icon"),
                                        QStringLiteral("%"), QStringLiteral("%filename")}));
    }
};

QTEST_GUILESS_MAIN(TestDesktopEntry)
#include "tst_desktopentry.moc"
