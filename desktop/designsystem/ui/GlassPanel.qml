import QtQuick

/**
 * A frosted-glass surface.
 *
 * Shows a blurred copy of the wallpaper region directly behind the panel,
 * overlaid with a translucent tint and a subtle outline. The blur is produced
 * by the shell's wallpaper image provider from the shell's own background
 * layer, so it works without compositor effects. Blurring other
 * applications' windows behind the panel is a compositor feature that the
 * shell enables when it runs under a compositor that supports it.
 *
 * With Theme.reducedTransparency the panel becomes an opaque surface.
 */
Item {
    id: root

    /*! Content placed on the panel. */
    default property alias content: contentItem.data
    /*! Whether the blurred wallpaper is shown behind the tint. */
    property bool blurBehind: !Theme.reducedTransparency
    /*! Corner radius of the panel. */
    property int radius: Theme.radiusLg
    /*! Keep the bottom corners square, for surfaces that sit flush with the
        bottom edge of the screen (the dock). */
    property bool squareBottom: false
    //! Color of the glass surface (exposed for tests and previews).
    readonly property alias glassColor: glass.color
    readonly property alias glassRadius: glass.radius
    /*! Stronger tint for panels that host dense text. */
    property bool strong: false
    /*! Elevation controls the softness of the shadow (0 disables it). */
    property int elevation: 1

    // Soft layered shadow, drawn by the wrapper because the glass itself clips.
    Repeater {
        model: root.elevation > 0 ? 3 : 0
        Rectangle {
            required property int index
            readonly property real spread: (index + 1) * Theme.shadowOffset * 0.9
            anchors.fill: glass
            anchors.margins: -spread
            radius: root.radius + spread * 0.6
            color: Theme.p.shadow
            opacity: 0.28 / (index + 1)
            z: -1
        }
    }

    Rectangle {
        id: glass
        anchors.fill: parent
        radius: root.squareBottom ? [root.radius, root.radius, 0, 0] : root.radius
        color: Theme.reducedTransparency ? Theme.opaqueGlass
            : (root.strong ? Theme.p.glassTintStrong : Theme.p.glassTint)
        border.width: 1
        border.color: Theme.p.glassBorder
        clip: true

        // Blurred wallpaper, aligned with the window behind the panel.
        Image {
            id: backdrop
            visible: root.blurBehind
            // Position and size are updated imperatively because an item's
            // window is not a notifyable property.
            property point origin: Qt.point(0, 0)
            x: -origin.x
            y: -origin.y
            width: root.sceneRoot ? root.sceneRoot.width : 0
            height: root.sceneRoot ? root.sceneRoot.height : 0
            source: Theme.wallpaperBlurSource
            sourceSize: Qt.size(width, height)
            fillMode: Image.Stretch
            asynchronous: false
        }

        // Highlight along the top edge gives the surface its glassy lift.
        Rectangle {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(0, parent.width - 2 * root.radius)
            height: 1
            color: Theme.p.glassHighlight
        }

        Item {
            id: contentItem
            anchors.fill: parent
        }
    }

    // The top-most item of the scene (the window's content item); its size
    // is notifyable, unlike the window's.
    property Item sceneRoot: null

    function __updateOrigin() {
        const point = root.mapToItem(null, 0, 0)
        backdrop.origin = Qt.point(point.x, point.y)
    }

    Component.onCompleted: {
        let item = root
        while (item.parent)
            item = item.parent
        sceneRoot = item
        __updateOrigin()
    }
    onXChanged: __updateOrigin()
    onYChanged: __updateOrigin()
}
