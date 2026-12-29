import QtQuick

/**
 * Kova slider with an accent fill and a floating handle.
 *
 * value is normalised to 0..1. The control reports itself as a slider to
 * accessibility tools and supports keyboard adjustment.
 */
Item {
    id: root

    property real value: 0
    property bool available: true
    property real trackHeight: Theme.px(6)
    property real handleSize: Theme.px(18)

    signal moved(real newValue)

    implicitHeight: Math.max(handleSize, Theme.px(28))
    implicitWidth: Theme.px(180)
    opacity: available ? 1 : 0.45

    Accessible.role: Accessible.Slider
    Accessible.name: "slider"
    Accessible.description: Math.round(value * 100) + "%"
    activeFocusOnTab: true

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - root.handleSize
        anchors.horizontalCenter: parent.horizontalCenter
        height: root.trackHeight
        radius: height / 2
        color: Theme.p.surfaceAlt
        border.width: 1
        border.color: Theme.p.separator

        Rectangle {
            width: root.value * parent.width
            height: parent.height
            radius: parent.radius
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.p.accent }
                GradientStop { position: 1; color: Theme.p.accentViolet }
            }
        }
    }

    Rectangle {
        id: handle
        anchors.verticalCenter: parent.verticalCenter
        x: track.x + root.value * track.width - width / 2
        width: root.handleSize
        height: root.handleSize
        radius: width / 2
        color: Theme.p.surface
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Theme.p.accent : Theme.p.separator
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.5
            height: parent.height * 0.5
            radius: width / 2
            color: Theme.p.accent
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.available
        onClicked: mouse => root.__setValue(mouse.x / track.width)
        onPositionChanged: mouse => {
            if (pressed)
                root.__setValue(mouse.x / track.width)
        }
    }

    function __setValue(raw) {
        const clamped = Math.max(0, Math.min(1, raw))
        if (!Math.abs(clamped - root.value))
            return
        root.value = clamped
        root.moved(clamped)
    }

    Keys.onPressed: event => {
        const step = event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown ? 0.1 : 0.05
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Down || event.key === Qt.Key_PageDown) {
            root.__setValue(root.value - step)
            event.accepted = true
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Up || event.key === Qt.Key_PageUp) {
            root.__setValue(root.value + step)
            event.accepted = true
        }
    }
}
