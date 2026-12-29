// Kova Terminal entry point.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "../../apps/common/appsetup.h"

int main(int argc, char* argv[]) {
    return Kova::AppSetup::runApp(argc, argv, QStringLiteral("kova-terminal"),
                                  QStringLiteral("Kova Terminal"),
                                  QStringLiteral("Kova.Apps.Terminal"),
                                  QStringLiteral("Main"));
}
