import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Root scene of the shell: wallpaper, desktop, top bar, dock and panels.
 *
 * Phase 0: runs as an ordinary window so the desktop can be developed and
 * verified anywhere. Panel behaviour that is visual-only in this phase is
 * listed in docs/STATUS.md.
 */
Window {
    id: window

    width: 1920
    height: 1080
    visible: true
    title: qsTr("Kova Shell")
    color: Theme.p.windowBackground

    readonly property bool hasStartup: typeof kovaStartup !== "undefined"

    onWidthChanged: Theme.fitScale(width, height)
    onHeightChanged: Theme.fitScale(width, height)

    // The design system follows the user's saved preferences.
    Binding { target: Theme; property: "mode"; value: ShellSettings.themeMode }
    Binding { target: Theme; property: "reducedTransparency"; value: ShellSettings.reducedTransparency }
    Binding { target: Theme; property: "reducedMotion"; value: ShellSettings.reducedMotion }
    Binding { target: SystemInfo; property: "hourMode"; value: ShellSettings.hourMode }
    Binding { target: SystemInfo; property: "showSeconds"; value: ShellSettings.showSeconds }

    Component.onCompleted: {
        Theme.fitScale(width, height)
        if (!hasStartup)
            return
        if (kovaStartup.fixtures) {
            ShellState.fixtures = true
            AppModel.additionalDirectories = kovaStartup.fixturesDirectory + "/desktop-files"
            ShellState.addNotification(qsTr("Kova Store"), qsTr("Sample notification"),
                qsTr("Notifications appear here once the notification service is connected."), true)
            ShellState.addNotification(qsTr("Kova Files"), qsTr("Sample notification"),
                qsTr("A second sample so the list layout can be checked."), true)
        }
        switch (kovaStartup.initialState) {
        case "launcher": ShellState.openLauncher("pinned"); break
        case "allapps": ShellState.openLauncher("apps"); break
        case "search": ShellState.openLauncher("apps"); ShellState.searchText = "edit"; break
        case "quicksettings": ShellState.openQuickSettings(); break
        case "notifications": ShellState.openNotifications(); break
        default: break
        }
    }

    // ---- Layers ------------------------------------------------------------
    // Registers the shell's image providers before any panel is created.
    ShellRegistration {
    }

    Wallpaper {
        anchors.fill: parent
    }

    DesktopIcons {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: Theme.px(48)
        anchors.topMargin: Theme.px(96)
    }

    DesktopClock {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.px(96)
    }

    // Clicking an empty area of the desktop closes any open panel.
    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.closePanels()
    }

    TopBar {
        id: topBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: -Theme.radiusLg
    }

    StartMenu {
        visible: ShellState.launcherOpen
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Theme.px(24)
    }

    QuickSettings {
        visible: ShellState.quickSettingsOpen
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.rightMargin: Theme.px(48)
        anchors.topMargin: Theme.px(44)
    }

    NotificationsPanel {
        visible: ShellState.notificationsOpen
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.rightMargin: Theme.px(48)
        anchors.topMargin: Theme.px(44)
    }

    Dock {
        id: dock
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Toast {
        anchors.bottom: dock.top
        anchors.bottomMargin: Theme.spaceMd
        anchors.horizontalCenter: parent.horizontalCenter
    }

    // ---- Keyboard shortcuts --------------------------------------------------
    Shortcut {
        sequence: ShellSettings.launcherShortcut
        context: Qt.ApplicationShortcut
        onActivated: ShellState.toggleLauncher("pinned")
    }
    Shortcut {
        sequence: "Ctrl+K"
        context: Qt.ApplicationShortcut
        onActivated: {
            ShellState.openLauncher("apps")
            topBar.focusSearch()
        }
    }
    Shortcut {
        sequence: "Escape"
        context: Qt.ApplicationShortcut
        onActivated: ShellState.closePanels()
    }
}
