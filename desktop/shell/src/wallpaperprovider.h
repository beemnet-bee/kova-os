// Kova OS - wallpaper image provider.
//
// Renders the wallpaper SVG and a blurred copy used for frosted panels.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QHash>
#include <QImage>
#include <QQuickImageProvider>
#include <QSize>
#include <QString>

namespace Kova {

class WallpaperProvider : public QQuickImageProvider {
public:
    static constexpr const char* kProviderId = "kova-wallpaper";

    explicit WallpaperProvider();

    // URL scheme: image://kova-wallpaper/<light|dark>/<sharp|blurred>
    QImage requestImage(const QString& id, QSize* size, const QSize& requestedSize) override;

    //! Draws the wallpaper at `resourcePath` scaled to cover `size`.
    static QImage render(const QString& resourcePath, const QSize& size);
    //! Separable box blur applied three times (approximates a Gaussian).
    static QImage blur(const QImage& image, int radius);

private:
    QHash<QString, QImage> m_cache;
};

}  // namespace Kova
