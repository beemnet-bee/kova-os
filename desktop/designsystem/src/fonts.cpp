// Kova OS - bundled typefaces.
//
// All three families are licensed under the SIL Open Font License 1.1 (see
// branding/fonts/*/OFL-LICENSE.txt): Space Grotesk (default interface
// typeface), Quicksand and Cascadia Mono (selectable in Personalisation).
// The fonts are registered as soon as the application object exists.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include <QCoreApplication>
#include <QFontDatabase>

namespace Kova {

static void loadBundledFonts() {
    const char* fonts[] = {
        ":/kova/fonts/SpaceGrotesk/SpaceGrotesk-Light.ttf",
        ":/kova/fonts/SpaceGrotesk/SpaceGrotesk-Regular.ttf",
        ":/kova/fonts/SpaceGrotesk/SpaceGrotesk-Medium.ttf",
        ":/kova/fonts/SpaceGrotesk/SpaceGrotesk-SemiBold.ttf",
        ":/kova/fonts/SpaceGrotesk/SpaceGrotesk-Bold.ttf",
        ":/kova/fonts/Quicksand/Quicksand-Light.ttf",
        ":/kova/fonts/Quicksand/Quicksand-Regular.ttf",
        ":/kova/fonts/Quicksand/Quicksand-Medium.ttf",
        ":/kova/fonts/Quicksand/Quicksand-SemiBold.ttf",
        ":/kova/fonts/Quicksand/Quicksand-Bold.ttf",
        ":/kova/fonts/CascadiaMono/CascadiaMono-Light.ttf",
        ":/kova/fonts/CascadiaMono/CascadiaMono-Regular.ttf",
        ":/kova/fonts/CascadiaMono/CascadiaMono-SemiBold.ttf",
        ":/kova/fonts/CascadiaMono/CascadiaMono-Bold.ttf",
    };
    for (const char* font : fonts) QFontDatabase::addApplicationFont(QString::fromLatin1(font));
}

Q_COREAPP_STARTUP_FUNCTION(loadBundledFonts)

}  // namespace Kova
