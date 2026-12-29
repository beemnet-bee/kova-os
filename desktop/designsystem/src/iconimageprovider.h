// Kova OS - icon image provider for the design system.
//
// Renders members of the Kova icon family at a requested size and colour.
// The SVG sources use "currentColor" so a single file serves every tint; this
// provider substitutes the colour before rasterising, which keeps icons
// colourable in every scene-graph backend, including the software renderer.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QCache>
#include <QColor>
#include <QImage>
#include <QObject>
#include <QQmlParserStatus>
#include <QQuickImageProvider>
#include <QString>

namespace Kova {

class IconImageProvider : public QQuickImageProvider {
public:
    static constexpr const char* kProviderId = "kova-icon";
    static constexpr const char* kResourcePrefix = ":/kova/icons/kova/";

    explicit IconImageProvider();

    // URL scheme: image://kova-icon/<name>/<rrggbb|aarrggbb>/<size>
    QImage requestImage(const QString& id, QSize* size, const QSize& requestedSize) override;

    // Loads the icon source and applies the colour. Public for testing.
    static QByteArray tintedSource(const QString& name, const QColor& color, bool* ok = nullptr);

private:
    QCache<QString, QImage> m_cache;
};

//! Registers the icon provider with the QQmlEngine it is created in.
//!
//! Place one instance in a component before any Icon; the provider is added
//! when this object completes, which happens before the parent's
//! Component.onCompleted runs.
class IconRegistration : public QObject, public QQmlParserStatus {
    Q_OBJECT
    Q_INTERFACES(QQmlParserStatus)
    QML_ELEMENT
    Q_PROPERTY(bool ready READ ready NOTIFY readyChanged)

public:
    explicit IconRegistration(QObject* parent = nullptr);

    bool ready() const { return m_ready; }

    void classBegin() override {}
    void componentComplete() override;

Q_SIGNALS:
    void readyChanged();

private:
    bool m_ready = false;
};

}  // namespace Kova
