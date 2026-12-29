import QtQuick
import Kova.Ui
import Kova.Shell

/*! Large clock in the middle of the desktop, driven by the system clock and
 * the user's locale. */
Column {
    id: root

    spacing: Theme.spaceSm
    width: Theme.px(720)

    Text {
        objectName: "clockTime"
        anchors.horizontalCenter: parent.horizontalCenter
        text: SystemInfo.timeText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeDisplay
        font.weight: Font.Light
        style: Text.Outline
        styleColor: Theme.p.desktopLabelShadow
        color: Theme.p.desktopLabel
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: SystemInfo.longDateText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.px(24)
        font.weight: Font.Medium
        style: Text.Outline
        styleColor: Theme.p.desktopLabelShadow
        color: Theme.p.desktopLabel
    }

    // Divider with a sparkle in the middle.
    Item {
        width: Theme.px(320)
        height: Theme.iconSizeSm
        anchors.horizontalCenter: parent.horizontalCenter

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: sparkle.left
            anchors.rightMargin: Theme.spaceMd
            height: 1
            color: Theme.p.desktopLabel
            opacity: 0.7
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: sparkle.right
            anchors.leftMargin: Theme.spaceMd
            anchors.right: parent.right
            height: 1
            color: Theme.p.desktopLabel
            opacity: 0.7
        }
        Icon {
            id: sparkle
            anchors.centerIn: parent
            name: "sparkle"
            size: Theme.iconSizeSm
            color: Theme.p.desktopLabel
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: qsTr("Dream  •  Create  •  Explore")
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeBody
        font.letterSpacing: Theme.px(1.5)
        style: Text.Outline
        styleColor: Theme.p.desktopLabelShadow
        color: Theme.p.desktopLabel
    }
}
