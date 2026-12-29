import QtQuick
import QtTest
import Kova.Shell
import Kova.Testing

//! The launcher lists real applications and supports keyboard navigation.
Item {
    width: 1920
    height: 1080

    StartMenu {
        id: menu
    }

    TestCase {
        name: "StartMenu"

        readonly property string fixtures: TestEnv.fixturesDirectory + "/desktop-files"

        function init() {
            AppModel.additionalDirectories = fixtures
            ShellSettings.launcherPinned = ["org.example.MusicPlayer", "org.example.Missing"]
            ShellState.closePanels()
        }

        function cleanup() {
            ShellState.closePanels()
        }

        function test_pinnedShowsOnlyInstalledApplicationsInOrder() {
            ShellState.launcherView = "pinned"
            compare(menu.visibleApps.map(app => app.appId), ["org.example.MusicPlayer"])
            compare(menu.title, "Pinned Apps")
            compare(menu.showRecommended, false)
        }

        function test_allApplicationsAreListedAndSorted() {
            ShellState.launcherView = "apps"
            const ids = menu.visibleApps.map(app => app.appId)
            verify(ids.indexOf("org.example.TextEditor") >= 0)
            verify(ids.indexOf("org.example.HiddenApp") < 0, "NoDisplay entries stay hidden")
            const names = menu.visibleApps.map(app => app.name)
            const sorted = names.slice().sort((a, b) => a.localeCompare(b))
            compare(names, sorted)
            compare(menu.title, "All Apps")
        }

        function test_searchFiltersApplications() {
            ShellState.launcherView = "apps"
            ShellState.searchText = "  music "
            compare(menu.visibleApps.map(app => app.appId), ["org.example.MusicPlayer"])
            compare(menu.title, "Results")

            ShellState.searchText = "zzzz-no-match"
            compare(menu.visibleApps.length, 0)
            ShellState.searchText = ""
        }

        function test_categoriesFilterAndAppearOnlyWhenPopulated() {
            ShellState.launcherView = "Development"
            const ids = menu.visibleApps.map(app => app.appId)
            verify(ids.indexOf("org.example.CodeStudio") >= 0)
            verify(ids.indexOf("org.example.TextEditor") < 0)
            compare(menu.title, "Development")

            const categories = menu.availableCategories
            verify(categories.indexOf("Development") >= 0)
            verify(categories.indexOf("Graphics") >= 0)
            const entries = menu.navEntries.map(entry => entry.id)
            verify(entries.indexOf("pinned") >= 0 && entries.indexOf("favorites") >= 0 && entries.indexOf("apps") >= 0)
            verify(entries.indexOf("Development") >= 0)
        }

        function test_keyboardMovesTheSelection() {
            ShellState.openLauncher("apps")
            compare(menu.currentAppIndex, 0)
            ShellState.requestLauncherFocus()
            keyClick(Qt.Key_Right)
            compare(menu.currentAppIndex, 1)
            keyClick(Qt.Key_Down)
            const afterDown = menu.currentAppIndex
            verify(afterDown > 1, "Down moves within the grid column")
            keyClick(Qt.Key_Left)
            compare(menu.currentAppIndex, afterDown - 1)
            keyClick(Qt.Key_Home)
            ShellState.closePanels()
        }
    }
}
