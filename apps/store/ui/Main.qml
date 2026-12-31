import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Kova.Ui
import Kova.Shell

ApplicationWindow {
    id: window

    width: 960
    height: 640
    minimumWidth: 800
    visible: true
    title: qsTr("Kova Store")
    color: Theme.p.windowBackground

    property var searchResults: []

    Rectangle {
        anchors.fill: parent
        color: Theme.p.windowBackground

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.px(24)
            spacing: Theme.px(16)

            RowLayout {
                Layout.fillWidth: true; spacing: Theme.px(12)
                Image { width: Theme.px(84); height: Theme.px(18); fillMode: Image.PreserveAspectFit; source: Theme.logoSymbol
                        anchors.verticalCenter: parent.verticalCenter }
                Text { text: qsTr("Kova Store"); font.family: Theme.fontFamily
                       font.pixelSize: Theme.px(22); font.weight: Font.Bold
                       color: Theme.p.textPrimary; Layout.fillWidth: true }
            }

            // Flatpak availability banner: honest state, no pretend catalog.
            Rectangle {
                Layout.fillWidth: true
                height: availableBanner.implicitHeight + Theme.px(24)
                radius: Theme.radiusMd
                color: FlatpakBackend.available ? Theme.p.accentSoft : Theme.p.surfaceAlt
                border.width: 1
                border.color: FlatpakBackend.available ? Theme.p.accent : Theme.p.separator
                visible: FlatpakBackend.busy || !FlatpakBackend.available

                RowLayout {
                    id: availableBanner
                    anchors.centerIn: parent
                    width: parent.width - Theme.px(32)
                    spacing: Theme.px(12)
                    Text {
                        text: FlatpakBackend.busy
                            ? qsTr("Working…")
                            : qsTr("Flatpak is not installed on this system. The Store needs the flatpak command to browse and install applications.")
                        font.family: Theme.fontFamily; font.pixelSize: Theme.px(13.5)
                        color: FlatpakBackend.available ? Theme.p.accent : Theme.p.textSecondary
                        wrapMode: Text.WordWrap; Layout.fillWidth: true
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true; spacing: Theme.px(10)
                Rectangle {
                    Layout.fillWidth: true; height: Theme.px(40); radius: Theme.radiusPill
                    color: Theme.p.surfaceAlt; border.width: 1; border.color: Theme.p.separator
                    TextInput {
                        id: searchInput
                        anchors.fill: parent; anchors.leftMargin: Theme.px(14)
                        anchors.rightMargin: Theme.px(14)
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                        color: Theme.p.textPrimary
                        clip: true
                        Accessible.name: qsTr("Search applications")
                        onAccepted: FlatpakBackend.search(text)
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !searchInput.text && !searchInput.activeFocus
                            text: qsTr("Search applications…")
                            font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                            color: Theme.p.textTertiary
                        }
                    }
                }
                KovaButton {
                    text: qsTr("Search")
                    enabled: FlatpakBackend.available && searchInput.text.trim().length > 0
                    onClicked: FlatpakBackend.search(searchInput.text)
                }
                KovaButton {
                    text: qsTr("Installed")
                    enabled: FlatpakBackend.available
                    onClicked: FlatpakBackend.refresh()
                }
            }

            Text {
                text: qsTr("Installed applications")
                font.family: Theme.fontFamily; font.pixelSize: Theme.px(16)
                font.weight: Font.Bold; color: Theme.p.textPrimary
            }

            ListView {
                id: installedList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: FlatpakBackend.installed
                spacing: Theme.px(8)

                delegate: Rectangle {
                    id: appRow
                    required property var modelData
                    width: installedList.width
                    height: Theme.px(64)
                    radius: Theme.radiusMd
                    color: Theme.p.surfaceAlt
                    border.width: 1; border.color: Theme.p.separator
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.px(14); anchors.rightMargin: Theme.px(14)
                        spacing: Theme.px(14)
                        Rectangle {
                            width: Theme.px(40); height: Theme.px(40); radius: Theme.px(10)
                            color: Theme.p.accentSoft
                            Icon { anchors.centerIn: parent; name: "store"; size: Theme.px(20)
                                   color: Theme.p.accent }
                        }
                        ColumnLayout {
                            spacing: Theme.px(2)
                            Layout.fillWidth: true
                            Text { text: appRow.modelData.name
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(14.5)
                                   font.weight: Font.SemiBold; color: Theme.p.textPrimary }
                            Text { text: appRow.modelData.appId + "  ·  " + appRow.modelData.version
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(12)
                                   color: Theme.p.textSecondary }
                        }
                        KovaButton {
                            text: qsTr("Remove")
                            onClicked: FlatpakBackend.uninstall(appRow.modelData.appId)
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: FlatpakBackend.available && installedList.count === 0 && !FlatpakBackend.busy
                    text: qsTr("No installed Flatpak applications")
                    font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                    color: Theme.p.textTertiary
                }
            }

            Text {
                visible: window.searchResults.length > 0
                text: qsTr("Search results")
                font.family: Theme.fontFamily; font.pixelSize: Theme.px(16)
                font.weight: Font.Bold; color: Theme.p.textPrimary
            }

            ListView {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(280, window.searchResults.length * 72)
                visible: window.searchResults.length > 0
                clip: true
                spacing: Theme.px(8)
                model: window.searchResults

                delegate: Rectangle {
                    id: resultRow
                    required property var modelData
                    width: parent ? parent.width : 0
                    height: Theme.px(64)
                    radius: Theme.radiusMd
                    color: Theme.p.surfaceAlt
                    border.width: 1; border.color: Theme.p.separator
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.px(14); anchors.rightMargin: Theme.px(14)
                        spacing: Theme.px(14)
                        ColumnLayout {
                            spacing: Theme.px(2); Layout.fillWidth: true
                            Text { text: resultRow.modelData.name
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(14.5)
                                   font.weight: Font.SemiBold; color: Theme.p.textPrimary }
                            Text { text: resultRow.modelData.description
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(12)
                                   color: Theme.p.textSecondary; elide: Text.ElideRight
                                   Layout.fillWidth: true }
                        }
                        KovaButton {
                            text: qsTr("Install")
                            onClicked: FlatpakBackend.install(resultRow.modelData.appId)
                        }
                    }
                }
            }

            Connections {
                target: FlatpakBackend
                function onSearchResults(results) { window.searchResults = results }
                function onOperationFinished(appId, ok, message) { ShellState.showToast(message) }
            }
        }
    }
}
