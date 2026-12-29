import QtQuick
import Kova.Ui

/*! The desktop background. The shell owns the wallpaper so panels can frost
 * the exact region behind them. */
Image {
    source: Theme.wallpaper
    fillMode: Image.PreserveAspectCrop
    sourceSize: Qt.size(width, height)
    smooth: true
    cache: false
}
