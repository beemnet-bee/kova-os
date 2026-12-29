import QtQuick
import QtTest
import Kova.Shell

//! Panel state: one panel at a time, search text and notifications.
TestCase {
    name: "ShellState"

    function init() {
        ShellState.closePanels()
        ShellState.clearNotifications()
    }

    function test_openingAPanelClosesTheOthers() {
        ShellState.openLauncher("pinned")
        compare(ShellState.launcherOpen, true)
        compare(ShellState.anyPanelOpen, true)

        ShellState.openQuickSettings()
        compare(ShellState.launcherOpen, false)
        compare(ShellState.quickSettingsOpen, true)

        ShellState.openNotifications()
        compare(ShellState.quickSettingsOpen, false)
        compare(ShellState.notificationsOpen, true)
    }

    function test_toggleAndClose() {
        ShellState.toggleLauncher("apps")
        compare(ShellState.launcherOpen, true)
        compare(ShellState.launcherView, "apps")
        ShellState.toggleLauncher()
        compare(ShellState.launcherOpen, false)

        ShellState.searchText = "editor"
        ShellState.openLauncher()
        ShellState.closePanels()
        compare(ShellState.searchText, "")
        compare(ShellState.anyPanelOpen, false)

        ShellState.toggleQuickSettings()
        compare(ShellState.quickSettingsOpen, true)
        ShellState.toggleQuickSettings()
        compare(ShellState.quickSettingsOpen, false)
    }

    function test_launcherViewDefaultsToPinned() {
        ShellState.openLauncher()
        compare(ShellState.launcherView, "pinned")
    }

    function test_notificationsCanBeAddedDismissedAndCleared() {
        compare(ShellState.notifications.length, 0)
        const first = ShellState.addNotification("Files", "Copy finished", "12 files copied", false)
        const second = ShellState.addNotification("Store", "Update ready", "Version 0.2", true)
        compare(ShellState.notifications.length, 2)
        compare(ShellState.notifications[0], second)
        compare(first.sample, false)
        compare(second.sample, true)

        ShellState.dismissNotification(first)
        compare(ShellState.notifications.length, 1)
        compare(ShellState.notifications[0].appName, "Store")

        ShellState.clearNotifications()
        compare(ShellState.notifications.length, 0)
    }

    function test_toastIsShownAndHidden() {
        ShellState.showToast("Nothing to see")
        compare(ShellState.toastVisible, true)
        compare(ShellState.toastMessage, "Nothing to see")
        ShellState.hideToast()
        compare(ShellState.toastVisible, false)
    }

    function test_scratchpadToggles() {
        ShellState.scratchpadOpen = false
        ShellState.toggleScratchpad()
        compare(ShellState.scratchpadOpen, true)
        ShellState.toggleScratchpad()
        compare(ShellState.scratchpadOpen, false)
        ShellState.closePanels()
        compare(ShellState.scratchpadOpen, false)
    }

    function test_themePackApplicationSwitchesMode() {
        const original = ShellSettings.themePack
        const originalMode = ShellSettings.themeMode
        ShellState.applyThemePack("night")
        compare(ShellSettings.themePack, "night")
        compare(ShellSettings.themeMode, "dark")
        ShellState.applyThemePack("day")
        compare(ShellSettings.themePack, "day")
        compare(ShellSettings.themeMode, "light")
        ShellState.applyThemePack(original)
        ShellSettings.themeMode = originalMode
    }

    function test_categoriesAreDeclared() {
        const names = Object.keys(ShellState.categoryNames)
        verify(names.indexOf("Development") >= 0)
        verify(ShellState.categoryNames["Development"].indexOf("IDE") >= 0)
    }
}
