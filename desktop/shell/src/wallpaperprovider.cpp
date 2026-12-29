// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "wallpaperprovider.h"

#include <QFile>
#include <QFileInfo>
#include <QPainter>
#include <QSvgRenderer>

namespace Kova {

namespace {

constexpr int kBlurRadius = 14;  //!< at quarter resolution
constexpr int kBlurPasses = 3;
constexpr int kBlurDownscale = 4;

//! One box-blur pass over a premultiplied ARGB image (horizontal or vertical).
void boxBlurPass(QImage& image, int radius, bool horizontal) {
    const int width = image.width();
    const int height = image.height();
    const int length = horizontal ? width : height;
    const int lines = horizontal ? height : width;
    const int window = radius * 2 + 1;
    auto* pixels = reinterpret_cast<quint32*>(image.bits());
    QVector<quint32> original(length);

    for (int line = 0; line < lines; ++line) {
        // Keep the unblurred pixels of this line: outputs overwrite the image
        // as we go, and the sliding window must always read source values.
        for (int i = 0; i < length; ++i)
            original[i] = horizontal ? pixels[line * width + i] : pixels[i * width + line];
        const auto at = [&](int offset) -> quint32 { return original[qBound(0, offset, length - 1)]; };

        int sum[4] = {0, 0, 0, 0};
        for (int k = -radius; k <= radius; ++k) {
            const quint32 p = at(k);
            sum[0] += p & 0xff;
            sum[1] += (p >> 8) & 0xff;
            sum[2] += (p >> 16) & 0xff;
            sum[3] += (p >> 24) & 0xff;
        }
        for (int offset = 0; offset < length; ++offset) {
            const quint32 out = (sum[0] / window) | ((sum[1] / window) << 8) | ((sum[2] / window) << 16) |
                                ((sum[3] / window) << 24);
            if (horizontal)
                pixels[line * width + offset] = out;
            else
                pixels[offset * width + line] = out;

            const quint32 leaving = at(offset - radius);
            const quint32 entering = at(offset + radius + 1);
            sum[0] += (entering & 0xff) - (leaving & 0xff);
            sum[1] += ((entering >> 8) & 0xff) - ((leaving >> 8) & 0xff);
            sum[2] += ((entering >> 16) & 0xff) - ((leaving >> 16) & 0xff);
            sum[3] += ((entering >> 24) & 0xff) - ((leaving >> 24) & 0xff);
        }
    }
}

}  // namespace

WallpaperProvider::WallpaperProvider() : QQuickImageProvider(QQuickImageProvider::Image) {}

QImage WallpaperProvider::render(const QString& resourcePath, const QSize& size) {
    QFile file(resourcePath);
    if (size.isEmpty() || !file.open(QIODevice::ReadOnly))
        return {};
    QSvgRenderer renderer(file.readAll());
    if (!renderer.isValid())
        return {};

    // Scale to cover, like "preserveAspectRatio: xMidYMid slice".
    const QRectF viewBox = renderer.viewBoxF();
    const qreal scale = qMax(size.width() / viewBox.width(), size.height() / viewBox.height());
    const QSizeF scaled = viewBox.size() * scale;
    const QPointF offset((size.width() - scaled.width()) / 2.0, (size.height() - scaled.height()) / 2.0);

    QImage image(size, QImage::Format_ARGB32_Premultiplied);
    image.fill(Qt::transparent);
    QPainter painter(&image);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setRenderHint(QPainter::SmoothPixmapTransform);
    renderer.render(&painter, QRectF(offset, scaled));
    painter.end();
    return image;
}

QImage WallpaperProvider::blur(const QImage& image, int radius) {
    if (image.isNull() || radius <= 0)
        return image;
    QImage result = image.convertToFormat(QImage::Format_ARGB32_Premultiplied);
    for (int pass = 0; pass < kBlurPasses; ++pass) {
        boxBlurPass(result, radius, true);
        boxBlurPass(result, radius, false);
    }
    return result;
}

QImage WallpaperProvider::requestImage(const QString& id, QSize* size, const QSize& requestedSize) {
    const QStringList parts = id.split(QLatin1Char('/'));
    if (parts.size() != 2) {
        qWarning("WallpaperProvider: malformed request '%s'", qPrintable(id));
        return {};
    }
    const QString variant = parts.at(0);
    const bool blurred = parts.at(1) == QLatin1String("blurred");
    // "light" and "dark" name the default wallpapers; every other variant is
    // a theme pack wallpaper (kova-nord.svg, kova-rose.svg, ...).
    const QString defaultResource =
        QStringLiteral(":/kova/wallpapers/kova-default-") + variant + QStringLiteral(".svg");
    const QString resource = QFileInfo::exists(defaultResource) ? defaultResource
                                                                : QStringLiteral(":/kova/wallpapers/kova-") +
                                                                      variant + QStringLiteral(".svg");

    QSize target = requestedSize.isValid() && !requestedSize.isEmpty() ? requestedSize : QSize(1920, 1080);
    const QString key = id + QStringLiteral("@%1x%2").arg(target.width()).arg(target.height());
    if (m_cache.contains(key)) {
        if (size)
            *size = m_cache.value(key).size();
        return m_cache.value(key);
    }

    QImage image = render(resource, target);
    if (image.isNull()) {
        qWarning("WallpaperProvider: cannot render '%s'", qPrintable(resource));
        return {};
    }
    if (blurred) {
        // Blur at low resolution for speed, then scale back smoothly.
        const QSize small(target.width() / kBlurDownscale, target.height() / kBlurDownscale);
        image = blur(image.scaled(small, Qt::IgnoreAspectRatio, Qt::SmoothTransformation), kBlurRadius)
                    .scaled(target, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
    }
    if (size)
        *size = image.size();
    m_cache.insert(key, image);
    return image;
}

}  // namespace Kova
