import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Root scene of the shell: wallpaper, desktop, top bar, dock and panels.
 *
 * Runs as an ordinary window so the desktop can be developed and verified
 * anywhere; the layer-shell surface comes with the functional-desktop
 * milestone. Panel behaviour that is visual-only in this phase is listed in
 * docs/STATUS.md.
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
    Binding { target: Theme; property: "fontFamily"; value: ShellSettings.fontFamily }
    Binding { target: Theme; property: "density"; value: ShellSettings.density }
    Binding { target: Theme; property: "pack"; value: ShellSettings.themePack }
    Binding { target: SystemInfo; property: "hourMode"; value: ShellSettings.hourMode }
    Binding { target: SystemInfo; property: "showSeconds"; value: ShellSettings.showSeconds }

    Component.onCompleted: {
        Theme.fitScale(width, height)
        if (!hasStartup)
            return
        if (kovaStartup.fixtures) {
            ShellState.fixtures = true
            AppModel.additionalDirectories = kovaStartup.fixturesDirectory + "/desktop-files"
            SystemInfo.enableDemoMode(kovaStartup.fixturesDirectory)
            ShellState.addNotification(qsTr("Backup Complete"), qsTr("Your files are safely backed up."),
                "", true, qsTr("10m ago"), "success")
            ShellState.addNotification(qsTr("System Update"), qsTr("New update is available!"),
                "", true, qsTr("2m ago"), "update")
            ShellSettings.hourMode = 1
        }
        switch (kovaStartup.initialState) {
        case "launcher": ShellState.openLauncher("pinned"); break
        case "allapps": ShellState.openLauncher("apps"); break
        case "search": ShellState.openLauncher("apps"); ShellState.searchText = "edit"; break
        case "quicksettings": ShellState.openQuickSettings(); break
        case "notifications": ShellState.openNotifications(); break
        case "showcase": ShellState.openShowcase(); break
        default: break
        }
    }

    // ---- Layers ------------------------------------------------------------
    // Registers the shell's image providers before any panel is created.
    ShellRegistration {
    }

    // Touching the service singletons creates them at start-up, so the shell
    // owns the notification service and the D-Bus clients are ready.
    readonly property bool _servicesStarted: (NotificationDaemon.ownsService
        || NetworkClient.available || BluetoothClient.available
        || MprisWatcher.hasPlayer) || true

    Wallpaper {
        anchors.fill: parent
    }

    DesktopIcons {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: Theme.px(44)
        anchors.topMargin: Theme.px(84)
    }

    DesktopClock {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.px(104)
    }

    // Clicking an empty area of the desktop closes any open panel.
    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.closePanels()
    }

    TopBar {
        id: topBar
    }

    StartMenu {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: dock.top
        anchors.bottomMargin: Theme.px(14)
    }

    QuickSettings {
        id: quickSettingsPanel
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.rightMargin: Theme.px(11)
        anchors.topMargin: Theme.px(41)
    }

    NotificationsPanel {
        id: notificationsPanel
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.rightMargin: Theme.px(11)
        anchors.topMargin: Theme.px(41)
    }

    // In showcase mode the notifications sit below the quick settings panel,
    // exactly as in the product design sheet.
    Binding {
        target: notificationsPanel
        property: "anchors.topMargin"
        value: Theme.px(41) + quickSettingsPanel.height + Theme.px(69)
        when: notificationsPanel.visible && ShellState.quickSettingsOpen
        restoreMode: Binding.RestoreBindingOrValue
    }

    Scratchpad {
        id: scratchpad
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Connections {
        target: NotificationDaemon
        function onIncoming(appName, summary, body, variant) {
            ShellState.addNotification(appName, summary, body, false, "", variant)
        }
        function onNotificationClosed(id, reason) {
            // The panel removes its own copy when the user dismisses it; the
            // application-side close is handled by the daemon itself.
            Q_UNUSED(id)
            Q_UNUSED(reason)
        }
    }

    DesktopWidgets {
        anchors.right: parent.right
        anchors.bottom: dock.top
        anchors.rightMargin: Theme.px(44)
        anchors.bottomMargin: Theme.px(24)
        z: 1
    }

    Personalise {
        id: personalisePanel
        visible: ShellState.personalisationOpen
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.rightMargin: Theme.px(11)
        anchors.topMargin: Theme.px(41)
    }

    Dock {
        id: dock
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: Theme.px(10)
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
        sequence: "Ctrl+`"
        context: Qt.ApplicationShortcut
        onActivated: ShellState.toggleScratchpad()
    }
    Shortcut {
        sequence: "Escape"
        context: Qt.ApplicationShortcut
        onActivated: {
            ShellState.closePanels()
            ShellState.scratchpadOpen = false
        }
    }
}
