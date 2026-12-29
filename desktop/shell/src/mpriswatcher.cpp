// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "mpriswatcher.h"

#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusInterface>
#include <QDBusReply>
#include <QDBusServiceWatcher>
#include <QQmlEngine>
#include <QTimer>

namespace Kova {

namespace {
const QString kPrefix = QStringLiteral("org.mpris.MediaPlayer2.");
const QString kPlayerPath = QStringLiteral("/org/mpris/MediaPlayer2");
const QString kPlayerIface = QStringLiteral("org.mpris.MediaPlayer2.Player");
}  // namespace

MprisWatcher::MprisWatcher(QObject* parent) : QObject(parent) {
    const QDBusConnection bus = QDBusConnection::sessionBus();
    m_watcher = new QDBusServiceWatcher(this);
    m_watcher->setConnection(bus);
    m_watcher->setWatchMode(QDBusServiceWatcher::WatchForRegistration |
                            QDBusServiceWatcher::WatchForUnregistration);
    connect(m_watcher, &QDBusServiceWatcher::serviceRegistered, this, [this](const QString& service) {
        if (service.startsWith(kPrefix) && m_player.isEmpty()) {
            m_player = service;
            readPlayer();
        }
    });
    connect(m_watcher, &QDBusServiceWatcher::serviceUnregistered, this, [this](const QString& service) {
        if (service == m_player) {
            m_player.clear();
            readPlayer();
        }
    });

    QStringList names;
    if (bus.isConnected())
        names = bus.interface()->registeredServiceNames().value();
    for (const QString& name : names) {
        if (name.startsWith(kPrefix)) {
            m_player = name;
            break;
        }
    }
    readPlayer();
}

QObject* MprisWatcher::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* watcher = new MprisWatcher(engine);
    QQmlEngine::setObjectOwnership(watcher, QQmlEngine::CppOwnership);
    return watcher;
}

void MprisWatcher::readPlayer() {
    bool playing = false;
    QString title;
    QString artist;

    if (qEnvironmentVariableIsSet("KOVA_SHELL_FIXTURES")) {
        // Demo mode (--fixtures): the design sheet's media sample.
        playing = true;
        title = QStringLiteral("Lost in Space");
        artist = QStringLiteral("Ambient Vibes");
    } else if (hasPlayer() && QDBusConnection::sessionBus().isConnected()) {
        QDBusInterface player(m_player, kPlayerPath, QStringLiteral("org.mpris.MediaPlayer2.Player"),
                              QDBusConnection::sessionBus(), this);
        playing = player.property("PlaybackStatus").toString() == QStringLiteral("Playing");
        const QVariantMap metadata = player.property("Metadata").toMap();
        title = metadata.value(QStringLiteral("xesam:title")).toString();
        const QStringList artists = metadata.value(QStringLiteral("xesam:artist")).toStringList();
        artist = artists.join(QStringLiteral(", "));
    }

    if (playing != m_playing || title != m_title || artist != m_artist) {
        m_playing = playing;
        m_title = title;
        m_artist = artist;
        Q_EMIT playerChanged();
    }
}

void MprisWatcher::playPause() {
    if (!hasPlayer())
        return;
    QDBusInterface player(m_player, kPlayerPath, kPlayerIface, QDBusConnection::sessionBus(), this);
    player.asyncCall(QStringLiteral("PlayPause"));
    QTimer::singleShot(250, this, &MprisWatcher::readPlayer);
}

void MprisWatcher::next() {
    if (!hasPlayer())
        return;
    QDBusInterface player(m_player, kPlayerPath, kPlayerIface, QDBusConnection::sessionBus(), this);
    player.asyncCall(QStringLiteral("Next"));
    QTimer::singleShot(250, this, &MprisWatcher::readPlayer);
}

void MprisWatcher::previous() {
    if (!hasPlayer())
        return;
    QDBusInterface player(m_player, kPlayerPath, kPlayerIface, QDBusConnection::sessionBus(), this);
    player.asyncCall(QStringLiteral("Previous"));
    QTimer::singleShot(250, this, &MprisWatcher::readPlayer);
}

}  // namespace Kova
