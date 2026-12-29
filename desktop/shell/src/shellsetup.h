// Kova OS - shared engine set-up for the shell and its tests.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QQmlParserStatus>

namespace Kova {

namespace ShellSetup {

//! Must run before any QML is loaded: selects the Qt Quick Controls style
//! and the application identity used for settings storage.
void earlyInit();

//! Registers the shell's image providers with an engine. Idempotent; called
//! before the shell's QML loads and by the test harness.
void prepareEngine(QQmlEngine& engine);

}  // namespace ShellSetup

//! Registers the shell's image providers with the QQmlEngine it is created
//! in. Place one instance in the shell's root component before any panel.
class ShellRegistration : public QObject, public QQmlParserStatus {
    Q_OBJECT
    Q_INTERFACES(QQmlParserStatus)
    QML_ELEMENT

public:
    explicit ShellRegistration(QObject* parent = nullptr);

    void classBegin() override {}
    void componentComplete() override;
};

}  // namespace Kova
