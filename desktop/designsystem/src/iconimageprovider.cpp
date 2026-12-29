// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "iconimageprovider.h"

#include <QFile>
#include <QPainter>
#include <QQmlEngine>
#include <QSvgRenderer>

namespace Kova {

namespace {

constexpr int kMaxCache = 256;

}  // namespace

IconImageProvider::IconImageProvider()
    : QQuickImageProvider(QQuickImageProvider::Image), m_cache(kMaxCache) {}

QByteArray IconImageProvider::tintedSource(const QString& name, const QColor& color, bool* ok) {
    QFile file(QString::fromLatin1(kResourcePrefix) + name + QStringLiteral(".svg"));
    if (!file.open(QIODevice::ReadOnly)) {
        if (ok)
            *ok = false;
        return {};
    }
    QByteArray svg = file.readAll();
    // SVG 1.1 colors are #rrggbb; transparency is expressed as an opacity on
    // the root element because renderers do not accept #aarrggbb.
    svg.replace("currentColor", color.name(QColor::HexRgb).toLatin1());
    if (color.alpha() < 255) {
        const QByteArray attribute =
            QStringLiteral("<svg opacity=\"%1\" ").arg(color.alphaF(), 0, 'f', 3).toLatin1();
        svg.replace("<svg ", attribute);
    }
    if (ok)
        *ok = true;
    return svg;
}

QImage IconImageProvider::requestImage(const QString& id, QSize* size, const QSize& requestedSize) {
    Q_UNUSED(requestedSize)

    const QStringList parts = id.split(QLatin1Char('/'));
    if (parts.size() != 3) {
        qWarning("IconImageProvider: malformed request '%s'", qPrintable(id));
        return {};
    }
    const QString name = parts.at(0);
    const QColor color(QLatin1Char('#') + parts.at(1));
    const int pixelSize = parts.at(2).toInt();
    if (!color.isValid() || pixelSize <= 0) {
        qWarning("IconImageProvider: invalid color or size in '%s'", qPrintable(id));
        return {};
    }

    const QString key = id;
    if (const QImage* cached = m_cache.object(key))
        return *cached;

    bool loaded = false;
    const QByteArray svg = tintedSource(name, color, &loaded);
    if (!loaded) {
        qWarning("IconImageProvider: unknown icon '%s'", qPrintable(name));
        return {};
    }

    QSvgRenderer renderer(svg);
    if (!renderer.isValid()) {
        qWarning("IconImageProvider: invalid SVG for icon '%s'", qPrintable(name));
        return {};
    }

    // Render at 2x for crisp downsampling on high-DPI screens.
    const int renderSize = pixelSize * 2;
    QImage image(renderSize, renderSize, QImage::Format_ARGB32_Premultiplied);
    image.fill(Qt::transparent);
    QPainter painter(&image);
    painter.setRenderHint(QPainter::Antialiasing);
    renderer.render(&painter, QRectF(0, 0, renderSize, renderSize));
    painter.end();
    image = image.scaled(pixelSize, pixelSize, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);

    if (size)
        *size = image.size();
    m_cache.insert(key, new QImage(image));
    return image;
}

IconRegistration::IconRegistration(QObject* parent) : QObject(parent) {}

void IconRegistration::componentComplete() {
    QQmlEngine* engine = qmlEngine(this);
    if (engine && !engine->imageProvider(QString::fromLatin1(IconImageProvider::kProviderId))) {
        engine->addImageProvider(QString::fromLatin1(IconImageProvider::kProviderId), new IconImageProvider);
    }
    if (!m_ready) {
        m_ready = true;
        Q_EMIT readyChanged();
    }
}

}  // namespace Kova
