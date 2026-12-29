// Kova OS - MPRIS media watcher.
//
// Follows the running media players on the session bus and exposes the
// currently playing track to the quick settings media card. When no player
// runs, the card says so instead of inventing content.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QDBusServiceWatcher>
#include <QObject>
#include <QQmlEngine>

namespace Kova {

class MprisWatcher : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool hasPlayer READ hasPlayer NOTIFY playerChanged)
    Q_PROPERTY(bool playing READ playing NOTIFY playerChanged)
    Q_PROPERTY(QString title READ title NOTIFY playerChanged)
    Q_PROPERTY(QString artist READ artist NOTIFY playerChanged)

public:
    explicit MprisWatcher(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    bool hasPlayer() const { return !m_player.isEmpty(); }
    bool playing() const { return m_playing; }
    QString title() const { return m_title; }
    QString artist() const { return m_artist; }

    Q_INVOKABLE void playPause();
    Q_INVOKABLE void next();
    Q_INVOKABLE void previous();

Q_SIGNALS:
    void playerChanged();

private:
    void readPlayer();

    QString m_player;
    bool m_playing = false;
    QString m_title;
    QString m_artist;
    QDBusServiceWatcher* m_watcher = nullptr;
};

}  // namespace Kova
