import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Floating dock at the bottom centre of the desktop, matching the product
 * design: a rounded glass island with the launcher, pinned application
 * icons, the Kova intelligence prototype and the trash.
 *
 * Pinned applications are shown only when they are installed. Indicators
 * for running applications need the compositor's window list and are added
 * with the window-integration milestone.
 */
GlassPanel {
    id: root

    readonly property real dockHeight: Theme.px(74)
    readonly property string browserId: AppModel.defaultHandler("x-scheme-handler/http")

    // Pinned ids in the user's order, limited to installed applications.
    readonly property var pinned: {
        const modelCount = AppModel.count
        const ids = []
        if (browserId !== "")
            ids.push(browserId)
        for (const id of ShellSettings.dockPinned) {
            if (AppModel.contains(id) && !ids.includes(id))
                ids.push(id)
        }
        return ids
    }

    width: row.implicitWidth + 2 * Theme.px(24)
    height: dockHeight
    radius: Theme.px(22)
    strong: true

    Row {
        id: row
        anchors.left: parent.left
        anchors.leftMargin: Theme.px(24)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.px(20)

        component DockItem: Item {
            id: item
            property string glyph
            property url source
            property string badgeText: ""
            property bool active: false
            signal activated()

            width: Theme.px(52)
            height: width
            scale: itemMouse.containsMouse ? 1.12 : 1
            Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Theme.easingStandard } }

            Image {
                visible: item.source.toString() !== ""
                anchors.fill: parent
                source: item.source
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: false
            }
            Icon {
                visible: item.source.toString() === "" && item.badgeText === ""
                anchors.centerIn: parent
                name: item.glyph
                size: Theme.px(30)
                color: Theme.p.textPrimary
            }
            Rectangle {
                visible: item.source.toString() === "" && item.badgeText !== ""
                anchors.fill: parent
                radius: Theme.px(16)
                color: Theme.p.tileInactive
                border.width: 1
                border.color: Theme.p.tileInactiveBorder
            }
            Text {
                visible: item.source.toString() === "" && item.badgeText !== ""
                anchors.centerIn: parent
                text: item.badgeText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.px(24)
                font.weight: Font.Bold
                color: Theme.p.textPrimary
            }
            MouseArea {
                id: itemMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: item.activated()
            }
        }

        DockItem {
            glyph: "grid"
            active: ShellState.launcherOpen
            onActivated: ShellState.toggleLauncher("pinned")
        }

        Repeater {
            model: root.pinned

            delegate: DockItem {
                required property string modelData
                readonly property var app: AppModel.app(modelData)
                source: app.iconPath.toString() !== "" ? app.iconPath : ""
                badgeText: app.iconPath.toString() !== "" ? "" : app.name.charAt(0).toUpperCase()
                onActivated: AppModel.launch(modelData)
            }
        }

        // Kova intelligence is part of the design but not of this milestone;
        // activating it explains that instead of pretending to work.
        DockItem {
            source: "qrc:/kova/icons/apps/app-sparkle.svg"
            onActivated: ShellState.showToast(
                qsTr("Kova intelligence is a prototype and not part of this milestone."))
        }

        Rectangle {
            width: 1
            height: Theme.px(32)
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.p.separator
        }

        DockItem {
            glyph: "trash"
            onActivated: {
                if (!Qt.openUrlExternally("trash://"))
                    ShellState.showToast(qsTr("No application is registered to open the trash."))
            }
        }
    }
}
