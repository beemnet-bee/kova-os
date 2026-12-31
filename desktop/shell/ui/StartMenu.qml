import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Centered application launcher, matching the product design sheet.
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

    readonly property real menuWidth: Theme.px(1060)
    readonly property real menuHeight: Math.max(Theme.px(620), (parent ? parent.height * 0.75 : Theme.px(620)))
    readonly property real sidebarWidth: Theme.px(248)

    property bool powerMenuOpen: false

    //! Index of the application selected in the grid (keyboard navigation).
    readonly property alias currentAppIndex: grid.currentIndex
    //! Number of grid columns, for keyboard navigation tests.
    readonly property int gridColumns: Math.max(1, Math.floor(grid.width / grid.cellWidth))

    readonly property bool shown: ShellState.launcherOpen
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.95
    visible: opacity > 0.01
    Behavior on opacity { NumberAnimation { duration: Theme.durationNormal; easing.type: Theme.easingDecelerate } }
    Behavior on scale { NumberAnimation { duration: Theme.durationNormal; easing.type: Theme.easingDecelerate } }

    width: menuWidth
    height: menuHeight
    radius: Theme.px(24)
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
        // Referencing count keeps this binding alive across model refreshes;
        // the Q_INVOKABLE lookups below do not notify on their own.
        const modelCount = AppModel.count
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
        if (view === "favorites") {
            const favorites = []
            for (const id of ShellSettings.favorites) {
                if (AppModel.contains(id))
                    favorites.push(AppModel.app(id))
            }
            return favorites
        }
        if (view === "apps")
            return appsMatching(() => true)
        const categories = ShellState.categoryNames[view] || []
        return appsMatching(app => (app.categories || []).some(category => categories.includes(category)))
    }

    readonly property var recommendedApps: {
        const modelCount = AppModel.count
        const ids = ShellState.fixtures ? ShellState.demoRecommended : AppModel.recentApps
        const apps = []
        for (const id of ids) {
            if (AppModel.contains(id))
                apps.push(AppModel.app(id))
        }
        return apps
    }

    readonly property bool showRecommended: recommendedApps.length > 0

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
            { id: "pinned", label: qsTr("Home"), icon: "home" },
            { id: "favorites", label: qsTr("Favorites"), icon: "star" },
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
        case "favorites": return qsTr("Favorites")
        case "apps": return qsTr("All Apps")
        default: return ShellState.launcherView
        }
    }

    function launchCurrent() {
        if (grid.currentIndex < 0 || grid.currentIndex >= grid.count)
            return
        const app = grid.model[grid.currentIndex]
        if (!AppModel.launch(app.appId))
            ShellState.showToast(AppModel.lastError)
    }

    onShownChanged: {
        if (shown)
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
                anchors.margins: Theme.px(20)
                spacing: Theme.px(12)

                Item {
                    width: Theme.px(52)
                    height: width
                    anchors.verticalCenter: parent.verticalCenter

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
                        font.pixelSize: Theme.px(21)
                        font.weight: Font.Bold
                        color: "#FFFFFF"
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.px(3)
                    Row {
                        spacing: Theme.px(6)
                        Text {
                            text: SystemInfo.userName
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(16)
                            font.weight: Font.DemiBold
                            color: Theme.p.textPrimary
                        }
                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "chevron-down"
                            size: Theme.px(13)
                            color: Theme.p.textSecondary
                        }
                    }
                    Row {
                        spacing: Theme.px(6)
                        visible: ShellState.fixtures
                        Rectangle {
                            width: Theme.px(9)
                            height: Theme.px(9)
                            radius: width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.p.success
                        }
                        Text {
                            text: qsTr("Online")
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(12.5)
                            color: Theme.p.textSecondary
                        }
                    }
                    Text {
                        visible: !ShellState.fixtures
                        text: qsTr("Local account")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.px(12.5)
                        color: Theme.p.textSecondary
                    }
                }
            }

            // Navigation
            Column {
                id: nav
                anchors.top: userChip.bottom
                anchors.topMargin: Theme.px(18)
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: Theme.px(20)
                anchors.rightMargin: Theme.px(20)
                spacing: Theme.px(3)

                Repeater {
                    model: root.navEntries

                    delegate: Rectangle {
                        id: navItem
                        required property var modelData
                        readonly property bool active: ShellState.launcherView === modelData.id && modelData.id !== "home"

                        width: nav.width
                        height: Theme.px(41)
                        radius: Theme.radiusPill
                        color: active ? Theme.p.accentSoft : (navMouse.containsMouse ? Theme.p.surfaceAlt : "transparent")
                        Behavior on color { ColorAnimation { duration: Theme.durationFast } }

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: Theme.px(14)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Theme.px(13)

                            Icon {
                                name: navItem.modelData.icon
                                size: Theme.px(20)
                                anchors.verticalCenter: parent.verticalCenter
                                color: navItem.active ? Theme.p.accent : Theme.p.textPrimary
                            }
                            Text {
                                text: navItem.modelData.label
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.px(15)
                                font.weight: navItem.active ? Font.DemiBold : Font.Medium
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
                anchors.margins: Theme.px(20)
                height: Theme.px(44)
                radius: Theme.radiusMd
                color: powerMouse.containsMouse ? Theme.p.surfaceAlt : "transparent"

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: -Theme.px(14)
                    height: 1
                    color: Theme.p.separator
                    visible: !powerMouse.containsMouse
                }

                Row {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: Theme.px(12)
                    anchors.rightMargin: Theme.px(12)
                    anchors.verticalCenter: parent.verticalCenter
                    Icon {
                        name: "power"
                        size: Theme.px(20)
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.p.textPrimary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: Theme.px(13)
                        text: qsTr("Power Menu")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.px(15)
                        font.weight: Font.DemiBold
                        color: Theme.p.textPrimary
                    }
                    Item { width: parent.width - Theme.px(170); height: 1 }
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "chevron-right"
                        size: Theme.px(15)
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
                anchors.margins: Theme.px(20)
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
                            height: Theme.px(36)
                            radius: Theme.radiusSm
                            color: actionMouse.containsMouse ? Theme.p.surfaceAlt : "transparent"

                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: Theme.spaceSm
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Theme.px(13)
                                Icon {
                                    name: action.actionIcon
                                    size: Theme.px(19)
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.p.textPrimary
                                }
                                Text {
                                    text: action.actionLabel
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.px(14.5)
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
                anchors.margins: Theme.px(24)
                height: Theme.px(30)

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.title
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.px(19)
                    font.weight: Font.Bold
                    color: Theme.p.textPrimary
                }
                Row {
                    id: allAppsLink
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: ShellState.launcherView === "pinned" && !ShellState.searchText.trim()
                    spacing: Theme.px(8)
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("All Apps")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.px(15.5)
                        color: Theme.p.textSecondary
                    }
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "arrow-right"
                        size: Theme.px(15)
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
                visible: root.showRecommended
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.px(18)
                spacing: Theme.px(10)

                Row {
                    width: parent.width
                    Text {
                        text: qsTr("Recommended")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.px(18)
                        font.weight: Font.Bold
                        color: Theme.p.textPrimary
                    }
                    Item { width: parent.width - Theme.px(300); height: 1 }
                    Row {
                        spacing: Theme.px(8)
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("See more")
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(14.5)
                            color: Theme.p.textSecondary
                        }
                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "arrow-right"
                            size: Theme.px(14)
                            color: Theme.p.textSecondary
                        }
                    }
                }
                Grid {
                    columns: 2
                    columnSpacing: Theme.px(64)
                    rowSpacing: Theme.px(14)
                    Repeater {
                        model: root.recommendedApps
                        delegate: Item {
                            id: recentItem
                            required property var modelData
                            readonly property var app: modelData
                            width: recentRow.implicitWidth
                            height: recentRow.implicitHeight

                            Row {
                                id: recentRow
                                spacing: Theme.px(13)
                                Image {
                                    visible: recentItem.app.iconPath.toString() !== ""
                                    width: Theme.px(42)
                                    height: width
                                    source: recentItem.app.iconPath
                                    sourceSize: Qt.size(width * 2, height * 2)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    asynchronous: false
                                }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        text: recentItem.app.name
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.px(15.5)
                                        font.weight: Font.DemiBold
                                        color: Theme.p.textPrimary
                                    }
                                    Text {
                                        visible: recentItem.app.comment !== ""
                                        text: recentItem.app.comment
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.px(13.5)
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
                anchors.topMargin: Theme.px(14)
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: recent.visible ? recent.top : parent.bottom
                anchors.bottomMargin: recent.visible ? Theme.px(10) : Theme.px(14)
                anchors.leftMargin: Theme.px(24)
                anchors.rightMargin: Theme.px(24)
                clip: true
                cellWidth: width / 5
                cellHeight: Theme.px(124)
                currentIndex: 0
                model: root.visibleApps
                onCountChanged: currentIndex = Math.min(currentIndex, Math.max(0, count - 1))

                // Pinned grid: white frosted tiles with colorful application
                // icons, as in the product design.
                delegate: Item {
                    id: appDelegate
                    required property var modelData
                    width: grid.cellWidth - Theme.px(10)
                    height: grid.cellHeight

                    Rectangle {
                        id: tileBox
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: Theme.px(4)
                        width: Theme.px(74)
                        height: Theme.px(74)
                        radius: Theme.px(19)
                        color: tileMouse.containsMouse || GridView.isCurrentItem
                            ? Qt.rgba(1, 1, 1, 0.95) : Qt.rgba(1, 1, 1, 0.78)
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.85)
                        scale: tileMouse.containsMouse ? 1.05 : 1
                        Behavior on scale { NumberAnimation { duration: Theme.durationFast } }

                        Image {
                            visible: appDelegate.modelData.iconPath.toString() !== ""
                            anchors.centerIn: parent
                            width: Theme.px(48)
                            height: Theme.px(48)
                            source: appDelegate.modelData.iconPath
                            sourceSize: Qt.size(width * 2, height * 2)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            asynchronous: false
                        }
                        Text {
                            visible: appDelegate.modelData.iconPath.toString() === ""
                            anchors.centerIn: parent
                            text: appDelegate.modelData.name.charAt(0).toUpperCase()
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(26)
                            font.weight: Font.Bold
                            color: Theme.p.textPrimary
                        }
                    }
                    Text {
                        anchors.top: tileBox.bottom
                        anchors.topMargin: Theme.px(7)
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: appDelegate.modelData.name
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.px(14)
                        color: Theme.p.textPrimary
                    }
                    MouseArea {
                        id: tileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (AppModel.launch(appDelegate.modelData.appId))
                                ShellState.closePanels()
                            else
                                ShellState.showToast(AppModel.lastError)
                        }
                    }
                }

                // Keyboard selection highlight rides over the delegates.
                highlight: Rectangle {
                    radius: Theme.px(18)
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.p.accent
                    visible: grid.activeFocus
                    z: 2
                }
                highlightMoveDuration: Theme.durationFast
                highlightFollowsCurrentItem: true

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        root.launchCurrent()
                        event.accepted = true
                    } else if (event.key === Qt.Key_Left && grid.currentIndex % root.gridColumns === 0) {
                        nav.forceActiveFocus()
                        event.accepted = true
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
                        font.pixelSize: Theme.px(15)
                        color: Theme.p.textSecondary
                    }
                }
            }
        }
    }
}
