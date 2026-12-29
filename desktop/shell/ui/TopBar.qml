import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Full-width translucent navigation bar.
 *
 * Left: Kova identity and section buttons. Centre: universal search.
 * Right: system status, clock and the user. Every value shown is read from
 * the system; capabilities that are missing are drawn as unavailable.
 */
GlassPanel {
    id: root

    readonly property real barHeight: Theme.px(56)

    height: barHeight + Theme.radiusLg
    radius: Theme.radiusLg
    strong: true

    /*! Puts keyboard focus in the search field. */
    function focusSearch() {
        searchInput.forceActiveFocus()
    }

    // ---- Left: identity and sections ---------------------------------------
    Row {
        anchors.left: parent.left
        anchors.leftMargin: Theme.spaceXl
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Theme.radiusLg / 2
        spacing: Theme.spaceXl

        Row {
            spacing: Theme.spaceMd
            anchors.verticalCenter: parent.verticalCenter

            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(34)
                height: width
                source: Theme.logoSymbol
                sourceSize: Qt.size(width * 2, height * 2)
                smooth: true
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Kova OS")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeTitle
                font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
        }

        Row {
            id: sections
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spaceXs

            Repeater {
                model: [
                    { label: qsTr("Home"), icon: "home", action: "home" },
                    { label: qsTr("Apps"), icon: "grid", action: "apps" },
                    { label: qsTr("System"), icon: "settings", action: "system" },
                    { label: qsTr("Media"), icon: "media", action: "media" },
                    { label: qsTr("Tools"), icon: "tools", action: "tools" }
                ]

                delegate: Rectangle {
                    id: section
                    required property var modelData
                    readonly property bool active: activeSection === modelData.action
                    readonly property bool hovered: sectionMouse.containsMouse

                    width: row.implicitWidth + 2 * Theme.spaceLg
                    height: Theme.px(36)
                    radius: Theme.radiusPill
                    anchors.verticalCenter: parent.verticalCenter
                    color: active ? Theme.p.pillActive : (hovered ? Theme.p.surfaceAlt : "transparent")
                    Behavior on color { ColorAnimation { duration: Theme.durationFast } }

                    Row {
                        id: row
                        anchors.centerIn: parent
                        spacing: Theme.spaceSm
                        Icon {
                            name: section.modelData.icon
                            size: Theme.iconSizeMd
                            anchors.verticalCenter: parent.verticalCenter
                            color: section.active ? Theme.p.accent : Theme.p.textPrimary
                        }
                        Text {
                            text: section.modelData.label
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeBody
                            font.weight: Font.DemiBold
                            color: section.active ? Theme.p.accent : Theme.p.textPrimary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: sectionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: activateSection(section.modelData)
                    }
                }
            }
        }
    }

    // ---- Centre: universal search ------------------------------------------
    property string activeSection: "home"

    function activateSection(section) {
        activeSection = section.action
        switch (section.action) {
        case "home":
            ShellState.closePanels()
            break
        case "apps":
            ShellState.toggleLauncher("pinned")
            break
        case "system":
            ShellState.toggleQuickSettings()
            break
        case "media":
            ShellState.openNotifications()
            break
        default:
            ShellState.showToast(qsTr("The %1 section is not available yet.").arg(section.label))
        }
    }

    Rectangle {
        id: searchPill
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Theme.radiusLg / 2
        width: Theme.px(420)
        height: Theme.px(38)
        radius: Theme.radiusPill
        color: searchMouse.containsMouse || searchInput.activeFocus
            ? Theme.p.glassTintStrong : Theme.p.surfaceAlt
        border.width: 1
        border.color: searchInput.activeFocus ? Theme.p.accent : Theme.p.separator

        Row {
            anchors.fill: parent
            anchors.leftMargin: Theme.spaceMd
            anchors.rightMargin: Theme.spaceSm
            spacing: Theme.spaceSm

            Icon {
                name: "search"
                size: Theme.iconSizeMd
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.p.textSecondary
            }

            TextInput {
                id: searchInput
                anchors.verticalCenter: parent.verticalCenter
                width: searchPill.width - Theme.px(130)
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeBody
                color: Theme.p.textPrimary
                clip: true
                activeFocusOnTab: true
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Search")
                onTextChanged: {
                    ShellState.searchText = text
                    if (text.length > 0 && !ShellState.launcherOpen)
                        ShellState.openLauncher("apps")
                }
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        ShellState.closePanels()
                        event.accepted = true
                    } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Return
                               || event.key === Qt.Key_Enter) {
                        ShellState.launcherOpen = true
                        ShellState.requestLauncherFocus()
                        event.accepted = true
                    }
                }

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !searchInput.text && !searchInput.activeFocus
                    text: qsTr("Search anything...")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.p.textTertiary
                }
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: Theme.spaceSm
            anchors.verticalCenter: parent.verticalCenter
            width: hint.implicitWidth + 2 * Theme.spaceSm
            height: Theme.px(24)
            radius: Theme.radiusSm
            color: Theme.p.surface
            border.width: 1
            border.color: Theme.p.separator
            Text {
                id: hint
                anchors.centerIn: parent
                text: qsTr("Ctrl + K")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeCaption
                color: Theme.p.textSecondary
            }
        }

        MouseArea {
            id: searchMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: searchInput.forceActiveFocus()
        }
    }

    // ---- Right: status, clock, user ------------------------------------------
    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.spaceXl
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Theme.radiusLg / 2
        spacing: Theme.spaceLg

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spaceMd

            component StatusIcon: Item {
                id: status
                property string icon
                property bool available: true
                property string unavailableText: qsTr("Unavailable")
                property real size: Theme.iconSizeMd
                signal activated()

                width: Theme.px(30)
                height: Theme.px(30)

                Icon {
                    anchors.centerIn: parent
                    name: status.icon
                    size: status.size
                    color: status.available ? Theme.p.textPrimary : Theme.p.textDisabled
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (status.available)
                            status.activated()
                        else
                            ShellState.showToast(status.unavailableText)
                    }
                }
            }

            // Light / dark mode switch.
            StatusIcon {
                icon: Theme.isDark ? "moon" : "sun"
                available: true
                onActivated: ShellState.toggleDarkMode()
            }

            StatusIcon {
                icon: "wifi"
                available: SystemInfo.networkAvailable
                unavailableText: qsTr("Network management is not available on this system.")
                onActivated: ShellState.openQuickSettings()
            }

            StatusIcon {
                icon: "bluetooth"
                available: SystemInfo.bluetoothAvailable
                unavailableText: qsTr("Bluetooth is not available on this system.")
                onActivated: ShellState.openQuickSettings()
            }

            StatusIcon {
                icon: "sound"
                available: SystemInfo.audioAvailable
                unavailableText: qsTr("Audio control is not available on this system.")
                onActivated: ShellState.openQuickSettings()
            }

            // Battery: shown only on systems that report one.
            Row {
                anchors.verticalCenter: parent.verticalCenter
                visible: SystemInfo.hasBattery
                spacing: Theme.spaceXs

                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.iconSizeLg
                    height: Theme.iconSizeLg

                    Icon {
                        anchors.centerIn: parent
                        name: "battery"
                        size: Theme.iconSizeLg
                        color: Theme.p.textPrimary
                    }
                    // Fill proportional to the real charge level.
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: Theme.px(-0.5)
                        x: Theme.px(5.5)
                        width: (Theme.iconSizeLg - Theme.px(11)) * (SystemInfo.batteryPercent / 100)
                        height: Theme.px(8)
                        radius: Theme.px(1)
                        color: SystemInfo.batteryCharging ? Theme.p.success : Theme.p.textPrimary
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: SystemInfo.batteryPercent + "%"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeCaption
                    font.weight: Font.DemiBold
                    color: Theme.p.textPrimary
                }
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: Theme.px(24)
            color: Theme.p.separator
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.px(1)

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: SystemInfo.timeText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeHeading
                font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: SystemInfo.shortDateText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeCaption
                color: Theme.p.textSecondary
            }
        }

        // User chip: avatar from AccountsService when present, otherwise the
        // initial of the real account name.
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spaceXs

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(36)
                height: width

                // Avatar picture from AccountsService, clipped to a circle.
                Rectangle {
                    id: avatarClip
                    anchors.fill: parent
                    radius: width / 2
                    clip: true
                    visible: SystemInfo.userAvatar.toString() !== ""
                    Image {
                        anchors.fill: parent
                        source: SystemInfo.userAvatar
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        asynchronous: false
                    }
                }
                Rectangle {
                    id: avatarTile
                    anchors.fill: parent
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.p.accent }
                        GradientStop { position: 1; color: Theme.p.accentViolet }
                    }
                    visible: !avatarClip.visible
                }
                Text {
                    anchors.centerIn: parent
                    visible: avatarTile.visible
                    text: SystemInfo.userName.length ? SystemInfo.userName.charAt(0).toUpperCase() : "?"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeHeading
                    font.weight: Font.Bold
                    color: Theme.p.textOnAccent
                }
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "chevron-down"
                size: Theme.iconSizeSm
                color: Theme.p.textSecondary
            }
        }
    }
}
