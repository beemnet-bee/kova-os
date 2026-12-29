import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Notification history, matching the product design: rows with a colored
 * circle icon, title, body and a relative time on the right.
 *
 * The list is fed by the shell's notification service integration; until
 * that is connected it is empty, and the panel says so. Development fixture
 * entries are visibly marked as samples.
 */
GlassPanel {
    id: root

    readonly property real panelWidth: Theme.px(370)

    readonly property bool shown: ShellState.notificationsOpen
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.94
    visible: opacity > 0.01
    Behavior on opacity { NumberAnimation { duration: Theme.durationNormal; easing.type: Theme.easingDecelerate } }
    Behavior on scale { NumberAnimation { duration: Theme.durationNormal; easing.type: Theme.easingDecelerate } }

    width: panelWidth
    height: layout.implicitHeight + 2 * Theme.px(22)
    radius: Theme.px(22)
    strong: true

    Column {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.px(22)
        spacing: Theme.px(20)

        Item {
            width: parent.width
            height: Theme.px(28)

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Notifications")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(17)
                font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
            Text {
                id: clearAll
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Clear All")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(14.5)
                font.weight: Font.Medium
                color: ShellState.notifications.length ? Theme.p.textSecondary : Theme.p.textDisabled
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -Theme.spaceSm
                    enabled: ShellState.notifications.length > 0
                    onClicked: ShellState.clearNotifications()
                }
            }
        }

        Item {
            width: parent.width
            height: ShellState.notifications.length ? list.height : empty.height

            Column {
                id: list
                width: parent.width
                spacing: Theme.px(22)

                Repeater {
                    model: ShellState.notifications

                    delegate: Row {
                        id: card
                        required property var modelData
                        readonly property bool isSample: modelData.sample

                        width: parent.width
                        spacing: Theme.px(14)

                        Rectangle {
                            width: Theme.px(39)
                            height: width
                            radius: width / 2
                            anchors.verticalCenter: titleBlock.top
                            anchors.verticalCenterOffset: Theme.px(19)
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#4C8DFF" }
                                GradientStop { position: 1; color: "#2F5FE0" }
                            }
                            visible: card.modelData.variant !== "success"
                            Icon {
                                anchors.centerIn: parent
                                name: "restart"
                                size: Theme.px(19)
                                color: "#FFFFFF"
                            }
                        }
                        Rectangle {
                            width: Theme.px(39)
                            height: width
                            radius: width / 2
                            anchors.verticalCenter: titleBlock.top
                            anchors.verticalCenterOffset: Theme.px(19)
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#3DD68C" }
                                GradientStop { position: 1; color: "#1FA468" }
                            }
                            visible: card.modelData.variant === "success"
                            Icon {
                                anchors.centerIn: parent
                                name: "check"
                                size: Theme.px(19)
                                color: "#FFFFFF"
                            }
                        }

                        Column {
                            id: titleBlock
                            width: parent.width - Theme.px(39) - Theme.px(14) - Theme.px(72)
                            spacing: Theme.px(3)
                            Row {
                                spacing: Theme.px(8)
                                Text {
                                    text: card.modelData.appName
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.px(15.5)
                                    font.weight: Font.DemiBold
                                    color: Theme.p.textPrimary
                                }
                                Rectangle {
                                    visible: card.isSample
                                    width: sampleText.implicitWidth + Theme.px(10)
                                    height: Theme.px(16)
                                    radius: Theme.radiusPill
                                    color: Theme.p.warning
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        id: sampleText
                                        anchors.centerIn: parent
                                        text: qsTr("Sample")
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.px(10)
                                        font.weight: Font.Bold
                                        color: Theme.p.textPrimary
                                    }
                                }
                            }
                            Text {
                                width: parent.width
                                text: card.modelData.summary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.px(13.5)
                                wrapMode: Text.WordWrap
                                color: Theme.p.textSecondary
                            }
                        }

                        Text {
                            anchors.top: parent.top
                            anchors.topMargin: Theme.px(2)
                            width: Theme.px(60)
                            horizontalAlignment: Text.AlignRight
                            text: card.modelData.timeText
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(13.5)
                            color: Theme.p.textSecondary
                        }
                    }
                }
            }

            Column {
                id: empty
                visible: ShellState.notifications.length === 0
                width: parent.width
                spacing: Theme.spaceSm
                anchors.horizontalCenter: parent.horizontalCenter

                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: "bell"
                    size: Theme.iconSizeXl
                    color: Theme.p.textTertiary
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: qsTr("No notifications")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(15)
                    color: Theme.p.textSecondary
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: qsTr("Notifications from applications appear here once the notification service is connected.")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(13)
                    color: Theme.p.textTertiary
                }
            }
        }
    }

}
