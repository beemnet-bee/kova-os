import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Kova.Ui
import Kova.Apps.Common
import Kova.Shell

ApplicationWindow {
    id: window

    width: 940
    height: 620
    minimumWidth: 780
    visible: true
    title: qsTr("Kova Files")
    color: Theme.p.windowBackground

    property url folder: "file://" + SystemInfo.homePath
    property string currentPath: decodeURIComponent(folder.toString().replace("file://", ""))

    FolderListModel {
        id: folderModel
        folder: window.folder
        showDirsFirst: true
        nameFilters: selectedFilter === "*" ? [] : [selectedFilter]
        property string selectedFilter: "*"
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.p.windowBackground

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // ---- Toolbar ------------------------------------------------------
            RowLayout {
                Layout.fillWidth: true
                Layout.margins: Theme.px(14)
                spacing: Theme.px(10)

                KovaButton {
                    icon: "chevron-left"
                    onClicked: {
                        const parent = folderModel.parentFolder
                        if (parent.toString() !== "")
                            window.folder = parent
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: Theme.px(38); radius: Theme.radiusMd
                    color: Theme.p.surfaceAlt; border.width: 1; border.color: Theme.p.separator
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left; anchors.leftMargin: Theme.px(12)
                        text: window.currentPath
                        font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                        color: Theme.p.textSecondary; elide: Text.ElideMiddle
                        width: parent.width - Theme.px(24)
                    }
                }
                KovaButton {
                    icon: "folder"
                    onClicked: {
                        const target = window.currentPath + "/" + qsTr("New Folder")
                        if (FileSystemHelper.makeDirectory(target))
                            toastTimer.restart()
                    }
                }
                KovaButton { text: qsTr("Home"); onClicked: window.folder = "file://" + SystemInfo.homePath }
            }

            // ---- Content ------------------------------------------------------
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: folderModel
                spacing: Theme.px(2)

                delegate: Item {
                    id: row
                    required property string fileName
                    required property string filePath
                    required property bool fileIsDir
                    required property real fileSize
                    width: list.width
                    height: Theme.px(44)

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: Theme.px(2)
                        radius: Theme.radiusSm
                        color: rowMouse.containsMouse ? Theme.p.surfaceAlt : "transparent"
                    }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left; anchors.leftMargin: Theme.px(16)
                        spacing: Theme.px(12)
                        Rectangle {
                            width: Theme.px(30); height: Theme.px(30); radius: Theme.px(8)
                            anchors.verticalCenter: parent.verticalCenter
                            color: row.fileIsDir ? Theme.p.accentSoft : Theme.p.surfaceAlt
                            Icon {
                                anchors.centerIn: parent
                                name: row.fileIsDir ? "folder" : "file"
                                size: Theme.px(16)
                                color: row.fileIsDir ? Theme.p.accent : Theme.p.textSecondary
                            }
                        }
                        Text {
                            text: row.fileName
                            font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                            color: Theme.p.textPrimary
                            anchors.verticalCenter: parent.verticalCenter
                            width: Theme.px(360); elide: Text.ElideRight
                        }
                        Text {
                            text: row.fileIsDir ? qsTr("Folder")
                                : (row.fileSize / 1024).toFixed(0) + " KB"
                            font.family: Theme.fontFamily; font.pixelSize: Theme.px(12)
                            color: Theme.p.textSecondary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onDoubleClicked: {
                            if (row.fileIsDir)
                                window.folder = "file://" + row.filePath
                            else if (!FileSystemHelper.open("file://" + row.filePath))
                                ShellState.showToast(qsTr("No application is registered for this file."))
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: list.count === 0
                    text: qsTr("This folder is empty")
                    font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                    color: Theme.p.textTertiary
                }
            }

            // ---- Storage bar ----------------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                height: Theme.px(40)
                color: Theme.p.surfaceAlt
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.px(16)
                    anchors.rightMargin: Theme.px(16)
                    spacing: Theme.px(10)
                    Text {
                        text: {
                            const info = FileSystemHelper.storageInfo(window.currentPath)
                            return info.totalGb !== undefined
                                ? qsTr("Storage: %1 GB of %2 GB used (%3%)")
                                      .arg(info.usedGb).arg(info.totalGb)
                                      .arg(Math.round(info.percent))
                                : ""
                        }
                        font.family: Theme.fontFamily; font.pixelSize: Theme.px(12)
                        color: Theme.p.textSecondary
                        Layout.fillWidth: true
                    }
                    Rectangle {
                        Layout.preferredWidth: Theme.px(160)
                        Layout.preferredHeight: Theme.px(6)
                        radius: Theme.px(3)
                        color: Theme.p.separator
                        Rectangle {
                            width: {
                                const info = FileSystemHelper.storageInfo(window.currentPath)
                                return parent.width * (info.percent !== undefined ? info.percent / 100 : 0)
                            }
                            height: parent.height; radius: parent.radius
                            color: Theme.p.accent
                        }
                    }
                }
            }
        }

        Timer { id: toastTimer; interval: 2000 }
    }
}
