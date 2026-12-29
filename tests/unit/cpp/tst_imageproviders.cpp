// Kova OS - unit tests for the wallpaper and icon image providers.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "iconimageprovider.h"
#include "wallpaperprovider.h"

#include <QtTest>

using namespace Kova;

class TestImageProviders : public QObject {
    Q_OBJECT

private Q_SLOTS:
    void rendersTheWallpaperAtTheRequestedSize() {
        const QImage sharp = WallpaperProvider::render(
            QStringLiteral(":/kova/wallpapers/kova-default-light.svg"), QSize(320, 180));
        QCOMPARE(sharp.size(), QSize(320, 180));
        QVERIFY(!sharp.isNull());
        // The sky gradient: the top row is deeper than the pale horizon.
        const QColor top = sharp.pixelColor(160, 2);
        const QColor bottom = sharp.pixelColor(160, 170);
        QVERIFY(top != bottom);
        QVERIFY(top.lightness() < bottom.lightness());
        QVERIFY(top.blue() > top.red());
        QVERIFY(WallpaperProvider::render(QStringLiteral(":/kova/wallpapers/missing.svg"), QSize(10, 10))
                    .isNull());
    }

    void blurPreservesUniformColors() {
        QImage solid(64, 64, QImage::Format_ARGB32_Premultiplied);
        solid.fill(QColor(10, 20, 30));
        const QImage blurred = WallpaperProvider::blur(solid, 6);
        for (int y = 0; y < 64; ++y) {
            for (int x = 0; x < 64; ++x) {
                const QColor c = blurred.pixelColor(x, y);
                QCOMPARE(c.red(), 10);
                QCOMPARE(c.green(), 20);
                QCOMPARE(c.blue(), 30);
            }
        }
    }

    void blurSoftensEdges() {
        QImage stripes(64, 64, QImage::Format_ARGB32_Premultiplied);
        for (int y = 0; y < 64; ++y) {
            for (int x = 0; x < 64; ++x) stripes.setPixel(x, y, x < 32 ? qRgb(0, 0, 0) : qRgb(255, 255, 255));
        }
        const QImage blurred = WallpaperProvider::blur(stripes, 6);
        // A pixel next to the edge lands between the two shades after blurring.
        const int left = qGray(blurred.pixel(30, 32));
        const int right = qGray(blurred.pixel(34, 32));
        QVERIFY(left > 20);
        QVERIFY(right < 235);
        QVERIFY(WallpaperProvider::blur(QImage(), 6).isNull());
    }

    void providerReturnsCachedImagesPerVariant() {
        WallpaperProvider provider;
        QSize size;
        const QImage image = provider.requestImage(QStringLiteral("dark/blurred"), &size, QSize(200, 100));
        QCOMPARE(image.size(), QSize(200, 100));
        QCOMPARE(size, QSize(200, 100));
        QVERIFY(!image.isNull());
        QVERIFY(provider.requestImage(QStringLiteral("malformed"), &size, QSize()).isNull());
    }

    void tintsIconSourcesWithSvgColors() {
        bool ok = false;
        const QByteArray svg =
            IconImageProvider::tintedSource(QStringLiteral("home"), QColor(QStringLiteral("#1b1f2a")), &ok);
        QVERIFY(ok);
        QVERIFY(!svg.contains("currentColor"));
        QVERIFY(svg.contains("stroke=\"#1b1f2a\""));
        QVERIFY(svg.contains("stroke-width=\"1.75\""));

        const QByteArray translucent =
            IconImageProvider::tintedSource(QStringLiteral("home"), QColor(255, 255, 255, 128), &ok);
        QVERIFY(ok);
        QVERIFY2(translucent.contains("opacity=\"0.502\""), translucent.left(160).constData());
        QVERIFY(!IconImageProvider::tintedSource(QStringLiteral("not-an-icon"), Qt::black, &ok).size());
        QVERIFY(!ok);
    }

    void rendersIconsOnDemand() {
        IconImageProvider provider;
        QSize size;
        const QImage image = provider.requestImage(QStringLiteral("home/1b1f2a/24"), &size, QSize());
        QCOMPARE(image.size(), QSize(24, 24));
        QCOMPARE(size, QSize(24, 24));
        int opaque = 0;
        for (int y = 0; y < image.height(); ++y) {
            for (int x = 0; x < image.width(); ++x) {
                if (qAlpha(image.pixel(x, y)) > 0)
                    ++opaque;
            }
        }
        QVERIFY2(opaque > 50, "the rendered icon has visible pixels");
        QVERIFY(provider.requestImage(QStringLiteral("home/1b1f2a"), &size, QSize()).isNull());
        QVERIFY(provider.requestImage(QStringLiteral("home/notacolor/24"), &size, QSize()).isNull());
        QVERIFY(provider.requestImage(QStringLiteral("missing/1b1f2a/24"), &size, QSize()).isNull());
    }
};

QTEST_MAIN(TestImageProviders)
#include "tst_imageproviders.moc"
