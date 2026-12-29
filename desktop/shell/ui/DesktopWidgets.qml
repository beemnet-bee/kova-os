import QtQuick
import QtQuick.Controls.Basic
import Kova.Ui
import Kova.Shell

/**
 * Optional desktop widgets, anchored above the dock on the right side:
 * a small analog clock, a persistent notes card and a live system monitor.
 * Each is toggled in Personalisation and all read real data.
 */
Column {
    id: root

    spacing: Theme.px(14)

    // ---- System monitor widget -------------------------------------------------
    GlassPanel {
        visible: ShellSettings.widgetSystem
        width: Theme.px(230)
        height: contentSys.implicitHeight + 2 * Theme.px(16)
        radius: Theme.px(18)
        strong: true

        Column {
            id: contentSys
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.px(16)
            spacing: Theme.px(10)

            Text {
                text: qsTr("System")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(13.5); font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
            Column {
                width: parent.width; spacing: Theme.px(6)
                Text { text: qsTr("CPU") + "  " + Math.round(SystemDataProvider.cpuPercent) + "%"
                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(11.5)
                       color: Theme.p.textSecondary }
                Rectangle { width: parent.width; height: Theme.px(5); radius: Theme.px(2.5)
                            color: Theme.p.separator
                            Rectangle { width: parent.width * SystemDataProvider.cpuPercent / 100
                                        height: parent.height; radius: parent.radius
                                        color: Theme.p.accent } }
                Text { text: qsTr("Memory") + "  " + Math.round(SystemDataProvider.memoryPercent) + "%"
                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(11.5)
                       color: Theme.p.textSecondary }
                Rectangle { width: parent.width; height: Theme.px(5); radius: Theme.px(2.5)
                            color: Theme.p.separator
                            Rectangle { width: parent.width * SystemDataProvider.memoryPercent / 100
                                        height: parent.height; radius: parent.radius
                                        color: Theme.p.accentViolet } }
                Text { text: qsTr("Disk") + "  " + Math.round(SystemDataProvider.diskPercent) + "%"
                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(11.5)
                       color: Theme.p.textSecondary }
                Rectangle { width: parent.width; height: Theme.px(5); radius: Theme.px(2.5)
                            color: Theme.p.separator
                            Rectangle { width: parent.width * SystemDataProvider.diskPercent / 100
                                        height: parent.height; radius: parent.radius
                                        color: Theme.p.success } }
            }
        }
    }

    // ---- Notes widget ------------------------------------------------------------
    GlassPanel {
        visible: ShellSettings.widgetNotes
        width: Theme.px(230)
        height: Theme.px(180)
        radius: Theme.px(18)
        strong: true

        Column {
            anchors.fill: parent
            anchors.margins: Theme.px(16)
            spacing: Theme.px(8)

            Text {
                text: qsTr("Notes")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(13.5); font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
            ScrollView {
                width: parent.width
                height: parent.height - Theme.px(28)
                TextArea {
                    id: notesArea
                    text: ShellSettings.scratchpadText
                    color: Theme.p.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(12.5)
                    wrapMode: TextArea.Wrap
                    background: Rectangle { color: "transparent" }
                    onTextChanged: notesSave.restart()
                    Timer {
                        id: notesSave
                        interval: 500
                        onTriggered: ShellSettings.scratchpadText = notesArea.text
                    }
                }
            }
        }
    }

    // ---- Clock widget --------------------------------------------------------------
    GlassPanel {
        visible: ShellSettings.widgetClock
        width: Theme.px(230)
        height: Theme.px(120)
        radius: Theme.px(18)
        strong: true

        Column {
            anchors.centerIn: parent
            spacing: Theme.px(2)

            Text {
                objectName: "widgetClockTime"
                anchors.horizontalCenter: parent.horizontalCenter
                text: SystemInfo.timeText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(30); font.weight: Font.Medium
                color: Theme.p.textPrimary
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: SystemInfo.shortDateText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(12); color: Theme.p.textSecondary
            }
        }
    }
}
