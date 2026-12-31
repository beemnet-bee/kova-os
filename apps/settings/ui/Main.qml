import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Kova.Ui
import Kova.Shell

ApplicationWindow {
    id: window

    width: 1040
    height: 700
    minimumWidth: 900
    minimumHeight: 620
    visible: true
    title: qsTr("Kova Settings")
    color: Theme.p.windowBackground

    readonly property var pages: [
        { id: "appearance", label: qsTr("Appearance"), icon: "sun" },
        { id: "display", label: qsTr("Display"), icon: "monitor" },
        { id: "network", label: qsTr("Network"), icon: "wifi" },
        { id: "bluetooth", label: qsTr("Bluetooth"), icon: "bluetooth" },
        { id: "about", label: qsTr("About"), icon: "info" }
    ]
    property string currentPage: "appearance"

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ---- Sidebar ----------------------------------------------------------
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: Theme.px(220)
            color: Theme.p.surfaceAlt

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.px(16)
                spacing: Theme.px(4)

                Row {
                    spacing: Theme.px(10)
                    Layout.bottomMargin: Theme.px(18)
                    Image {
                        width: Theme.px(88); height: Theme.px(18); fillMode: Image.PreserveAspectFit; source: Theme.logoSymbol
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: qsTr("Kova Settings")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.px(16); font.weight: Font.Bold
                        color: Theme.p.textPrimary
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Repeater {
                    model: window.pages

                    delegate: Rectangle {
                        id: pageButton
                        required property var modelData
                        readonly property bool active: window.currentPage === modelData.id
                        Layout.fillWidth: true
                        Layout.preferredHeight: Theme.px(40)
                        radius: Theme.radiusMd
                        color: active ? Theme.p.accentSoft : "transparent"
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.leftMargin: Theme.px(12)
                            spacing: Theme.px(11)
                            Icon { name: pageButton.modelData.icon; size: Theme.px(17)
                                   color: pageButton.active ? Theme.p.accent : Theme.p.textPrimary
                                   anchors.verticalCenter: parent.verticalCenter }
                            Text {
                                text: pageButton.modelData.label
                                font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                                font.weight: Font.Medium
                                color: pageButton.active ? Theme.p.accent : Theme.p.textPrimary
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        MouseArea { anchors.fill: parent; onClicked: window.currentPage = pageButton.modelData.id }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        Rectangle { Layout.fillHeight: true; width: 1; color: Theme.p.separator }

        // ---- Content ----------------------------------------------------------
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Flickable {
                anchors.fill: parent
                anchors.margins: Theme.px(28)
                contentHeight: content.height
                clip: true

                ColumnLayout {
                    id: content
                    width: parent.width
                    spacing: Theme.px(18)

                    // ---- Appearance -------------------------------------------------
                    ColumnLayout {
                        visible: window.currentPage === "appearance"
                        width: parent.width
                        spacing: Theme.px(14)

                        Text {
                            text: qsTr("Appearance")
                            font.family: Theme.fontFamily; font.pixelSize: Theme.px(22); font.weight: Font.Bold
                            color: Theme.p.textPrimary
                        }

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: Theme.px(10)
                            Text { text: qsTr("Theme"); font.family: Theme.fontFamily
                                   font.pixelSize: Theme.px(14); font.weight: Font.DemiBold
                                   color: Theme.p.textSecondary }
                            Row {
                                spacing: Theme.px(10)
                                Repeater {
                                    model: Object.keys(Theme.packs)
                                    delegate: Rectangle {
                                        required property string modelData
                                        readonly property var info: Theme.packs[modelData]
                                        readonly property bool selected: ShellSettings.themePack === modelData
                                        width: Theme.px(110); height: Theme.px(66); radius: Theme.radiusMd
                                        color: selected ? Theme.p.accentSoft : Theme.p.surfaceAlt
                                        border.width: selected ? 2 : 1
                                        border.color: selected ? Theme.p.accent : Theme.p.separator
                                        Column {
                                            anchors.centerIn: parent; spacing: Theme.px(7)
                                            Rectangle { width: Theme.px(38); height: Theme.px(18); radius: Theme.px(9)
                                                        anchors.horizontalCenter: parent.horizontalCenter
                                                        gradient: Gradient {
                                                            GradientStop { position: 0; color: info.accent }
                                                            GradientStop { position: 1; color: info.violet } } }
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
                        }

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: Theme.px(10)
                            Text { text: qsTr("Colour mode"); font.family: Theme.fontFamily
                                   font.pixelSize: Theme.px(14); font.weight: Font.DemiBold
                                   color: Theme.p.textSecondary }
                            Row {
                                spacing: Theme.px(10)
                                Repeater {
                                    model: [{ id: "light", label: qsTr("Light") },
                                            { id: "dark", label: qsTr("Dark") },
                                            { id: "system", label: qsTr("System") }]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool selected: ShellSettings.themeMode === modelData.id
                                        width: Theme.px(110); height: Theme.px(40); radius: Theme.radiusMd
                                        color: selected ? Theme.p.accentSoft : Theme.p.surfaceAlt
                                        border.width: selected ? 2 : 1
                                        border.color: selected ? Theme.p.accent : Theme.p.separator
                                        Text { anchors.centerIn: parent; text: modelData.label
                                               font.family: Theme.fontFamily; font.pixelSize: Theme.px(13.5)
                                               font.weight: selected ? Font.Bold : Font.Medium
                                               color: selected ? Theme.p.accent : Theme.p.textPrimary }
                                        MouseArea { anchors.fill: parent; onClicked: ShellSettings.themeMode = parent.modelData.id }
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: Theme.px(10)
                            Text { text: qsTr("Typeface"); font.family: Theme.fontFamily
                                   font.pixelSize: Theme.px(14); font.weight: Font.DemiBold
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
                                               font.weight: selected ? Font.Bold : Font.Medium
                                               color: selected ? Theme.p.accent : Theme.p.textPrimary }
                                        MouseArea { anchors.fill: parent; onClicked: ShellSettings.fontFamily = parent.modelData.id }
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: Theme.px(10)
                            Text { text: qsTr("Interface scale"); font.family: Theme.fontFamily
                                   font.pixelSize: Theme.px(14); font.weight: Font.DemiBold
                                   color: Theme.p.textSecondary }
                            Row {
                                spacing: Theme.px(10)
                                Repeater {
                                    model: [{ label: qsTr("Compact"), value: 0.78 },
                                            { label: qsTr("Standard"), value: 0.85 },
                                            { label: qsTr("Large"), value: 1.0 }]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool selected:
                                            Math.abs(ShellSettings.density - modelData.value) < 0.01
                                        width: Theme.px(110); height: Theme.px(40); radius: Theme.radiusMd
                                        color: selected ? Theme.p.accentSoft : Theme.p.surfaceAlt
                                        border.width: selected ? 2 : 1
                                        border.color: selected ? Theme.p.accent : Theme.p.separator
                                        Text { anchors.centerIn: parent; text: modelData.label
                                               font.family: Theme.fontFamily; font.pixelSize: Theme.px(13.5)
                                               font.weight: selected ? Font.Bold : Font.Medium
                                               color: selected ? Theme.p.accent : Theme.p.textPrimary }
                                        MouseArea { anchors.fill: parent; onClicked: ShellSettings.density = parent.modelData.value }
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true; spacing: Theme.px(10)
                            Text { text: qsTr("Desktop clock"); font.family: Theme.fontFamily
                                   font.pixelSize: Theme.px(14); font.weight: Font.DemiBold
                                   color: Theme.p.textSecondary }
                            Row {
                                spacing: Theme.px(10)
                                Repeater {
                                    model: [{ id: "classic", label: qsTr("Classic") },
                                            { id: "minimal", label: qsTr("Minimal") },
                                            { id: "analog", label: qsTr("Analog") }]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool selected: ShellSettings.clockStyle === modelData.id
                                        width: Theme.px(110); height: Theme.px(40); radius: Theme.radiusMd
                                        color: selected ? Theme.p.accentSoft : Theme.p.surfaceAlt
                                        border.width: selected ? 2 : 1
                                        border.color: selected ? Theme.p.accent : Theme.p.separator
                                        Text { anchors.centerIn: parent; text: modelData.label
                                               font.family: Theme.fontFamily; font.pixelSize: Theme.px(13.5)
                                               font.weight: selected ? Font.Bold : Font.Medium
                                               color: selected ? Theme.p.accent : Theme.p.textPrimary }
                                        MouseArea { anchors.fill: parent; onClicked: ShellSettings.clockStyle = parent.modelData.id }
                                    }
                                }
                            }
                        }
                    }

                    // ---- Display -------------------------------------------------------
                    ColumnLayout {
                        visible: window.currentPage === "display"
                        width: parent.width; spacing: Theme.px(14)
                        Text { text: qsTr("Display"); font.family: Theme.fontFamily
                               font.pixelSize: Theme.px(22); font.weight: Font.Bold
                               color: Theme.p.textPrimary }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: Theme.px(8)
                            Text { text: qsTr("Brightness"); font.family: Theme.fontFamily
                                   font.pixelSize: Theme.px(14); color: Theme.p.textPrimary }
                            RowLayout {
                                Layout.fillWidth: true
                                KovaSlider {
                                    Layout.fillWidth: true
                                    value: SystemInfo.brightnessLevel
                                    available: SystemInfo.brightnessAvailable
                                    onMoved: newValue => SystemInfo.setBrightness(newValue)
                                    Accessible.name: qsTr("Display brightness")
                                }
                                Text {
                                    text: SystemInfo.brightnessAvailable
                                        ? Math.round(SystemInfo.brightnessLevel * 100) + "%"
                                        : qsTr("Not available")
                                    font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                                    color: Theme.p.textSecondary
                                    Layout.preferredWidth: Theme.px(110)
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                            Text {
                                visible: !SystemInfo.brightnessAvailable
                                text: qsTr("Brightness control needs an active logind session with a backlight device.")
                                font.family: Theme.fontFamily; font.pixelSize: Theme.px(12.5)
                                color: Theme.p.textTertiary
                                Layout.fillWidth: true; wrapMode: Text.WordWrap
                            }
                        }
                    }

                    // ---- Network --------------------------------------------------------
                    ColumnLayout {
                        visible: window.currentPage === "network"
                        width: parent.width; spacing: Theme.px(14)
                        Text { text: qsTr("Network"); font.family: Theme.fontFamily
                               font.pixelSize: Theme.px(22); font.weight: Font.Bold
                               color: Theme.p.textPrimary }
                        Text { text: NetworkClient.statusText; font.family: Theme.fontFamily
                               font.pixelSize: Theme.px(14); color: Theme.p.textSecondary }
                        RowLayout {
                            spacing: Theme.px(10)
                            KovaButton {
                                text: NetworkClient.networkingEnabled ? qsTr("Disable networking")
                                    : qsTr("Enable networking")
                                enabled: NetworkClient.available
                                highlighted: false
                                onClicked: NetworkClient.setNetworkingEnabled(!NetworkClient.networkingEnabled)
                            }
                            KovaButton {
                                text: NetworkClient.wifiEnabled ? qsTr("Turn off Wi-Fi")
                                    : qsTr("Turn on Wi-Fi")
                                enabled: NetworkClient.available
                                onClicked: NetworkClient.setWifiEnabled(!NetworkClient.wifiEnabled)
                            }
                        }
                        Text { text: qsTr("Wi-Fi networks"); font.family: Theme.fontFamily
                               font.pixelSize: Theme.px(14); font.weight: Font.DemiBold
                               color: Theme.p.textSecondary }
                        Text { text: NetworkClient.available
                                    ? qsTr("Scanned networks from NetworkManager appear here.")
                                    : qsTr("NetworkManager is not running, so network state cannot be shown.")
                               font.family: Theme.fontFamily; font.pixelSize: Theme.px(12.5)
                               color: Theme.p.textTertiary; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                    }

                    // ---- Bluetooth --------------------------------------------------------
                    ColumnLayout {
                        visible: window.currentPage === "bluetooth"
                        width: parent.width; spacing: Theme.px(14)
                        Text { text: qsTr("Bluetooth"); font.family: Theme.fontFamily
                               font.pixelSize: Theme.px(22); font.weight: Font.Bold
                               color: Theme.p.textPrimary }
                        RowLayout {
                            spacing: Theme.px(10)
                            KovaButton {
                                text: BluetoothClient.powered ? qsTr("Turn off")
                                    : qsTr("Turn on")
                                enabled: BluetoothClient.available
                                onClicked: BluetoothClient.setPowered(!BluetoothClient.powered)
                            }
                            Text { text: BluetoothClient.available
                                        ? qsTr("Adapter powered: " + BluetoothClient.powered)
                                        : qsTr("BlueZ is not running on this system.")
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(13)
                                   color: Theme.p.textSecondary }
                        }
                    }

                    // ---- About -----------------------------------------------------------
                    ColumnLayout {
                        visible: window.currentPage === "about"
                        width: parent.width; spacing: Theme.px(8)
                        Row {
                            spacing: Theme.px(12)
                            Image { width: Theme.px(150); height: Theme.px(32); fillMode: Image.PreserveAspectFit; source: Theme.logoSymbol }
                            ColumnLayout {
                                Text { text: qsTr("Kova OS"); font.family: Theme.fontFamily
                                       font.pixelSize: Theme.px(24); font.weight: Font.Bold
                                       color: Theme.p.textPrimary }
                                Text { text: qsTr("Version 0.1.0 (development build)")
                                       font.family: Theme.fontFamily; font.pixelSize: Theme.px(13.5)
                                       color: Theme.p.textSecondary }
                            }
                        }
                        Text { text: qsTr("A new desktop experience. Built on Linux.")
                               font.family: Theme.fontFamily; font.pixelSize: Theme.px(14)
                               color: Theme.p.textSecondary }
                        ColumnLayout {
                            spacing: Theme.px(4)
                            Text { text: qsTr("Hostname: " + SystemInfo.hostname)
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(13); color: Theme.p.textSecondary }
                            Text { text: qsTr("Kernel: " + SystemDataProvider.kernelVersion)
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(13); color: Theme.p.textSecondary }
                            Text { text: qsTr("Processor: " + SystemDataProvider.cpuModel)
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(13); color: Theme.p.textSecondary }
                            Text { text: qsTr("Memory: " + SystemDataProvider.memoryTotalMb + " MB")
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(13); color: Theme.p.textSecondary }
                            Text { text: qsTr("Qt version: " + (typeof Qt !== "undefined" ? Qt.application.version : ""))
                                   font.family: Theme.fontFamily; font.pixelSize: Theme.px(13); color: Theme.p.textSecondary }
                        }
                        Text { text: qsTr("Kova OS is an independent project, based on Fedora Linux, and is not affiliated with the Fedora Project, Red Hat or the Qt Company.")
                               font.family: Theme.fontFamily; font.pixelSize: Theme.px(12)
                               color: Theme.p.textTertiary; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                    }
                }
            }
        }
    }
}
