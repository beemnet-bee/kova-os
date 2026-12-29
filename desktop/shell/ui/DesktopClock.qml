import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Desktop clock, driven by the system clock and the user's locale.
 *
 * Three designs are selectable in Personalisation (ShellSettings.clockStyle):
 * classic (large time with divider and tagline), minimal (compact time and
 * date) and analog (drawn dial with hands).
 */
Item {
    id: root

    width: Theme.px(760)
    height: loader.item ? loader.item.height : Theme.px(160)

    Loader {
        id: loader
        anchors.centerIn: parent
        sourceComponent: ShellSettings.clockStyle === "analog" ? analogClock
            : (ShellSettings.clockStyle === "minimal" ? minimalClock : classicClock)
    }

    // ---- Classic -------------------------------------------------------------
    Component {
        id: classicClock

        Item {
            id: classicRoot
            width: Theme.px(760)
            height: clockRow.height + Theme.px(6) + classicDate.height + Theme.px(16)
                + divider.height + Theme.px(14) + tagline.height

            Item {
                id: clockRow
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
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
                id: classicDate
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

            Item {
                id: divider
                width: Theme.px(390)
                height: Theme.iconSizeSm
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: classicDate.bottom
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
    }

    // ---- Minimal ---------------------------------------------------------------
    Component {
        id: minimalClock

        Column {
            spacing: Theme.px(4)

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.px(10)

                Text {
                    id: minimalTime
                    objectName: "clockTime"
                    text: SystemInfo.timeMainText
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(56)
                    font.weight: Font.Medium
                    style: Text.Outline
                    styleColor: Theme.p.desktopLabelShadow
                    color: "#FFFFFF"
                }
                Text {
                    visible: SystemInfo.timeSuffixText !== ""
                    text: SystemInfo.timeSuffixText
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(24)
                    font.weight: Font.Medium
                    anchors.baseline: minimalTime.baseline
                    color: "#FFFFFF"
                    opacity: 0.9
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: SystemInfo.longDateText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(16)
                style: Text.Outline
                styleColor: Theme.p.desktopLabelShadow
                color: "#FFFFFF"
                opacity: 0.95
            }
        }
    }

    // ---- Analog ------------------------------------------------------------------
    Component {
        id: analogClock

        Column {
            spacing: Theme.px(12)

            Item {
                width: Theme.px(220)
                height: width
                anchors.horizontalCenter: parent.horizontalCenter

                // One-second tick for the hands (still the system clock).
                property var now: SystemInfo.now
                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: parent.now = SystemInfo.now
                }

                GlassPanel {
                    anchors.fill: parent
                    radius: width / 2
                    strong: true
                    elevation: 2
                }

                // 12 hour marks placed directly on the dial.
                Repeater {
                    model: 12

                    Rectangle {
                        required property int index
                        readonly property real angle: index * 30 * Math.PI / 180
                        readonly property real dialRadius: parent.width / 2 - Theme.px(18)
                        width: Theme.px(3)
                        height: Theme.px(3)
                        radius: width / 2
                        x: parent.width / 2 + Math.sin(angle) * dialRadius - width / 2
                        y: parent.height / 2 - Math.cos(angle) * dialRadius - height / 2
                        color: "#FFFFFF"
                        opacity: 0.9
                    }
                }

                // Hands: full-dial wrappers rotate around the dial centre,
                // carrying a rectangle that points upwards.
                Item {
                    anchors.fill: parent
                    rotation: (parent.now.getHours() % 12 + parent.now.getMinutes() / 60) * 30
                    Rectangle {
                        width: Theme.px(6)
                        height: Theme.px(56)
                        radius: width / 2
                        x: parent.width / 2 - width / 2
                        y: parent.height / 2 - height + Theme.px(12)
                        color: "#FFFFFF"
                        antialiasing: true
                    }
                }
                Item {
                    anchors.fill: parent
                    rotation: parent.now.getMinutes() * 6 + parent.now.getSeconds() * 0.1
                    Rectangle {
                        width: Theme.px(4.5)
                        height: Theme.px(82)
                        radius: width / 2
                        x: parent.width / 2 - width / 2
                        y: parent.height / 2 - height + Theme.px(12)
                        color: "#FFFFFF"
                        opacity: 0.92
                        antialiasing: true
                    }
                }
                Item {
                    anchors.fill: parent
                    rotation: parent.now.getSeconds() * 6
                    Rectangle {
                        width: Theme.px(2)
                        height: Theme.px(90)
                        radius: width / 2
                        x: parent.width / 2 - width / 2
                        y: parent.height / 2 - height + Theme.px(14)
                        color: Theme.p.accent
                        antialiasing: true
                    }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: Theme.px(12)
                    height: Theme.px(12)
                    radius: width / 2
                    color: "#FFFFFF"
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: Theme.px(5)
                    height: Theme.px(5)
                    radius: width / 2
                    color: Theme.p.accent
                }
            }

            Column {
                spacing: Theme.px(2)
                Text {
                    objectName: "clockTime"
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: SystemInfo.timeText
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(18)
                    font.weight: Font.DemiBold
                    style: Text.Outline
                    styleColor: Theme.p.desktopLabelShadow
                    color: "#FFFFFF"
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: SystemInfo.longDateText
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(15)
                    style: Text.Outline
                    styleColor: Theme.p.desktopLabelShadow
                    color: "#FFFFFF"
                    opacity: 0.95
                }
            }
        }
    }
}
