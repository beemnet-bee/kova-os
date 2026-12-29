// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "flatpakbackend.h"

#include <QProcess>
#include <QQmlEngine>
#include <QStandardPaths>

namespace Kova {

FlatpakBackend::FlatpakBackend(QObject* parent) : QObject(parent) {
    refresh();
}

QObject* FlatpakBackend::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* backend = new FlatpakBackend(engine);
    QQmlEngine::setObjectOwnership(backend, QQmlEngine::CppOwnership);
    return backend;
}

void FlatpakBackend::run(const QStringList& arguments,
                         const std::function<void(const QString&)>& onDone) {
    const QString program = QStandardPaths::findExecutable(QStringLiteral("flatpak"));
    if (program.isEmpty()) {
        onDone({});
        return;
    }
    auto* process = new QProcess(this);
    connect(process, &QProcess::finished, this, [this, process, onDone](int code,
                                                                       QProcess::ExitStatus) {
        const QString output = QString::fromUtf8(process->readAllStandardOutput());
        process->deleteLater();
        m_busy = false;
        Q_EMIT busyChanged();
        onDone(code == 0 ? output : QString());
    });
    m_busy = true;
    Q_EMIT busyChanged();
    process->start(program, arguments);
}

QVariantMap FlatpakBackend::parseInstalledLine(const QString& line) {
    const QStringList columns = line.split(u'\t', Qt::SkipEmptyParts);
    if (columns.size() < 3)
        return {};
    return QVariantMap{
        {QStringLiteral("appId"), columns.value(0).trimmed()},
        {QStringLiteral("name"), columns.value(1).trimmed()},
        {QStringLiteral("version"), columns.value(2).trimmed()},
        {QStringLiteral("branch"), columns.value(3).trimmed()},
        {QStringLiteral("origin"), columns.value(4).trimmed()},
    };
}

void FlatpakBackend::refresh() {
    const bool available = !QStandardPaths::findExecutable(QStringLiteral("flatpak")).isEmpty();
    if (available != m_available) {
        m_available = available;
        Q_EMIT availableChanged();
    }
    if (!available) {
        m_installed.clear();
        Q_EMIT installedChanged();
        return;
    }
    run({QStringLiteral("list"), QStringLiteral("--app"),
         QStringLiteral("--columns=application,name,version,branch,origin")},
        [this](const QString& output) {
            QVariantList list;
            for (const QString& line : output.split(u'\n', Qt::SkipEmptyParts)) {
                const QVariantMap entry = parseInstalledLine(line);
                if (!entry.isEmpty())
                    list.append(entry);
            }
            m_installed = list;
            Q_EMIT installedChanged();
        });
}

void FlatpakBackend::search(const QString& query) {
    if (!m_available)
        return;
    run({QStringLiteral("search"), query},
        [this](const QString& output) {
            QVariantList results;
            const QStringList lines = output.split(u'\n', Qt::SkipEmptyParts);
            // Skip the column header line.
            for (int i = 1; i < lines.size(); ++i) {
                const QStringList columns = lines.at(i).split(u'\t', Qt::SkipEmptyParts);
                if (columns.isEmpty())
                    continue;
                results.append(QVariantMap{
                    {QStringLiteral("appId"), columns.value(0).trimmed()},
                    {QStringLiteral("name"), columns.value(1).trimmed()},
                    {QStringLiteral("description"),
                        columns.value(3).simplified().left(120)},
                });
            }
            Q_EMIT searchResults(results);
        });
}

void FlatpakBackend::install(const QString& appId) {
    if (!m_available)
        return;
    run({QStringLiteral("install"), QStringLiteral("-y"), appId},
        [this, appId](const QString& output) {
            Q_EMIT operationFinished(appId, !output.isEmpty(),
                                     output.isEmpty()
                                         ? QStringLiteral("flatpak install failed")
                                         : QStringLiteral("Installation finished"));
            refresh();
        });
}

void FlatpakBackend::uninstall(const QString& appId) {
    if (!m_available)
        return;
    run({QStringLiteral("uninstall"), QStringLiteral("-y"), appId},
        [this, appId](const QString&) {
            Q_EMIT operationFinished(appId, true, QStringLiteral("Removed"));
            refresh();
        });
}

}  // namespace Kova
