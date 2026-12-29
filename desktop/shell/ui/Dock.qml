import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Floating dock at the bottom centre of the desktop: launcher, pinned
 * applications and the trash. The bottom corners are square because the dock
 * sits flush with the bottom edge of the screen.
 *
 * Pinned applications are shown only when they are installed. Indicators
 * for running applications need the compositor's window list and are added
 * with the window-integration milestone.
 */
GlassPanel {
    id: root

    readonly property real dockHeight: Theme.px(64)
    readonly property string browserId: AppModel.defaultHandler("x-scheme-handler/http")

    // Pinned ids in the user's order, limited to installed applications.
    readonly property var pinned: {
        const ids = []
        if (browserId !== "")
            ids.push(browserId)
        for (const id of ShellSettings.dockPinned) {
            if (AppModel.contains(id) && !ids.includes(id))
                ids.push(id)
        }
        return ids
    }

    width: row.implicitWidth + 2 * Theme.spaceLg
    height: dockHeight + Theme.radiusXl
    radius: Theme.radiusXl
    squareBottom: true
    strong: true

    Row {
        id: row
        anchors.left: parent.left
        anchors.leftMargin: Theme.spaceLg
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: Theme.radiusXl / 2
        spacing: Theme.spaceSm

        component DockItem: Item {
            id: item
            property string icon
            property url source
            property bool active: false
            signal activated()

            width: Theme.px(48)
            height: width
            scale: itemMouse.containsMouse ? 1.12 : 1
            Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Theme.easingStandard } }

            Rectangle {
                anchors.fill: parent
                radius: Theme.radiusMd
                color: item.active ? Theme.p.accent : (itemMouse.pressed ? Theme.p.accentSoft : "transparent")
                border.width: item.source.toString() !== "" ? 1 : 0
                border.color: Theme.p.tileInactiveBorder
                visible: item.active || itemMouse.pressed || item.source.toString() !== ""
            }
            Image {
                visible: item.source.toString() !== ""
                anchors.fill: parent
                anchors.margins: Theme.spaceXs
                source: item.source
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: false
            }
            Icon {
                visible: item.source.toString() === ""
                anchors.centerIn: parent
                name: item.icon
                size: Theme.iconSizeXl
                color: item.active ? Theme.p.textOnAccent : Theme.p.textPrimary
            }
            MouseArea {
                id: itemMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: item.activated()
            }
        }

        DockItem {
            icon: "grid"
            active: ShellState.launcherOpen
            onActivated: ShellState.toggleLauncher("pinned")
        }

        Repeater {
            model: root.pinned

            delegate: DockItem {
                required property string modelData
                readonly property var app: AppModel.app(modelData)
                source: app.iconPath.toString() !== "" ? app.iconPath : ""
                onActivated: AppModel.launch(modelData)
            }
        }

        Rectangle {
            width: 1
            height: Theme.px(28)
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.p.separator
        }

        DockItem {
            icon: "trash"
            onActivated: {
                if (!Qt.openUrlExternally("trash://"))
                    ShellState.showToast(qsTr("No application is registered to open the trash."))
            }
        }
    }
}
