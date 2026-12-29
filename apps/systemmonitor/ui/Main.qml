import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Kova.Ui
import Kova.Shell

ApplicationWindow {
    id: window

    width: 940
    height: 640
    minimumWidth: 800
    visible: true
    title: qsTr("Kova System Monitor")
    color: Theme.p.windowBackground

    component BigBar: ColumnLayout {
        id: bar
        property string label
        property real value: 0
        property string detail: ""
        spacing: Theme.px(8)
        Layout.fillWidth: true

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: bar.label
                font.family: Theme.fontFamily; font.pixelSize: Theme.px(15); font.weight: Font.Bold
                color: Theme.p.textPrimary
                Layout.fillWidth: true
            }
            Text {
                text: bar.detail
                font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                color: Theme.p.textSecondary
            }
        }
        Rectangle {
            Layout.fillWidth: true
            height: Theme.px(10); radius: Theme.px(5)
            color: Theme.p.surfaceAlt
            Rectangle {
                width: parent.width * Math.min(1, bar.value / 100)
                height: parent.height; radius: parent.radius
                gradient: Gradient {
                    GradientStop { position: 0; color: bar.value > 85 ? Theme.p.danger : Theme.p.accent }
                    GradientStop { position: 1; color: bar.value > 85 ? Theme.p.warning : Theme.p.accentViolet }
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.p.windowBackground

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.px(24)
            spacing: Theme.px(20)

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: qsTr("System Monitor")
                    font.family: Theme.fontFamily; font.pixelSize: Theme.px(24); font.weight: Font.Bold
                    color: Theme.p.textPrimary
                    Layout.fillWidth: true
                }
                Text {
                    text: SystemDataProvider.hostname
                    font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                    color: Theme.p.textSecondary
                }
            }

            RowLayout {
                Layout.fillWidth: true; spacing: Theme.px(28)
                BigBar {
                    label: qsTr("Processor")
                    value: SystemDataProvider.cpuPercent
                    detail: Math.round(SystemDataProvider.cpuPercent) + "%"
                }
                BigBar {
                    label: qsTr("Memory")
                    value: SystemDataProvider.memoryPercent
                    detail: SystemDataProvider.memoryUsedMb + " / " +
                            SystemDataProvider.memoryTotalMb + " MB"
                }
                BigBar {
                    label: qsTr("Disk (root)")
                    value: SystemDataProvider.diskPercent
                    detail: SystemDataProvider.diskUsedGb + " / " +
                            SystemDataProvider.diskTotalGb + " GB"
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.px(20)
                Text { text: qsTr("Network  ↓ " + SystemDataProvider.networkDownKb.toFixed(0) +
                                  " KB/s   ↑ " + SystemDataProvider.networkUpKb.toFixed(0) + " KB/s")
                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                       color: Theme.p.textSecondary }
                Text { text: qsTr("Uptime  " + SystemDataProvider.uptimeText)
                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                       color: Theme.p.textSecondary }
                Text { text: qsTr("Processes  " + SystemDataProvider.processCount)
                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                       color: Theme.p.textSecondary; Layout.fillWidth: true }
                Text { text: SystemDataProvider.cpuModel
                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(12)
                       color: Theme.p.textTertiary; horizontalAlignment: Text.AlignRight
                       Layout.alignment: Qt.AlignRight; elide: Text.ElideRight
                       Layout.maximumWidth: Theme.px(360) }
            }

            Text { text: qsTr("Top processes"); font.family: Theme.fontFamily
                   font.pixelSize: Theme.px(16); font.weight: Font.Bold
                   color: Theme.p.textPrimary }

            ListView {
                id: processList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: SystemDataProvider.processes
                spacing: Theme.px(2)

                delegate: Rectangle {
                    id: rowProcess
                    required property int index
                    required property int pid
                    required property string name
                    required property real cpuPercent
                    required property double memoryMb
                    width: processList.width
                    height: Theme.px(40)
                    radius: Theme.radiusSm
                    color: index % 2 === 0 ? Theme.p.surfaceAlt : "transparent"
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.px(12)
                        anchors.rightMargin: Theme.px(12)
                        Text { text: rowProcess.name; font.family: "Cascadia Mono"
                               font.pixelSize: Theme.px(13); color: Theme.p.textPrimary
                               Layout.preferredWidth: Theme.px(320); elide: Text.ElideRight }
                        Text { text: rowProcess.pid; font.family: "Cascadia Mono"
                               font.pixelSize: Theme.px(12.5); color: Theme.p.textSecondary
                               Layout.preferredWidth: Theme.px(80) }
                        Text { text: rowProcess.cpuPercent.toFixed(1) + " %"
                               font.family: "Cascadia Mono"; font.pixelSize: Theme.px(12.5)
                               color: Theme.p.textSecondary; Layout.preferredWidth: Theme.px(90) }
                        Text { text: rowProcess.memoryMb.toFixed(1) + " MB"
                               font.family: "Cascadia Mono"; font.pixelSize: Theme.px(12.5)
                               color: Theme.p.textSecondary; Layout.fillWidth: true }
                    }
                }
            }
        }
    }
}
