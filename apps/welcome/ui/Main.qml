import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Kova.Ui
import Kova.Shell

ApplicationWindow {
    id: window

    width: 860
    height: 580
    visible: true
    title: qsTr("Welcome to Kova OS")
    color: Theme.p.windowBackground

    property int page: 0
    readonly property var pageTitles: [qsTr("Welcome"), qsTr("Make it yours"),
        qsTr("Network"), qsTr("You"), qsTr("Ready")]

    Rectangle {
        anchors.fill: parent
        color: Theme.p.windowBackground

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.px(32)
            spacing: Theme.px(20)

            RowLayout {
                Layout.fillWidth: true
                Image { width: Theme.px(120); height: Theme.px(25); fillMode: Image.PreserveAspectFit; source: Theme.logoSymbol
                        anchors.verticalCenter: parent.verticalCenter }
                ColumnLayout {
                    spacing: Theme.px(2)
                    Text { text: pageTitles[window.page]; font.family: Theme.fontFamily
                           font.pixelSize: Theme.px(26); font.weight: Font.Bold
                           color: Theme.p.textPrimary }
                    Text { text: qsTr("Kova OS — A new desktop experience. Built on Linux.")
                           font.family: Theme.fontFamily; font.pixelSize: Theme.px(13.5)
                           color: Theme.p.textSecondary }
                }
                Item { Layout.fillWidth: true }
                // Progress dots
                Row {
                    spacing: Theme.px(8)
                    Repeater {
                        model: 5
                        Rectangle {
                            required property int index
                            width: Theme.px(10); height: Theme.px(10); radius: width / 2
                            color: index === window.page ? Theme.p.accent : Theme.p.separator
                        }
                    }
                }
            }

            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: window.page

                // ---- Page 0: Welcome -------------------------------------------------
                ColumnLayout {
                    spacing: Theme.px(12)
                    Text {
                        text: qsTr("Hello, %1. Welcome to Kova OS.")
                            .arg(SystemInfo.userName)
                        font.family: Theme.fontFamily; font.pixelSize: Theme.px(17)
                        color: Theme.p.textPrimary; Layout.fillWidth: true; wrapMode: Text.WordWrap
                    }
                    Text {
                        text: qsTr("This short guide sets your look, checks your network and shows you around. Everything it changes can be changed again later in Kova Settings.")
                        font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                        color: Theme.p.textSecondary; Layout.fillWidth: true; wrapMode: Text.WordWrap
                    }
                    Item { Layout.fillHeight: true }
                }

                // ---- Page 1: Appearance ------------------------------------------------
                ColumnLayout {
                    spacing: Theme.px(12)
                    Text { text: qsTr("Pick a theme"); font.family: Theme.fontFamily
                           font.pixelSize: Theme.px(15); font.weight: Font.DemiBold
                           color: Theme.p.textSecondary }
                    Row {
                        spacing: Theme.px(10)
                        Repeater {
                            model: Object.keys(Theme.packs)
                            delegate: Rectangle {
                                id: packTile
                                required property string modelData
                                readonly property var info: Theme.packs[modelData]
                                readonly property bool selected: ShellSettings.themePack === modelData
                                width: Theme.px(116); height: Theme.px(72); radius: Theme.radiusMd
                                color: selected ? Theme.p.accentSoft : Theme.p.surfaceAlt
                                border.width: selected ? 2 : 1
                                border.color: selected ? Theme.p.accent : Theme.p.separator
                                Column {
                                    anchors.centerIn: parent; spacing: Theme.px(7)
                                    Rectangle { width: Theme.px(40); height: Theme.px(18)
                                                radius: Theme.px(9)
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                gradient: Gradient {
                                                    GradientStop { position: 0; color: packTile.info.accent }
                                                    GradientStop { position: 1; color: packTile.info.violet } } }
                                    Text { text: info.label; font.family: Theme.fontFamily
                                           font.pixelSize: Theme.px(12.5)
                                           font.weight: selected ? Font.Bold : Font.Medium
                                           color: selected ? Theme.p.accent : Theme.p.textPrimary
                                           anchors.horizontalCenter: parent.horizontalCenter }
                                }
                                MouseArea { anchors.fill: parent; onClicked: ShellState.applyThemePack(packTile.modelData) }
                            }
                        }
                    }
                    Text { text: qsTr("Pick a typeface"); font.family: Theme.fontFamily
                           font.pixelSize: Theme.px(15); font.weight: Font.DemiBold
                           color: Theme.p.textSecondary }
                    Row {
                        spacing: Theme.px(10)
                        Repeater {
                            model: [{ id: "Space Grotesk", label: qsTr("Space Grotesk") },
                                    { id: "Quicksand", label: qsTr("Quicksand") },
                                    { id: "Cascadia Mono", label: qsTr("Cascadia Mono") }]
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool selected: ShellSettings.fontFamily === modelData.id
                                width: Theme.px(150); height: Theme.px(40); radius: Theme.radiusMd
                                color: selected ? Theme.p.accentSoft : Theme.p.surfaceAlt
                                border.width: selected ? 2 : 1
                                border.color: selected ? Theme.p.accent : Theme.p.separator
                                Text { anchors.centerIn: parent; text: modelData.label
                                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(13.5)
                                       color: selected ? Theme.p.accent : Theme.p.textPrimary }
                                MouseArea { anchors.fill: parent; onClicked: ShellSettings.fontFamily = parent.modelData.id }
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                // ---- Page 2: Network -----------------------------------------------------
                ColumnLayout {
                    spacing: Theme.px(12)
                    Text { text: NetworkClient.available
                                ? qsTr("Network status: %1").arg(NetworkClient.statusText)
                                : qsTr("NetworkManager is not running, so the network cannot be checked now. You can connect later in Kova Settings.")
                           font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                           color: Theme.p.textSecondary; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                    Text { text: qsTr("Wi-Fi is %1.").arg(NetworkClient.wifiEnabled
                                ? qsTr("enabled") : qsTr("disabled"))
                           font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                           color: Theme.p.textSecondary }
                    Item { Layout.fillHeight: true }
                }

                // ---- Page 3: You ----------------------------------------------------------
                ColumnLayout {
                    spacing: Theme.px(12)
                    RowLayout {
                        spacing: Theme.px(14)
                        Rectangle {
                            width: Theme.px(56); height: Theme.px(56); radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0; color: Theme.p.accent }
                                GradientStop { position: 1; color: Theme.p.accentViolet } }
                            Text { anchors.centerIn: parent
                                   text: SystemInfo.userName.length
                                       ? SystemInfo.userName.charAt(0).toUpperCase() : "?"
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(24)
                                   font.weight: Font.Bold; color: "#FFFFFF" }
                        }
                        ColumnLayout {
                            Text { text: SystemInfo.userName; font.family: Theme.fontFamily
                                   font.pixelSize: Theme.px(18); font.weight: Font.Bold
                                   color: Theme.p.textPrimary }
                            Text { text: qsTr("Local account on this computer")
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                                   color: Theme.p.textSecondary }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                // ---- Page 4: Ready ----------------------------------------------------------
                ColumnLayout {
                    spacing: Theme.px(12)
                    Text { text: qsTr("You are ready.")
                           font.family: Theme.fontFamily; font.pixelSize: Theme.px(17)
                           color: Theme.p.textPrimary }
                    Text { text: qsTr("Open the launcher with %1 and search anything with %2.")
                           .arg(ShellSettings.launcherShortcut).arg("Ctrl+K")
                           font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                           color: Theme.p.textSecondary; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                    Item { Layout.fillHeight: true }
                }
            }

            // ---- Footer ------------------------------------------------------------
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                KovaButton { text: qsTr("Back"); enabled: window.page > 0
                             onClicked: window.page-- }
                KovaButton { text: window.page < 4 ? qsTr("Next") : qsTr("Start using Kova OS")
                             highlighted: true
                             onClicked: window.page < 4 ? window.page++ : Qt.quit() }
            }
        }
    }
}
