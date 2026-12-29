import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Full-width navigation bar.
 *
 * A soft dark gradient scrim over the wallpaper (as in the product design)
 * with the identity, section navigation, universal search and the status
 * area. Every value shown is read from the system; capabilities that are
 * missing are drawn as unavailable.
 */
Item {
    id: root

    readonly property real barHeight: Theme.px(60)

    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: barHeight

    /*! Puts keyboard focus in the search field. */
    function focusSearch() {
        searchInput.forceActiveFocus()
    }

    // Soft scrim fading towards the bottom, over the wallpaper.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(0.02, 0.05, 0.13, 0.44) }
            GradientStop { position: 0.55; color: Qt.rgba(0.02, 0.05, 0.13, 0.24) }
            GradientStop { position: 1; color: Qt.rgba(0.02, 0.05, 0.13, 0.10) }
        }
    }

    // ---- Left: identity and sections ---------------------------------------
    Row {
        anchors.left: parent.left
        anchors.leftMargin: Theme.px(22)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.px(24)

        Row {
            spacing: Theme.px(11)
            anchors.verticalCenter: parent.verticalCenter

            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(40)
                height: width
                source: Theme.logoSymbol
                sourceSize: Qt.size(width * 2, height * 2)
                smooth: true
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Kova OS")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(18)
                font.weight: Font.Bold
                color: "#FFFFFF"
            }
        }

        Row {
            id: sections
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.px(8)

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

                    width: row.implicitWidth + 2 * Theme.px(19)
                    height: Theme.px(40)
                    radius: Theme.radiusPill
                    anchors.verticalCenter: parent.verticalCenter
                    color: active ? Theme.p.accent : (hovered ? Qt.rgba(1, 1, 1, 0.14) : "transparent")
                    Behavior on color { ColorAnimation { duration: Theme.durationFast } }

                    Row {
                        id: row
                        anchors.centerIn: parent
                        spacing: Theme.px(9)
                        Icon {
                            name: section.modelData.icon
                            size: Theme.px(19)
                            anchors.verticalCenter: parent.verticalCenter
                            color: "#FFFFFF"
                        }
                        Text {
                            text: section.modelData.label
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(15)
                            font.weight: Font.Medium
                            color: "#FFFFFF"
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

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: Theme.px(26)
            color: Qt.rgba(1, 1, 1, 0.30)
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
        anchors.horizontalCenterOffset: Theme.px(66)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(352)
        height: Theme.px(46)
        radius: Theme.radiusPill
        color: searchMouse.containsMouse || searchInput.activeFocus
            ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.18)
        border.width: 1
        border.color: searchInput.activeFocus ? Qt.rgba(1, 1, 1, 0.75) : Qt.rgba(1, 1, 1, 0.42)

        Row {
            anchors.fill: parent
            anchors.leftMargin: Theme.px(16)
            anchors.rightMargin: Theme.px(10)
            spacing: Theme.px(10)

            Icon {
                name: "search"
                size: Theme.px(19)
                anchors.verticalCenter: parent.verticalCenter
                color: "#FFFFFF"
            }

            TextInput {
                id: searchInput
                anchors.verticalCenter: parent.verticalCenter
                width: searchPill.width - Theme.px(150)
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(15)
                color: "#FFFFFF"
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
                    font.pixelSize: Theme.px(15)
                    color: Qt.rgba(1, 1, 1, 0.75)
                }
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: Theme.px(8)
            anchors.verticalCenter: parent.verticalCenter
            width: hint.implicitWidth + 2 * Theme.px(10)
            height: Theme.px(28)
            radius: Theme.px(8)
            color: Qt.rgba(1, 1, 1, 0.22)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.35)
            Text {
                id: hint
                anchors.centerIn: parent
                text: qsTr("Ctrl + K")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(12.5)
                color: "#FFFFFF"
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
        anchors.rightMargin: Theme.px(22)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.px(21)

        component StatusIcon: Item {
            id: status
            property string icon
            property bool available: true
            property string unavailableText: qsTr("Unavailable")
            property real size: Theme.px(21)
            signal activated()

            width: Theme.px(26)
            height: Theme.px(26)

            Icon {
                anchors.centerIn: parent
                name: status.icon
                size: status.size
                color: "#FFFFFF"
                opacity: status.available ? 1 : 0.45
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

        StatusIcon {
            icon: Theme.isDark ? "moon" : "sun"
            available: true
            size: Theme.px(22)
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
            spacing: Theme.px(7)

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(26)
                height: Theme.px(26)

                Icon {
                    anchors.centerIn: parent
                    name: "battery"
                    size: Theme.px(26)
                    color: "#FFFFFF"
                }
                // Fill proportional to the real charge level.
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: Theme.px(-1)
                    x: Theme.px(4)
                    width: (Theme.px(26) - Theme.px(9)) * (SystemInfo.batteryPercent / 100)
                    height: Theme.px(9)
                    radius: Theme.px(1.5)
                    color: SystemInfo.batteryCharging ? Theme.p.success : "#FFFFFF"
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: SystemInfo.batteryPercent + "%"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(14)
                font.weight: Font.DemiBold
                color: "#FFFFFF"
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: Theme.px(30)
            color: Qt.rgba(1, 1, 1, 0.30)
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.px(1)

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: SystemInfo.timeText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(16)
                font.weight: Font.DemiBold
                color: "#FFFFFF"
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: SystemInfo.shortDateText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(11.5)
                color: Qt.rgba(1, 1, 1, 0.85)
            }
        }

        // User chip: avatar from AccountsService when present, otherwise the
        // initial of the real account name.
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.px(4)

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(42)
                height: width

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
                    font.pixelSize: Theme.px(17)
                    font.weight: Font.Bold
                    color: "#FFFFFF"
                }
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "chevron-down"
                size: Theme.px(13)
                color: Qt.rgba(1, 1, 1, 0.85)
            }
        }
    }
}
