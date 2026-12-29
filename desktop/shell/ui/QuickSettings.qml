import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Control center on the right of the desktop.
 *
 * Dark mode works now. Controls for network, Bluetooth, audio, brightness,
 * airplane mode and battery saving light up as their system services are
 * connected (milestone 3); until then each control explains what is missing
 * and never reports a state it did not read from the system.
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
        spacing: Theme.spaceLg

        // ---- Header ---------------------------------------------------------
        Item {
            width: parent.width
            height: Theme.px(28)

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Quick Settings")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeHeading
                font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
            Item {
                id: settingsButton
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.iconSizeLg
                height: Theme.iconSizeLg

                Icon {
                    anchors.centerIn: parent
                    name: "settings"
                    size: Theme.iconSizeMd
                    color: Theme.p.textSecondary
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -Theme.spaceSm
                    onClicked: {
                        if (AppModel.contains("org.kovaos.Settings"))
                            AppModel.launch("org.kovaos.Settings")
                        else
                            ShellState.showToast(qsTr("Kova Settings is not installed yet."))
                    }
                }
            }
        }

        // ---- Main toggles ------------------------------------------------------
        Row {
            spacing: Theme.spaceMd

            component ToggleTile: Rectangle {
                id: tile
                property string icon
                property bool active: false
                property bool available: true
                property string unavailableText: qsTr("Not available on this system.")
                signal toggled()

                width: Theme.px(58)
                height: width
                radius: Theme.radiusMd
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
                    size: Theme.iconSizeXl
                    color: tile.active ? Theme.p.textOnAccent : (tile.available ? Theme.p.textPrimary : Theme.p.textDisabled)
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
        // explains itself instead of displaying a made-up level.
        component SliderRow: Item {
            id: sliderRow
            property string icon
            property string valueText
            property string accessibleName
            property string pendingFeature

            width: parent.width
            height: Theme.px(28)

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spaceMd

                Icon {
                    name: sliderRow.icon
                    size: Theme.iconSizeMd
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.p.textPrimary
                }
                KovaSlider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: sliderRow.width - Theme.iconSizeMd - Theme.px(44) - 2 * Theme.spaceMd
                    available: false
                    Accessible.name: sliderRow.accessibleName
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.px(44)
                    horizontalAlignment: Text.AlignRight
                    text: sliderRow.valueText
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeCaption
                    font.weight: Font.DemiBold
                    color: Theme.p.textSecondary
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.pending(sliderRow.pendingFeature)
            }
        }

        SliderRow {
            icon: "sun"
            valueText: SystemInfo.brightnessAvailable
                ? Math.round(SystemInfo.brightnessLevel * 100) + "%" : "—"
            accessibleName: qsTr("Display brightness")
            pendingFeature: qsTr("Brightness control")
        }
        SliderRow {
            icon: "sound"
            valueText: "—"
            accessibleName: qsTr("Volume")
            pendingFeature: qsTr("Volume control")
        }

        // ---- Secondary toggles ---------------------------------------------------
        Row {
            spacing: Theme.spaceMd

            component SmallTile: Rectangle {
                id: small
                property string icon
                property string label
                property bool active: false
                property bool available: true
                signal toggled()

                width: (root.panelWidth - 2 * Theme.spaceLg - 2 * Theme.spaceMd) / 3
                height: Theme.px(72)
                radius: Theme.radiusMd
                color: small.active ? Theme.p.accent
                    : (smallMouse.containsMouse ? Theme.p.surfaceAlt : Theme.p.tileInactive)
                border.width: 1
                border.color: small.active ? "transparent" : Theme.p.tileInactiveBorder
                opacity: small.available ? 1 : 0.5

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 2 * Theme.spaceXs
                    spacing: Theme.spaceXs
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: small.icon
                        size: Theme.iconSizeLg
                        color: small.active ? Theme.p.textOnAccent : (small.available ? Theme.p.textPrimary : Theme.p.textDisabled)
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        text: small.label
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeCaption
                        font.weight: Font.DemiBold
                        color: small.active ? Theme.p.textOnAccent : (small.available ? Theme.p.textPrimary : Theme.p.textDisabled)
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
                label: qsTr("Airplane Mode")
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
                label: qsTr("Battery Saver")
                available: SystemInfo.powerManagementAvailable && SystemInfo.hasBattery
                onToggled: root.pending("Battery saver")
            }
        }

        // ---- Media ---------------------------------------------------------------
        Rectangle {
            width: parent.width
            height: Theme.px(72)
            radius: Theme.radiusMd
            color: Theme.p.surfaceAlt
            border.width: 1
            border.color: Theme.p.separator

            Row {
                anchors.left: parent.left
                anchors.leftMargin: Theme.spaceMd
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spaceMd

                Rectangle {
                    width: Theme.px(48)
                    height: width
                    radius: Theme.radiusSm
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.p.accentViolet }
                        GradientStop { position: 1; color: Theme.p.accent }
                    }
                    Icon {
                        anchors.centerIn: parent
                        name: "music"
                        size: Theme.iconSizeXl
                        color: Theme.p.textOnAccent
                    }
                    anchors.verticalCenter: parent.verticalCenter
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - Theme.px(48) - 2 * Theme.spaceMd
                    spacing: Theme.px(2)
                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: SystemInfo.mediaControlsAvailable
                            ? qsTr("Media controls are not connected yet.") : qsTr("No media playing")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeBody
                        font.weight: Font.DemiBold
                        color: Theme.p.textPrimary
                    }
                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: qsTr("Player controls arrive with the media integration milestone.")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeCaption
                        color: Theme.p.textSecondary
                    }
                }
            }
        }
    }

    function pending(feature) {
        ShellState.showToast(qsTr("%1 is not connected yet; it arrives in a later milestone.").arg(feature))
    }
}
