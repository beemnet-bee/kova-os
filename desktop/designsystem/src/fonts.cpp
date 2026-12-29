// Kova OS - brand typeface loading.
//
// Inter is bundled under the SIL Open Font License 1.1 (see
// branding/fonts/Inter/OFL-LICENSE.txt). The fonts are registered as soon as
// the application object exists so every QML scene can use them.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include <QCoreApplication>
#include <QFontDatabase>

namespace Kova {

static void loadBundledFonts() {
    for (const char* font :
         {":/kova/fonts/Inter-Light.ttf", ":/kova/fonts/Inter-Regular.ttf", ":/kova/fonts/Inter-Medium.ttf",
          ":/kova/fonts/Inter-SemiBold.ttf", ":/kova/fonts/Inter-Bold.ttf"}) {
        QFontDatabase::addApplicationFont(QString::fromLatin1(font));
    }
}

Q_COREAPP_STARTUP_FUNCTION(loadBundledFonts)

}  // namespace Kova
