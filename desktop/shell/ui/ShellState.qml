pragma Singleton
import QtQuick
import Kova.Ui

/**
 * Shared state of the shell's panels and transient messages.
 *
 * Exactly one panel (launcher, quick settings, notifications) is open at a
 * time; opening one closes the others. Showcase mode (development and
 * screenshots) keeps several panels open at once, like the product design
 * sheet. Components call these functions instead of touching properties.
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
    /*! Showcase mode keeps all panels open (design comparison only). */
    property bool showcaseMode: false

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

    /*! Applications shown as "Recommended" in showcase/demo mode. */
    readonly property var demoRecommended: ["org.example.CodeStudio", "org.example.DesignStudio",
        "org.example.ChatLounge", "org.example.GameHub"]

    function openLauncher(view) {
        if (!showcaseMode)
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
        if (!showcaseMode)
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
        if (!showcaseMode)
            closePanels()
        notificationsOpen = true
    }
    function toggleNotifications() {
        if (notificationsOpen)
            closePanels()
        else
            openNotifications()
    }
    function openShowcase() {
        showcaseMode = true
        launcherView = "pinned"
        launcherOpen = true
        quickSettingsOpen = true
        notificationsOpen = true
    }
    property bool personalisationOpen: false
    function togglePersonalisation() {
        personalisationOpen = !personalisationOpen
    }

    function closePanels() {
        launcherOpen = false
        quickSettingsOpen = false
        notificationsOpen = false
        personalisationOpen = false
        searchText = ""
        showcaseMode = false
    }

    // Components that need the launcher's grid to take keyboard focus bump
    // this counter; the launcher reacts while it is open.
    property int launcherFocusRequests: 0
    function requestLauncherFocus() {
        launcherFocusRequests++
    }

    // ---- Scratchpad ----------------------------------------------------------
    //! Toggleable top dropdown (like Omarchy's scratchpad), Ctrl+` by
    //! default. It holds quick notes now and hosts the Kova Terminal when
    //! that application exists.
    property bool scratchpadOpen: false
    function toggleScratchpad() {
        scratchpadOpen = !scratchpadOpen
    }

    // ---- Appearance ----------------------------------------------------------
    //! Applies a theme pack: accent colours, wallpaper and colour mode
    //! together (the Omarchy-style theme switcher).
    function applyThemePack(pack) {
        ShellSettings.themePack = pack
        const info = Theme.packs[pack]
        if (info && info.mode)
            ShellSettings.themeMode = info.mode
    }

    //! Switches between light and dark, taking the system scheme into account
    //! when the preference is "system".
    function toggleDarkMode() {
        const dark = ShellSettings.themeMode === "dark"
            || (ShellSettings.themeMode === "system" && Theme.isDark)
        ShellSettings.themeMode = dark ? "light" : "dark"
    }

    // ---- Notifications -----------------------------------------------------
    //! `variant` selects the circle style: "update" (blue) or "success" (green).
    function addNotification(appName, summary, body, sample, timeText, variant) {
        const entry = notificationComponent.createObject(state, {
            "appName": appName, "summary": summary, "body": body, "sample": !!sample,
            "timeText": timeText || "", "variant": variant || "update"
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
        property string variant
    }

    component ToastTimer: Timer {
        interval: 3500
        onTriggered: state.hideToast()
    }
}
