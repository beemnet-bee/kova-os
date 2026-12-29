pragma Singleton
import QtQuick
import Kova.Ui

/**
 * Shared state of the shell's panels and transient messages.
 *
 * Exactly one panel (launcher, quick settings, notifications) is open at a
 * time; opening one closes the others. Components call these functions
 * instead of touching each other's properties.
 */
QtObject {
    id: state

    property bool launcherOpen: false
    property bool quickSettingsOpen: false
    property bool notificationsOpen: false

    /*! Text typed into the top bar search field; filters the launcher. */
    property string searchText: ""
    /*! Launcher section: "pinned", "apps" or a category id. */
    property string launcherView: "pinned"

    /*! Development fixture data is loaded (screenshots and tests only). */
    property bool fixtures: false

    /*! Notifications known to the shell. Empty until the notification
        service integration lands; fixture mode adds clearly marked samples. */
    property var notifications: []

    readonly property bool anyPanelOpen: launcherOpen || quickSettingsOpen || notificationsOpen

    readonly property var categoryNames: ({
        "Productivity": ["Office", "TextEditor", "WordProcessor", "Spreadsheet", "Presentation",
                         "Calendar", "ProjectManagement", "Dictionary"],
        "Development": ["Development", "IDE", "Programming", "Building", "RevisionControl"],
        "Entertainment": ["AudioVideo", "Audio", "Video", "Player", "Game", "Music"],
        "Graphics": ["Graphics", "Photography", "RasterGraphics", "VectorGraphics", "ImageProcessing"],
        "Internet": ["Network", "WebBrowser", "Email", "InstantMessaging", "Chat", "FileTransfer", "News"],
        "System": ["System", "Settings", "Security", "TerminalEmulator"]
    })

    function openLauncher(view) {
        closePanels()
        launcherView = view || "pinned"
        launcherOpen = true
    }
    function toggleLauncher(view) {
        if (launcherOpen)
            closePanels()
        else
            openLauncher(view)
    }
    function openQuickSettings() {
        closePanels()
        quickSettingsOpen = true
    }
    function toggleQuickSettings() {
        if (quickSettingsOpen)
            closePanels()
        else
            openQuickSettings()
    }
    function openNotifications() {
        closePanels()
        notificationsOpen = true
    }
    function toggleNotifications() {
        if (notificationsOpen)
            closePanels()
        else
            openNotifications()
    }
    function closePanels() {
        launcherOpen = false
        quickSettingsOpen = false
        notificationsOpen = false
        searchText = ""
    }

    // Components that need the launcher's grid to take keyboard focus bump
    // this counter; the launcher reacts while it is open.
    property int launcherFocusRequests: 0
    function requestLauncherFocus() {
        launcherFocusRequests++
    }

    // ---- Appearance ----------------------------------------------------------
    //! Switches between light and dark, taking the system scheme into account
    //! when the preference is "system".
    function toggleDarkMode() {
        const dark = ShellSettings.themeMode === "dark"
            || (ShellSettings.themeMode === "system" && Theme.isDark)
        ShellSettings.themeMode = dark ? "light" : "dark"
    }

    // ---- Notifications -----------------------------------------------------
    function addNotification(appName, summary, body, sample) {
        const entry = notificationComponent.createObject(state, {            "appName": appName, "summary": summary, "body": body, "sample": !!sample
        })
        notifications = [entry].concat(notifications)
        return entry
    }
    function dismissNotification(entry) {
        notifications = notifications.filter(n => n !== entry)
    }
    function clearNotifications() {
        notifications = []
    }

    // ---- Transient messages ------------------------------------------------
    property string toastMessage: ""
    property bool toastVisible: false
    readonly property ToastTimer toastTimer: ToastTimer {}
    function showToast(message) {
        toastMessage = message
        toastVisible = true
        toastTimer.restart()
    }
    function hideToast() {
        toastVisible = false
    }

    property Component notificationComponent: Component {
        NotificationData {}
    }

    component NotificationData: QtObject {
        property string appName
        property string summary
        property string body
        property string timeText
        property bool sample
    }

    component ToastTimer: Timer {
        interval: 3500
        onTriggered: state.hideToast()
    }
}
