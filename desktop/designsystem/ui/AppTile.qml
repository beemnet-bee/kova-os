import QtQuick

/**
 * Tile with an icon and an optional label, used for application shortcuts
 * on the desktop, in the launcher grid and in the dock.
 *
 * An icon is either a member of the Kova icon family (`icon`) or an image
 * file such as an application icon (`source`). A Kova icon is drawn inside a
 * tinted rounded square unless `plainIcon` is set.
 */
Item {
    id: root

    property string label: ""
    property string icon: ""
    property url source: ""
    property real tileSize: Theme.px(56)
    property real iconSize: Theme.px(28)
    property color iconColor: "#FFFFFF"
    property bool plainIcon: false
    property bool showLabel: true
    property bool selected: false
    property bool hovered: false
    /*! Activate on a single click (launchers) or only on a double click
        (desktop shortcuts, the conventional desktop behaviour). */
    property bool activateOnSingleClick: true
    /*! Icon background. A Kova icon is white on this colour. */
    property color tileColor: Theme.p.accent
    /*! Short text drawn instead of an icon (used for applications that
        install no icon). */
    property string badgeText: ""
    property real labelWidth: Math.max(root.tileSize, Theme.px(88))

    signal activated()

    implicitWidth: Math.max(tileSize, labelWidth)
    implicitHeight: tileSize + (showLabel && label ? Theme.px(22) : 0)
    scale: root.hovered ? 1.06 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Theme.easingStandard } }

    Rectangle {
        id: tile
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.tileSize
        height: root.tileSize
        radius: root.tileSize * 0.27
        color: root.plainIcon ? "transparent"
            : (root.source.toString() !== "" ? Theme.p.tileInactive : root.tileColor)
        border.width: root.source.toString() !== "" ? 1 : 0
        border.color: Theme.p.tileInactiveBorder

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Theme.p.accentSoft
            visible: root.selected || root.hovered
        }

        Image {
            visible: root.source.toString() !== ""
            anchors.fill: parent
            anchors.margins: root.tileSize * 0.14
            source: root.source
            sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
            fillMode: Image.PreserveAspectFit
            smooth: true
            asynchronous: false
        }

        Icon {
            visible: root.source.toString() === "" && root.icon !== "" && root.badgeText === ""
            anchors.centerIn: parent
            name: root.icon
            size: root.iconSize
            color: root.plainIcon ? Theme.p.textPrimary : root.iconColor
        }

        Text {
            visible: root.badgeText !== "" && root.source.toString() === ""
            anchors.centerIn: parent
            text: root.badgeText
            font.family: Theme.fontFamily
            font.pixelSize: root.iconSize * 1.1
            font.weight: Font.Bold
            color: Theme.p.textPrimary
        }
    }

    Text {
        visible: root.showLabel && root.label !== ""
        anchors.top: tile.bottom
        anchors.topMargin: Theme.spaceXs
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.labelWidth
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: root.label
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeCaption
        font.weight: Font.DemiBold
        style: Text.Outline
        styleColor: Theme.p.desktopLabelShadow
        color: Theme.p.desktopLabel
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: if (root.activateOnSingleClick)
            root.activated()
        onDoubleClicked: root.activated()
    }
}
