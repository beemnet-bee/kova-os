import QtQuick
import QtQuick.Controls.Basic
import Kova.Ui
import Kova.Shell

/**
 * Toggleable dropdown at the top of the desktop (Ctrl+`), in the spirit of
 * Omarchy's scratchpad. It currently holds quick notes that persist across
 * restarts; once the Kova Terminal application exists it can host it.
 */
GlassPanel {
    id: root

    readonly property real padWidth: Theme.px(660)
    readonly property real padHeight: Theme.px(340)
    readonly property bool shown: ShellState.scratchpadOpen

    width: padWidth
    height: shown ? padHeight : 0
    radius: Theme.px(18)
    strong: true
    elevation: 2
    // Slides in from behind the top bar (positioned by the main scene).
    y: shown ? Theme.px(62) : -padHeight - Theme.px(20)
    opacity: shown ? 1 : 0
    visible: opacity > 0.01
    Behavior on y { NumberAnimation { duration: Theme.durationSlow; easing.type: Theme.easingDecelerate } }
    Behavior on opacity { NumberAnimation { duration: Theme.durationNormal; easing.type: Theme.easingStandard } }
    clip: true

    Component.onCompleted: {
        if (shown)
            notes.forceActiveFocus()
    }
    onShownChanged: {
        if (shown)
            notes.forceActiveFocus()
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.px(16)
        spacing: Theme.px(10)

        Item {
            width: parent.width
            height: Theme.px(26)

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.px(9)
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "file"
                    size: Theme.px(16)
                    color: Theme.p.textSecondary
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Scratchpad")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(15)
                    font.weight: Font.Bold
                    color: Theme.p.textPrimary
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Ctrl+` to toggle")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(11.5)
                    color: Theme.p.textTertiary
                }
            }
            Item {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(26)
                height: Theme.px(26)
                Icon {
                    anchors.centerIn: parent
                    name: "close"
                    size: Theme.px(15)
                    color: Theme.p.textSecondary
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: ShellState.toggleScratchpad()
                }
            }
        }

        Rectangle {
            width: parent.width
            height: root.padHeight - Theme.px(26) - Theme.px(16) - 2 * Theme.px(10)
            radius: Theme.radiusMd
            color: Theme.p.surfaceAlt
            border.width: 1
            border.color: notes.activeFocus ? Theme.p.accent : Theme.p.separator

            ScrollView {
                anchors.fill: parent
                anchors.margins: Theme.px(8)

                TextArea {
                    id: notes
                    text: ShellSettings.scratchpadText
                    color: Theme.p.textPrimary
                    placeholderText: qsTr("Quick notes live here. They are saved automatically.")
                    placeholderTextColor: Theme.p.textTertiary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(14)
                    wrapMode: TextArea.Wrap
                    persistentSelection: true
                    selectByMouse: true
                    background: null
                    cursorDelegate: Rectangle {
                        width: 2
                        color: Theme.p.accent
                    }
                    onTextChanged: saveTimer.restart()
                    Timer {
                        id: saveTimer
                        interval: 500
                        onTriggered: ShellSettings.scratchpadText = notes.text
                    }
                }
            }
        }
    }
}
