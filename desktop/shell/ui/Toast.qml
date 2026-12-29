import QtQuick
import Kova.Ui

/*! Short message shown above the dock. Used to explain why an action could
 * not be performed. */
GlassPanel {
    id: root

    visible: ShellState.toastVisible
    opacity: visible ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.durationFast; easing.type: Theme.easingStandard } }

    width: text.implicitWidth + 2 * Theme.spaceXl
    height: Theme.px(42)
    radius: Theme.radiusPill
    elevation: 2

    Text {
        id: text
        anchors.centerIn: parent
        text: ShellState.toastMessage
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeBody
        color: Theme.p.textPrimary
    }
}
