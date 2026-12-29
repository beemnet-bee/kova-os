// Kova OS - minimal interactive shell backend for the Kova Terminal
// application. Runs the user's shell through QProcess; a full terminal
// emulator backend replaces this once one is packaged.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QProcess>
#include <QQmlEngine>
#include <QStringList>

namespace Kova {

class ShellSession : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QStringList lines READ lines NOTIFY linesChanged)
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)

public:
    explicit ShellSession(QObject* parent = nullptr);
    ~ShellSession() override;

    QStringList lines() const { return m_lines; }
    bool running() const { return m_process && m_process->state() == QProcess::Running; }

    //! Executes one command line and appends its output.
    Q_INVOKABLE void run(const QString& command);
    Q_INVOKABLE void clear() {
        m_lines.clear();
        Q_EMIT linesChanged();
    }

Q_SIGNALS:
    void linesChanged();
    void runningChanged();

private:
    void append(const QString& text);

    QProcess* m_process = nullptr;
    QStringList m_lines;
    QString m_pendingMarker;
};

}  // namespace Kova
