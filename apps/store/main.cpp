// Kova Store entry point.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "../../apps/common/appsetup.h"

int main(int argc, char* argv[]) {
    return Kova::AppSetup::runApp(argc, argv, QStringLiteral("kova-store"),
                                  QStringLiteral("Kova Store"),
                                  QStringLiteral("Kova.Apps.Store"),
                                  QStringLiteral("Main"));
}
