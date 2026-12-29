import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Kova.Ui
import Kova.Shell

ApplicationWindow {
    id: window

    width: 820
    height: 560
    visible: true
    title: qsTr("Kova Terminal")
    color: "#12151E"

    Rectangle {
        anchors.fill: parent
        color: "#12151E"

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            ListView {
                id: output
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: ShellSession.lines
                spacing: Theme.px(2)
                delegate: Text {
                    required property string modelData
                    text: modelData
                    font.family: "Cascadia Mono"
                    font.pixelSize: Theme.px(13)
                    color: modelData.startsWith("$ ") ? "#8FC7FF" : "#D9DEE8"
                    width: output.width - Theme.px(24)
                    wrapMode: Text.WrapAnywhere
                    leftPadding: Theme.px(12)
                }
                onCountChanged: Qt.callLater(function() { output.positionViewAtEnd() })
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Qt.rgba(1, 1, 1, 0.12)
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: Theme.px(10)
                spacing: Theme.px(8)

                Text {
                    text: "$"
                    font.family: "Cascadia Mono"
                    font.pixelSize: Theme.px(13)
                    color: "#8FC7FF"
                }
                TextInput {
                    id: input
                    Layout.fillWidth: true
                    color: "#D9DEE8"
                    font.family: "Cascadia Mono"
                    font.pixelSize: Theme.px(13)
                    clip: true
                    focus: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Terminal input")
                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            if (text.trim().length > 0)
                                ShellSession.run(text)
                            clear()
                            event.accepted = true
                        }
                    }
                }
                KovaButton {
                    text: qsTr("Clear")
                    onClicked: ShellSession.clear()
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: input.forceActiveFocus()
        }
    }
}
