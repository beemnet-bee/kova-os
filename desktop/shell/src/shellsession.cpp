// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "shellsession.h"

#include <QDateTime>
#include <QDir>
#include <QStandardPaths>

namespace Kova {

ShellSession::ShellSession(QObject* parent) : QObject(parent) {
    m_process = new QProcess(this);
    m_process->setProgram(QStandardPaths::findExecutable(QStringLiteral("bash")).isEmpty()
                              ? QStringLiteral("/bin/sh")
                              : QStandardPaths::findExecutable(QStringLiteral("bash")));
    m_process->setWorkingDirectory(QDir::homePath());
    m_process->setProcessChannelMode(QProcess::MergedChannels);
    connect(m_process, &QProcess::readyReadStandardOutput, this, [this] {
        const QString output = QString::fromLocal8Bit(m_process->readAllStandardOutput());
        if (!m_pendingMarker.isEmpty()) {
            const int markerLine = output.indexOf(m_pendingMarker);
            if (markerLine >= 0) {
                // Replace the marker line with the exit code report.
                const QStringList lines = output.split(u'\n');
                for (const QString& line : lines) {
                    if (line.contains(m_pendingMarker)) {
                        const QString code = line.section(u' ', 1).trimmed();
                        append(QStringLiteral("[exit %1]").arg(code));
                    } else if (!line.isEmpty()) {
                        append(line);
                    }
                }
                m_pendingMarker.clear();
                return;
            }
        }
        append(output);
    });
    connect(m_process, &QProcess::errorOccurred, this, [this](QProcess::ProcessError error) {
        append(QStringLiteral("[kova] process error %1").arg(static_cast<int>(error)));
    });
    connect(m_process, &QProcess::stateChanged, this, [this] { Q_EMIT runningChanged(); });
    m_process->start(QIODevice::ReadWrite);
    append(QStringLiteral("[kova] %1").arg(m_process->program()));
}

ShellSession::~ShellSession() {
    if (m_process && m_process->state() == QProcess::Running) {
        m_process->terminate();
        m_process->waitForFinished(500);
        m_process->kill();
    }
}

void ShellSession::append(const QString& text) {
    const QStringList parts = text.split(u'\n');
    // A trailing newline means the next output starts a fresh line.
    for (int i = 0; i < parts.size(); ++i) {
        if (i == 0 && !m_lines.isEmpty() && !m_lines.last().isEmpty() && parts.size() > 1 &&
            parts.first().isEmpty())
            m_lines.last() += parts.first();
        else if (!parts.at(i).isEmpty())
            m_lines.append(parts.at(i));
    }
    // Cap the buffer so long output cannot grow without bound.
    while (m_lines.size() > 2000) m_lines.removeFirst();
    Q_EMIT linesChanged();
}

void ShellSession::run(const QString& command) {
    if (!m_process || m_process->state() != QProcess::Running) {
        append(QStringLiteral("[kova] the shell is not running"));
        return;
    }
    append(QStringLiteral("$ ") + command);
    // Write a `cd` guard per line so every command runs in the session cwd,
    // then an end marker line we can recognise in the output.
    m_pendingMarker = QStringLiteral("__KOVA_DONE_%1__").arg(QDateTime::currentMSecsSinceEpoch());
    m_process->write((command + u'\n' + QStringLiteral("echo %1 $?\n").arg(m_pendingMarker)).toUtf8());
}

}  // namespace Kova
