// Kova OS - shared application bootstrap.
//
// Every Kova application starts the same way: register the bundled fonts,
// pick the Basic Quick Controls style, load its QML entry and show a window.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QString>
#include <QUrl>

namespace Kova {

namespace AppSetup {

//! Configures the application, loads the QML type `typeName` from `module`
//! and runs the event loop.
int runApp(int argc, char* argv[], const QString& name, const QString& description,
           const QString& module, const QString& typeName);

}  // namespace AppSetup

}  // namespace Kova
