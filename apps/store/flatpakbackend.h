// Kova OS - Flatpak backend for the Kova Store.
//
// Talks to the flatpak command-line client. When flatpak is not installed
// the store reports that instead of pretending.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QVariantList>

namespace Kova {

class FlatpakBackend : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool available READ available NOTIFY availableChanged)
    Q_PROPERTY(QVariantList installed READ installed NOTIFY installedChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

public:
    explicit FlatpakBackend(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    bool available() const { return m_available; }
    QVariantList installed() const { return m_installed; }
    bool busy() const { return m_busy; }

    Q_INVOKABLE void refresh();
    Q_INVOKABLE void search(const QString& query);
    Q_INVOKABLE void install(const QString& appId);
    Q_INVOKABLE void uninstall(const QString& appId);

    //! Parses one line of `flatpak list --columns=application,name,version,branch,origin`.
    static QVariantMap parseInstalledLine(const QString& line);

Q_SIGNALS:
    void availableChanged();
    void installedChanged();
    void busyChanged();
    void searchResults(const QVariantList& results);
    void operationFinished(const QString& appId, bool ok, const QString& message);

private:
    void run(const QStringList& arguments, const std::function<void(const QString&)>& onDone);

    bool m_available = false;
    bool m_busy = false;
    QVariantList m_installed;
};

}  // namespace Kova
