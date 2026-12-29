import QtQuick
import QtTest
import Kova.Ui
import Kova.Shell

//! Shell components: clock, quick settings, glass surfaces and the full scene.
Item {
    width: 1920
    height: 1080

    TestCase {
        name: "ShellComponents"
        when: windowShown

        function init() {
            ShellState.closePanels()
            ShellSettings.themeMode = "system"
        }

        function test_clockShowsTheSystemTime() {
            const clock = createTemporaryObject(Qt.createComponent("qrc:/qt/qml/Kova/Shell/ui/DesktopClock.qml"), this)
            verify(clock !== null)
            const time = findChild(clock, "clockTime")
            verify(time !== null)
            compare(time.text, SystemInfo.timeMainText)
            verify(time.text.length > 0)
        }

        function test_clockDesignsSwitch() {
            const original = ShellSettings.clockStyle
            for (const style of ["classic", "minimal", "analog"]) {
                ShellSettings.clockStyle = style
                const clock = createTemporaryObject(
                    Qt.createComponent("qrc:/qt/qml/Kova/Shell/ui/DesktopClock.qml"), this)
                verify(clock !== null)
                const time = findChild(clock, "clockTime")
                verify(time !== null, style + " keeps a clockTime text")
                verify(time.text.length > 0)
            }
            ShellSettings.clockStyle = original
        }

        function test_fontFamilyFallsBackOnUnknownValues() {
            const original = ShellSettings.fontFamily
            ShellSettings.fontFamily = "Comic Sans"
            compare(ShellSettings.fontFamily, "Space Grotesk")
            ShellSettings.fontFamily = "Quicksand"
            compare(ShellSettings.fontFamily, "Quicksand")
            ShellSettings.fontFamily = original
        }

        function test_darkModeTileSwitchesTheTheme() {
            // Mouse events need a real window, so the panel is hosted in one.
            const window = createTemporaryQmlObject("import QtQuick; import Kova.Shell; Window {"
                + "width: 600; height: 480; visible: true; QuickSettings { id: panel } }", this)
            verify(window !== null)
            const panel = window.contentItem.children[0]
            verify(panel !== null)
            // The panel animates in: open it and wait for the fade.
            ShellState.quickSettingsOpen = true
            tryCompare(panel, "opacity", 1)
            const tile = findChild(panel, "darkModeTile")
            verify(tile !== null)
            waitForRendering(window.contentItem)
            const center = tile.mapToItem(window.contentItem, tile.width / 2, tile.height / 2)
            mouseClick(window.contentItem, center.x, center.y)
            compare(ShellSettings.themeMode, "dark")
            mouseClick(window.contentItem, center.x, center.y)
            compare(ShellSettings.themeMode, "light")
            window.close()
        }

        function test_glassPanelFollowsTransparencySettings() {
            const panel = createTemporaryQmlObject("import Kova.Ui; GlassPanel { width: 100; height: 50 }", this)
            verify(panel !== null)
            verify(panel.glassColor.a < 1)
            Theme.reducedTransparency = true
            compare(panel.glassColor, Theme.opaqueGlass)
            Theme.reducedTransparency = false
            tryCompare(panel, "glassColor", Theme.p.glassTint)
            compare(panel.glassRadius, Theme.radiusLg)
            compare(panel.glassColor.a < 1, true)
        }

        function test_iconRendersAKovaIcon() {
            const icon = createTemporaryQmlObject("import Kova.Ui; Icon { name: \"home\"; size: 24 }", this)
            verify(icon !== null)
            compare(icon.implicitWidth, 24)
            const image = findChild(icon, "iconImage")
            verify(image !== null)
            tryCompare(image, "status", Image.Ready)
            compare(image.source.toString().indexOf("image://kova-icon/home/"), 0)
            compare(image.width, 24)
            verify(image.paintedWidth > 0)
        }

    }
}
