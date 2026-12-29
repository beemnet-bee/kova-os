import QtQuick

/**
 * Standard Kova push button with an optional icon, hover and focus states,
 * and keyboard activation.
 */
Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property bool highlighted: false
    property bool enabled_: enabled
    property int padding: Theme.spaceMd

    signal clicked()

    implicitHeight: Theme.px(40)
    implicitWidth: row.implicitWidth + 2 * root.padding
    radius: Theme.radiusMd
    color: {
        if (!root.enabled)
            return Theme.p.surfaceAlt
        if (root.highlighted)
            return root.hovered ? Qt.darker(Theme.p.accent, 1.08) : Theme.p.accent
        return root.hovered ? Theme.p.surfaceAlt : Theme.p.surface
    }
    border.width: root.activeFocus ? 2 : (root.highlighted ? 0 : 1)
    border.color: root.activeFocus ? Theme.p.accent : Theme.p.separator
    opacity: root.enabled ? 1 : 0.6
    activeFocusOnTab: true

    property bool hovered: mouseArea.containsMouse

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.spaceSm

        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: Theme.iconSizeMd
            anchors.verticalCenter: parent.verticalCenter
            color: root.highlighted ? Theme.p.textOnAccent : Theme.p.textPrimary
        }
        Text {
            visible: root.text !== ""
            text: root.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeBody
            font.weight: Font.Medium
            color: !root.enabled ? Theme.p.textDisabled
                : (root.highlighted ? Theme.p.textOnAccent : Theme.p.textPrimary)
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.clicked()
            event.accepted = true
        }
    }
}
