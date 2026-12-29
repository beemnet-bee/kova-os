import QtQuick
import Kova.Ui
import Kova.Shell

/*! Large clock in the middle of the desktop, driven by the system clock and
 * the user's locale. */
Item {
    id: root

    width: Theme.px(760)
    height: clockRow.implicitHeight + dateText.height + divider.height + tagline.height + 3 * Theme.spaceSm

    Item {
        id: clockRow
        anchors.horizontalCenter: parent.horizontalCenter
        width: timeText.width + (suffixText.visible ? Theme.px(14) + suffixText.width : 0)
        height: timeText.height

        Text {
            id: timeText
            objectName: "clockTime"
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: SystemInfo.timeMainText
            font.family: Theme.fontFamily
            font.pixelSize: Theme.px(104)
            font.weight: Font.Light
            style: Text.Outline
            styleColor: Theme.p.desktopLabelShadow
            color: "#FFFFFF"
        }
        Text {
            id: suffixText
            visible: SystemInfo.timeSuffixText !== ""
            text: SystemInfo.timeSuffixText
            font.family: Theme.fontFamily
            font.pixelSize: Theme.px(40)
            font.weight: Font.Medium
            anchors.baseline: timeText.baseline
            anchors.left: timeText.right
            anchors.leftMargin: Theme.px(14)
            style: Text.Outline
            styleColor: Theme.p.desktopLabelShadow
            color: "#FFFFFF"
        }
    }

    Text {
        id: dateText
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: clockRow.bottom
        anchors.topMargin: Theme.px(6)
        text: SystemInfo.longDateText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.px(25)
        font.weight: Font.Normal
        style: Text.Outline
        styleColor: Theme.p.desktopLabelShadow
        color: "#FFFFFF"
    }

    // Divider with a sparkle in the middle.
    Item {
        id: divider
        width: Theme.px(390)
        height: Theme.iconSizeSm
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: dateText.bottom
        anchors.topMargin: Theme.px(16)

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: sparkle.left
            anchors.rightMargin: Theme.px(18)
            height: 1
            color: "#FFFFFF"
            opacity: 0.75
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: sparkle.right
            anchors.leftMargin: Theme.px(18)
            anchors.right: parent.right
            height: 1
            color: "#FFFFFF"
            opacity: 0.75
        }
        Icon {
            id: sparkle
            anchors.centerIn: parent
            name: "sparkle"
            size: Theme.px(17)
            color: "#FFFFFF"
        }
    }

    Text {
        id: tagline
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: divider.bottom
        anchors.topMargin: Theme.px(14)
        text: qsTr("Dream  •  Create  •  Explore")
        font.family: Theme.fontFamily
        font.pixelSize: Theme.px(17)
        font.letterSpacing: Theme.px(2.5)
        style: Text.Outline
        styleColor: Theme.p.desktopLabelShadow
        color: "#FFFFFF"
    }
}
