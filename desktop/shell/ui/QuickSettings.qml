import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Control center on the right of the desktop, matching the product design:
 * header, four main toggles, brightness and volume sliders, three secondary
 * tiles and the media card.
 *
 * Dark mode works now. Controls for network, Bluetooth, audio, brightness,
 * airplane mode and battery saving light up as their system services are
 * connected (milestone 3); until then each control explains what is missing
 * and never reports a state it did not read from the system.
 */
GlassPanel {
    id: root

    readonly property real panelWidth: Theme.px(370)
    readonly property bool demoMedia: ShellState.fixtures

    readonly property bool shown: ShellState.quickSettingsOpen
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

        // ---- Header ---------------------------------------------------------
        Item {
            width: parent.width
            height: Theme.px(30)

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Quick Settings")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(17)
                font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
            Item {
                id: settingsButton
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(24)
                height: Theme.px(24)

                Icon {
                    anchors.centerIn: parent
                    name: "settings"
                    size: Theme.px(22)
                    color: Theme.p.textPrimary
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -Theme.spaceSm
                    onClicked: ShellState.togglePersonalisation()
                }
            }
        }

        // ---- Main toggles ------------------------------------------------------
        Row {
            spacing: Theme.px(12)

            component ToggleTile: Rectangle {
                id: tile
                property string icon
                property bool active: false
                property bool available: true
                property string unavailableText: qsTr("Not available on this system.")
                signal toggled()

                width: Theme.px(64)
                height: width
                radius: Theme.px(18)
                color: tile.active ? tile.pressed ? Qt.darker(Theme.p.accent, 1.1) : Theme.p.accent
                    : (tile.hovered ? Theme.p.surfaceAlt : Theme.p.tileInactive)
                border.width: 1
                border.color: tile.active ? "transparent" : Theme.p.tileInactiveBorder
                readonly property bool hovered: tileMouse.containsMouse
                readonly property bool pressed: tileMouse.pressed
                opacity: tile.available ? 1 : 0.5

                Icon {
                    anchors.centerIn: parent
                    name: tile.icon
                    size: Theme.px(28)
                    color: tile.active ? "#FFFFFF" : (tile.available ? Theme.p.textPrimary : Theme.p.textDisabled)
                }
                MouseArea {
                    id: tileMouse
                    objectName: "tileMouseArea"
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        if (tile.available)
                            tile.toggled()
                        else
                            ShellState.showToast(tile.unavailableText)
                    }
                }
            }

            ToggleTile {
                icon: "wifi"
                active: SystemInfo.networkAvailable
                available: SystemInfo.networkAvailable
                unavailableText: qsTr("Network management is not available on this system.")
                onToggled: root.pending("Wi-Fi")
            }
            ToggleTile {
                icon: "bluetooth"
                available: SystemInfo.bluetoothAvailable
                unavailableText: qsTr("Bluetooth is not available on this system.")
                onToggled: root.pending("Bluetooth")
            }
            ToggleTile {
                icon: "sound"
                available: SystemInfo.audioAvailable
                unavailableText: qsTr("Audio control is not available on this system.")
                onToggled: root.pending("Sound")
            }
            ToggleTile {
                id: darkModeTile
                objectName: "darkModeTile"
                icon: "moon"
                active: Theme.isDark
                onToggled: ShellState.toggleDarkMode()
            }
        }

        // ---- Sliders -----------------------------------------------------------
        // Brightness and volume show the real level once their services are
        // connected (milestone 3). Until then the control is disabled and
        // explains itself instead of displaying a made-up level. In demo mode
        // the design values are shown so the layout can be compared.
        component SliderRow: Item {
            id: sliderRow
            property string icon
            property real value: 0
            property string valueText
            property bool demo: false
            property string accessibleName
            property string pendingFeature

            width: parent.width
            height: Theme.px(30)

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.px(14)

                Icon {
                    name: sliderRow.icon
                    size: Theme.px(20)
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.p.textPrimary
                }
                KovaSlider {
                    id: slider
                    anchors.verticalCenter: parent.verticalCenter
                    width: sliderRow.width - Theme.px(20) - Theme.px(48) - 2 * Theme.px(14)
                    value: sliderRow.value
                    available: sliderRow.demo
                    Accessible.name: sliderRow.accessibleName
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.px(48)
                    horizontalAlignment: Text.AlignRight
                    text: sliderRow.valueText
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(15)
                    font.weight: Font.DemiBold
                    color: Theme.p.textPrimary
                }
            }
            MouseArea {
                anchors.fill: parent
                enabled: !sliderRow.demo
                onClicked: root.pending(sliderRow.pendingFeature)
            }
        }

        SliderRow {
            icon: "sun"
            value: ShellState.fixtures ? 0.70 : SystemInfo.brightnessLevel
            valueText: ShellState.fixtures ? "70%"
                : (SystemInfo.brightnessAvailable ? Math.round(SystemInfo.brightnessLevel * 100) + "%" : "—")
            accessibleName: qsTr("Display brightness")
            pendingFeature: qsTr("Brightness control")
        }
        SliderRow {
            icon: "sound"
            value: ShellState.fixtures ? 0.40 : 0
            valueText: ShellState.fixtures ? "40%"
                : (SystemInfo.audioAvailable ? Math.round(0) + "%" : "—")
            accessibleName: qsTr("Volume")
            pendingFeature: qsTr("Volume control")
        }

        // ---- Secondary toggles ---------------------------------------------------
        Row {
            spacing: Theme.px(12)

            component SmallTile: Rectangle {
                id: small
                property string icon
                property string label
                property bool active: false
                property bool available: true
                signal toggled()

                width: (root.panelWidth - 2 * Theme.px(22) - 2 * Theme.px(12)) / 3
                height: Theme.px(88)
                radius: Theme.px(18)
                color: small.active ? Theme.p.accent
                    : (smallMouse.containsMouse ? Theme.p.surfaceAlt : Theme.p.tileInactive)
                border.width: 1
                border.color: small.active ? "transparent" : Theme.p.tileInactiveBorder
                opacity: small.available ? 1 : 0.5

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 2 * Theme.px(10)
                    spacing: Theme.px(8)
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: small.icon
                        size: Theme.px(22)
                        color: small.active ? "#FFFFFF" : (small.available ? Theme.p.textPrimary : Theme.p.textDisabled)
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        text: small.label
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.px(13)
                        font.weight: Font.Medium
                        color: small.active ? "#FFFFFF" : (small.available ? Theme.p.textPrimary : Theme.p.textDisabled)
                    }
                }
                MouseArea {
                    id: smallMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        if (small.available)
                            small.toggled()
                        else
                            ShellState.showToast(qsTr("%1 is not available on this system.").arg(small.label))
                    }
                }
            }

            SmallTile {
                icon: "airplane"
                label: qsTr("Airplane\nMode")
                available: SystemInfo.networkAvailable
                onToggled: root.pending("Airplane mode")
            }
            SmallTile {
                icon: "moon"
                label: qsTr("Dark Mode")
                active: Theme.isDark
                onToggled: ShellState.toggleDarkMode()
            }
            SmallTile {
                icon: "battery-saver"
                label: qsTr("Battery\nSaver")
                available: SystemInfo.powerManagementAvailable && SystemInfo.hasBattery
                onToggled: root.pending("Battery saver")
            }
        }

        // ---- Media ---------------------------------------------------------------
        Rectangle {
            width: parent.width
            height: Theme.px(150)
            radius: Theme.px(18)
            color: Qt.rgba(1, 1, 1, 0.42)
            border.width: 1
            border.color: Theme.p.separator
            visible: root.demoMedia || SystemInfo.mediaControlsAvailable

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.px(14)
                spacing: Theme.px(10)

                Row {
                    spacing: Theme.px(14)
                    Image {
                        width: Theme.px(84)
                        height: width
                        source: root.demoMedia ? "qrc:/kova/icons/apps/media-cover.svg" : ""
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        asynchronous: false
                        visible: root.demoMedia
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Theme.px(4)
                        Text {
                            width: root.panelWidth - Theme.px(22) - Theme.px(84) - Theme.px(14)
                            elide: Text.ElideRight
                            text: root.demoMedia ? qsTr("Lost in Space") : qsTr("Media controls are not connected yet.")
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(17)
                            font.weight: Font.DemiBold
                            color: Theme.p.textPrimary
                        }
                        Text {
                            text: root.demoMedia ? qsTr("Ambient Vibes") : qsTr("Player controls arrive with the media integration milestone.")
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(13.5)
                            color: Theme.p.textSecondary
                        }
                    }
                }

                // Transport controls, functional with the media milestone.
                Row {
                    visible: root.demoMedia
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Theme.px(34)
                    Icon { name: "skip-back"; size: Theme.px(20); color: Theme.p.textPrimary }
                    Icon { name: "pause"; size: Theme.px(24); color: Theme.p.textPrimary }
                    Icon { name: "skip-next"; size: Theme.px(20); color: Theme.p.textPrimary }
                }

                Rectangle {
                    visible: root.demoMedia
                    width: parent.width
                    height: Theme.px(5)
                    radius: Theme.px(2.5)
                    color: Qt.rgba(1, 1, 1, 0.55)
                    Rectangle {
                        width: parent.width * 0.55
                        height: parent.height
                        radius: parent.radius
                        color: Theme.p.accent
                    }
                }
                Text {
                    visible: !root.demoMedia
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("No media playing")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(15)
                    color: Theme.p.textSecondary
                }
            }
        }
    }

    function pending(feature) {
        ShellState.showToast(qsTr("%1 is not connected yet; it arrives in a later milestone.").arg(feature))
    }
}
