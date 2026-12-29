import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Centered application launcher.
 *
 * Lists only applications that are really installed (freedesktop desktop
 * entries). The sidebar switches between favorites, all applications and the
 * categories that have installed applications. Search text from the top bar
 * filters the grid.
 *
 * Keyboard: arrow keys move the selection, Enter starts the selected
 * application, Escape closes the launcher, Left/Right move between the
 * sidebar and the grid.
 */
GlassPanel {
    id: root

    readonly property real menuWidth: Theme.px(760)
    readonly property real menuHeight: Theme.px(520)
    readonly property real sidebarWidth: Theme.px(220)

    property bool powerMenuOpen: false
    //! Index of the application selected in the grid (keyboard navigation).
    readonly property alias currentAppIndex: grid.currentIndex

    width: menuWidth
    height: menuHeight
    radius: Theme.radiusXl
    strong: true
    elevation: 2

    // ---- Application lists ------------------------------------------------
    function appsMatching(predicate) {
        const result = []
        for (let row = 0; row < AppModel.count; ++row) {
            const app = AppModel.at(row)
            if (predicate(app))
                result.push(app)
        }
        return result
    }

    readonly property var visibleApps: {
        const search = ShellState.searchText.trim().toLowerCase()
        if (search) {
            return appsMatching(app => app.name.toLowerCase().includes(search)
                || (app.genericName && app.genericName.toLowerCase().includes(search)))
        }
        const view = ShellState.launcherView
        if (view === "pinned") {
            const pinned = []
            for (const id of ShellSettings.launcherPinned) {
                if (AppModel.contains(id))
                    pinned.push(AppModel.app(id))
            }
            return pinned
        }
        if (view === "apps")
            return appsMatching(() => true)
        const categories = ShellState.categoryNames[view] || []
        return appsMatching(app => (app.categories || []).some(category => categories.includes(category)))
    }

    readonly property var recentApps: {
        const recent = []
        for (const id of AppModel.recentApps) {
            if (AppModel.contains(id))
                recent.push(AppModel.app(id))
        }
        return recent
    }

    readonly property var availableCategories: {
        const names = []
        for (const name of Object.keys(ShellState.categoryNames)) {
            const categories = ShellState.categoryNames[name]
            if (appsMatching(app => (app.categories || []).some(category => categories.includes(category))).length)
                names.push(name)
        }
        return names
    }

    readonly property var categoryIcons: ({
        "Productivity": "calendar", "Development": "code", "Entertainment": "video",
        "Graphics": "image", "Internet": "globe", "System": "settings"
    })

    readonly property var navEntries: {
        const entries = [
            { id: "home", label: qsTr("Home"), icon: "home" },
            { id: "pinned", label: qsTr("Favorites"), icon: "star" },
            { id: "apps", label: qsTr("All Apps"), icon: "list" }
        ]
        for (const name of availableCategories)
            entries.push({ id: name, label: name, icon: categoryIcons[name] || "apps" })
        return entries
    }

    readonly property string title: {
        if (ShellState.searchText.trim())
            return qsTr("Results")
        switch (ShellState.launcherView) {
        case "pinned": return qsTr("Pinned Apps")
        case "apps": return qsTr("All Apps")
        default: return ShellState.launcherView
        }
    }

    readonly property bool showRecent: !ShellState.searchText.trim()
        && ShellState.launcherView === "pinned" && recentApps.length > 0

    function launchCurrent() {
        if (grid.currentIndex < 0 || grid.currentIndex >= grid.count)
            return
        const app = grid.model[grid.currentIndex]
        if (!AppModel.launch(app.appId))
            ShellState.showToast(AppModel.lastError)
    }

    onVisibleChanged: {
        if (visible)
            grid.forceActiveFocus()
        else
            powerMenuOpen = false
    }
    Connections {
        target: ShellState
        function onLauncherFocusRequestsChanged() {
            if (root.visible)
                grid.forceActiveFocus()
        }
    }

    // ---- Layout ---------------------------------------------------------------
    Row {
        anchors.fill: parent

        // ---- Sidebar ----------------------------------------------------------
        Item {
            id: sidebar
            width: root.sidebarWidth
            height: parent.height

            // User
            Row {
                id: userChip
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.spaceLg
                spacing: Theme.spaceMd

                Rectangle {
                    width: Theme.px(40)
                    height: width
                    radius: width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.p.accent }
                        GradientStop { position: 1; color: Theme.p.accentViolet }
                    }
                    Image {
                        anchors.fill: parent
                        visible: SystemInfo.userAvatar.toString() !== ""
                        source: SystemInfo.userAvatar
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        asynchronous: false
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: SystemInfo.userAvatar.toString() === ""
                        text: SystemInfo.userName.length ? SystemInfo.userName.charAt(0).toUpperCase() : "?"
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeTitle
                        font.weight: Font.Bold
                        color: Theme.p.textOnAccent
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        text: SystemInfo.userName
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeBody
                        font.weight: Font.Bold
                        color: Theme.p.textPrimary
                    }
                    Text {
                        text: qsTr("Local account")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeCaption
                        color: Theme.p.textSecondary
                    }
                }
            }

            // Navigation
            Column {
                id: nav
                anchors.top: userChip.bottom
                anchors.topMargin: Theme.spaceLg
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.spaceLg
                spacing: Theme.spaceXs

                Repeater {
                    model: root.navEntries

                    delegate: Rectangle {
                        id: navItem
                        required property var modelData
                        readonly property bool active: ShellState.launcherView === modelData.id && modelData.id !== "home"

                        width: nav.width
                        height: Theme.px(36)
                        radius: Theme.radiusMd
                        color: active ? Theme.p.pillActive : (navMouse.containsMouse ? Theme.p.surfaceAlt : "transparent")
                        Behavior on color { ColorAnimation { duration: Theme.durationFast } }

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: Theme.spaceMd
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Theme.spaceMd

                            Icon {
                                name: navItem.modelData.icon
                                size: Theme.iconSizeMd
                                anchors.verticalCenter: parent.verticalCenter
                                color: navItem.active ? Theme.p.accent : Theme.p.textPrimary
                            }
                            Text {
                                text: navItem.modelData.label
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeBody
                                font.weight: navItem.active ? Font.Bold : Font.DemiBold
                                anchors.verticalCenter: parent.verticalCenter
                                color: navItem.active ? Theme.p.accent : Theme.p.textPrimary
                            }
                        }

                        MouseArea {
                            id: navMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (navItem.modelData.id === "home")
                                    ShellState.closePanels()
                                else
                                    ShellState.launcherView = navItem.modelData.id
                            }
                        }
                    }
                }
            }

            // Power menu
            Rectangle {
                id: powerRow
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.spaceLg
                height: Theme.px(40)
                radius: Theme.radiusMd
                color: powerMouse.containsMouse ? Theme.p.surfaceAlt : "transparent"

                Row {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: Theme.spaceMd
                    anchors.rightMargin: Theme.spaceMd
                    anchors.verticalCenter: parent.verticalCenter
                    Icon {
                        name: "power"
                        size: Theme.iconSizeMd
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.p.textPrimary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: Theme.spaceMd
                        text: qsTr("Power Menu")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeBody
                        font.weight: Font.DemiBold
                        color: Theme.p.textPrimary
                    }
                    Item { width: parent.width - Theme.px(150); height: 1 }
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "chevron-right"
                        size: Theme.iconSizeSm
                        color: Theme.p.textSecondary
                    }
                }
                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: root.powerMenuOpen = !root.powerMenuOpen
                }
            }

            // Session actions. They need the session service that the
            // functional-desktop milestone connects; until then they explain.
            Rectangle {
                id: powerPopup
                visible: root.powerMenuOpen
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: powerRow.top
                anchors.bottomMargin: Theme.spaceSm
                anchors.margins: Theme.spaceLg
                height: visible ? popupColumn.implicitHeight + 2 * Theme.spaceSm : 0
                radius: Theme.radiusMd
                color: Theme.reducedTransparency ? Theme.p.surface : Theme.p.glassTintStrong
                border.width: 1
                border.color: Theme.p.separator

                Column {
                    id: popupColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Theme.spaceSm
                    spacing: Theme.spaceXs

                    Repeater {
                        model: [
                            { icon: "lock", label: qsTr("Lock") },
                            { icon: "logout", label: qsTr("Log Out") },
                            { icon: "restart", label: qsTr("Restart") },
                            { icon: "power", label: qsTr("Power Off") }
                        ]

                        delegate: Rectangle {
                            id: action
                            required property var modelData
                            readonly property string actionLabel: modelData.label
                            readonly property string actionIcon: modelData.icon

                            width: parent.width
                            height: Theme.px(34)
                            radius: Theme.radiusSm
                            color: actionMouse.containsMouse ? Theme.p.surfaceAlt : "transparent"

                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: Theme.spaceSm
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Theme.spaceMd
                                Icon {
                                    name: action.actionIcon
                                    size: Theme.iconSizeMd
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.p.textPrimary
                                }
                                Text {
                                    text: action.actionLabel
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeBody
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.p.textPrimary
                                }
                            }
                            MouseArea {
                                id: actionMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    ShellState.closePanels()
                                    ShellState.showToast(qsTr("%1 is not connected yet; it arrives with the session milestone.")
                                        .arg(action.actionLabel))
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            width: 1
            height: parent.height
            color: Theme.p.separator
        }

        // ---- Content ----------------------------------------------------------
        Item {
            id: pane
            width: parent.width - sidebar.width - 1
            height: parent.height

            Item {
                id: header
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.spaceLg
                height: Theme.px(28)

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.title
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeHeading
                    font.weight: Font.Bold
                    color: Theme.p.textPrimary
                }
                Row {
                    id: allAppsLink
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: ShellState.launcherView === "pinned" && !ShellState.searchText.trim()
                    spacing: Theme.spaceXs
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("All Apps")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeBody
                        color: Theme.p.textSecondary
                    }
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "arrow-right"
                        size: Theme.iconSizeSm
                        color: Theme.p.textSecondary
                    }
                }
                MouseArea {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: allAppsLink.implicitWidth + 2 * Theme.spaceSm
                    height: parent.height
                    enabled: allAppsLink.visible
                    onClicked: ShellState.launcherView = "apps"
                }
            }

            Column {
                id: recent
                visible: root.showRecent
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.spaceLg
                spacing: Theme.spaceSm

                Text {
                    text: qsTr("Recent")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeHeading
                    font.weight: Font.Bold
                    color: Theme.p.textPrimary
                }
                Row {
                    spacing: Theme.spaceLg
                    Repeater {
                        model: root.recentApps
                        delegate: Item {
                            id: recentItem
                            required property var modelData
                            readonly property var app: modelData
                            width: recentRow.implicitWidth
                            height: recentRow.implicitHeight

                            Row {
                                id: recentRow
                                spacing: Theme.spaceMd
                                Image {
                                    visible: recentItem.app.iconPath.toString() !== ""
                                    width: Theme.px(32)
                                    height: width
                                    source: recentItem.app.iconPath
                                    sourceSize: Qt.size(width * 2, height * 2)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    asynchronous: false
                                }
                                Column {
                                    Text {
                                        text: recentItem.app.name
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeBody
                                        font.weight: Font.DemiBold
                                        color: Theme.p.textPrimary
                                    }
                                    Text {
                                        visible: recentItem.app.comment !== ""
                                        text: recentItem.app.comment
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeCaption
                                        color: Theme.p.textSecondary
                                    }
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: AppModel.launch(recentItem.app.appId)
                            }
                        }
                    }
                }
            }

            GridView {
                id: grid
                anchors.top: header.bottom
                anchors.topMargin: Theme.spaceMd
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: recent.visible ? recent.top : parent.bottom
                anchors.bottomMargin: recent.visible ? Theme.spaceMd : Theme.spaceLg
                anchors.leftMargin: Theme.spaceLg
                anchors.rightMargin: Theme.spaceLg
                clip: true
                cellWidth: width / 5
                cellHeight: Theme.px(104)
                currentIndex: 0
                model: root.visibleApps
                onCountChanged: currentIndex = Math.min(currentIndex, Math.max(0, count - 1))

                highlight: Rectangle {
                    radius: Theme.radiusMd
                    color: Theme.p.accentSoft
                    border.width: 1
                    border.color: Theme.p.accent
                }
                highlightMoveDuration: Theme.durationFast

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        root.launchCurrent()
                        event.accepted = true
                    } else if (event.key === Qt.Key_Left && grid.currentIndex % 5 === 0) {
                        nav.forceActiveFocus()
                        event.accepted = true
                    }
                }

                delegate: AppTile {
                    required property var modelData
                    width: grid.cellWidth
                    height: grid.cellHeight
                    label: modelData.name
                    source: modelData.iconPath.toString() !== "" ? modelData.iconPath : ""
                    badgeText: modelData.iconPath.toString() !== "" ? "" : modelData.name.charAt(0).toUpperCase()
                    tileColor: Theme.p.accentSoft
                    selected: GridView.isCurrentItem
                    onActivated: {
                        if (AppModel.launch(modelData.appId))
                            ShellState.closePanels()
                        else
                            ShellState.showToast(AppModel.lastError)
                    }
                }

                // Shown when nothing is installed or nothing matches.
                Column {
                    anchors.centerIn: parent
                    visible: grid.count === 0
                    spacing: Theme.spaceSm
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: "search"
                        size: Theme.iconSizeXl
                        color: Theme.p.textTertiary
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: ShellState.searchText.trim()
                            ? qsTr("No applications match your search.")
                            : qsTr("No applications found")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeBody
                        color: Theme.p.textSecondary
                    }
                }
            }
        }
    }
}
