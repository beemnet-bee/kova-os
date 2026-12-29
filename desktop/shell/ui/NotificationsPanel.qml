import QtQuick
import Kova.Ui

/**
 * Notification history. The list is fed by the shell's notification service
 * integration; until that is connected it is empty, and the panel says so.
 * Development fixture entries are visibly marked as samples.
 */
GlassPanel {
    id: root

    readonly property real panelWidth: Theme.px(320)

    width: panelWidth
    height: layout.implicitHeight + 2 * Theme.spaceLg
    radius: Theme.radiusLg
    strong: true

    Column {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spaceLg
        spacing: Theme.spaceMd

        Item {
            width: parent.width
            height: Theme.px(28)

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Notifications")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeHeading
                font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
            Text {
                id: clearAll
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Clear All")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeCaption
                font.weight: Font.DemiBold
                color: ShellState.notifications.length ? Theme.p.textPrimary : Theme.p.textDisabled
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
                spacing: Theme.spaceMd

                Repeater {
                    model: ShellState.notifications

                    delegate: Rectangle {
                        id: card
                        required property var modelData
                        readonly property bool isSample: modelData.sample

                        width: parent.width
                        height: cardLayout.implicitHeight + 2 * Theme.spaceMd
                        radius: Theme.radiusMd
                        color: Theme.p.surfaceAlt
                        border.width: 1
                        border.color: Theme.p.separator

                        Row {
                            id: cardLayout
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: Theme.spaceMd
                            spacing: Theme.spaceMd

                            Rectangle {
                                width: Theme.px(36)
                                height: width
                                radius: width / 2
                                anchors.verticalCenter: parent.verticalCenter
                                color: Theme.p.accentSoft
                                Icon {
                                    anchors.centerIn: parent
                                    name: "bell"
                                    size: Theme.iconSizeMd
                                    color: Theme.p.accent
                                }
                            }

                            Column {
                                width: parent.width - Theme.px(36) - Theme.spaceMd - Theme.iconSizeSm - Theme.spaceMd
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Theme.spaceXs

                                Row {
                                    spacing: Theme.spaceSm

                                    Text {
                                        text: card.modelData.appName
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeBody
                                        font.weight: Font.Bold
                                        color: Theme.p.textPrimary
                                    }
                                    Rectangle {
                                        visible: card.isSample
                                        width: sampleText.implicitWidth + Theme.spaceSm
                                        height: Theme.px(16)
                                        radius: Theme.radiusPill
                                        color: Theme.p.warning
                                        anchors.verticalCenter: parent.verticalCenter
                                        Text {
                                            id: sampleText
                                            anchors.centerIn: parent
                                            text: qsTr("Sample")
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeMicro
                                            font.weight: Font.Bold
                                            color: Theme.p.textPrimary
                                        }
                                    }
                                }
                                Text {
                                    width: parent.width
                                    text: card.modelData.summary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeCaption
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                    color: Theme.p.textSecondary
                                }
                                Text {
                                    width: parent.width
                                    text: card.modelData.body
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeCaption
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    color: Theme.p.textSecondary
                                }
                            }

                            Item {
                                width: Theme.iconSizeSm
                                height: Theme.iconSizeSm
                                anchors.verticalCenter: parent.verticalCenter
                                Icon {
                                    anchors.centerIn: parent
                                    name: "close"
                                    size: Theme.iconSizeSm
                                    color: Theme.p.textSecondary
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -Theme.spaceSm
                                    onClicked: ShellState.dismissNotification(card.modelData)
                                }
                            }
                        }
                    }
                }
            }

            Column {
                id: empty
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
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.p.textSecondary
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: qsTr("Notifications from applications appear here once the notification service is connected.")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeCaption
                    color: Theme.p.textTertiary
                }
            }
        }
    }
}
