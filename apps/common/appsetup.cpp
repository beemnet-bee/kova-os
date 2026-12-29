// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "appsetup.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QTimer>

namespace Kova {
namespace AppSetup {

int runApp(int argc, char* argv[], const QString& name, const QString& description,
           const QString& module, const QString& typeName) {
    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("Kova OS"));
    QCoreApplication::setOrganizationDomain(QStringLiteral("org.kovaos"));
    QCoreApplication::setApplicationName(name);

    QQuickStyle::setStyle(QStringLiteral("Basic"));

    QQmlApplicationEngine engine;
    engine.loadFromModule(module, typeName);
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}

}  // namespace AppSetup
}  // namespace Kova
