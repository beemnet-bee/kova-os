import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Shortcuts on the left of the desktop: light frosted tiles with colored
 * glyphs, matching the product design. Shortcuts activate on a double click.
 *
 * "Home" and "Recycle Bin" open through the system's registered handlers;
 * "Kova Store" starts when it is installed. Shortcuts for features that are
 * still under development report that when activated instead of pretending
 * to work.
 */
Column {
    id: root

    spacing: Theme.px(48)

    component DesktopShortcut: Item {
        id: shortcut
        property string label
        property url iconSource
        property string glyph
        property color glyphColor: Theme.p.textPrimary
        property string action
        readonly property bool hovered: tileMouse.containsMouse

        width: Theme.px(92)
        height: Theme.px(64) + Theme.px(24)

        // Light frosted tile, as in the design; an iconSource tile (such as
        // the store logo or a colorful application icon) replaces it.
        Rectangle {
            id: tile
            anchors.horizontalCenter: parent.horizontalCenter
            width: Theme.px(64)
            height: Theme.px(64)
            radius: Theme.px(18)
            color: iconSource.toString() !== "" ? "transparent"
                : (hovered ? Qt.rgba(1, 1, 1, 0.92) : Qt.rgba(1, 1, 1, 0.80))
            border.width: iconSource.toString() !== "" ? 0 : 1
            border.color: Qt.rgba(1, 1, 1, 0.75)
            scale: hovered ? 1.05 : 1
            Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Theme.easingStandard } }

            Image {
                visible: shortcut.iconSource.toString() !== ""
                anchors.fill: parent
                source: shortcut.iconSource
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: false
            }
            Icon {
                visible: shortcut.iconSource.toString() === ""
                anchors.centerIn: parent
                name: shortcut.glyph
                size: Theme.px(30)
                color: shortcut.glyphColor
            }
        }

        Text {
            anchors.top: tile.bottom
            anchors.topMargin: Theme.px(7)
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: shortcut.label
            font.family: Theme.fontFamily
            font.pixelSize: Theme.px(13.5)
            font.weight: Font.DemiBold
            style: Text.Outline
            styleColor: Theme.p.desktopLabelShadow
            color: "#FFFFFF"
        }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            onDoubleClicked: root.activate(shortcut.action)
        }
    }

    function activate(action) {
        switch (action) {
        case "home":
            if (!Qt.openUrlExternally("file://" + SystemInfo.homePath))
                ShellState.showToast(qsTr("No application is registered to open folders."))
            break
        case "trash":
            if (!Qt.openUrlExternally("trash://"))
                ShellState.showToast(qsTr("No application is registered to open the trash."))
            break
        case "store":
            if (AppModel.contains("org.kovaos.Store"))
                AppModel.launch("org.kovaos.Store")
            else
                ShellState.showToast(qsTr("Kova Store is not installed yet."))
            break
        default:
            ShellState.showToast(qsTr("%1 opens Kova Files, which is not available yet.")
                .arg(labelFor(action)))
        }
    }

    function labelFor(action) {
        for (const shortcut of shortcuts) {
            if (shortcut.action === action)
                return shortcut.label
        }
        return action
    }

    DesktopShortcut {
        label: qsTr("This PC")
        glyph: "monitor"
        glyphColor: "#1D3F8C"
        action: "this-pc"
    }
    DesktopShortcut {
        label: qsTr("Home")
        glyph: "home"
        glyphColor: "#2F7CF6"
        action: "home"
    }
    DesktopShortcut {
        label: qsTr("Recycle Bin")
        glyph: "trash"
        glyphColor: "#5B7FBF"
        action: "trash"
    }
    DesktopShortcut {
        label: qsTr("Kova Store")
        iconSource: "qrc:/kova/logo/kova-symbol.svg"
        action: "store"
    }
    DesktopShortcut {
        label: qsTr("Browser")
        iconSource: "qrc:/kova/icons/apps/app-browser.svg"
        action: "browser"
    }
}
