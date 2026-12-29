import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Personalisation panel (opened from the quick settings gear).
 *
 * Theme packs switch accent colours, wallpaper and colour mode together;
 * typeface, desktop clock design and interface density are also selectable.
 * Everything is persisted through ShellSettings, so the choices survive
 * restarts.
 */
GlassPanel {
    id: root

    readonly property real panelWidth: Theme.px(370)
    readonly property bool shown: ShellState.personalisationOpen

    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.94
    visible: opacity > 0.01
    Behavior on opacity { NumberAnimation { duration: Theme.durationNormal; easing.type: Theme.easingDecelerate } }
    Behavior on scale { NumberAnimation { duration: Theme.durationNormal; easing.type: Theme.easingDecelerate } }

    width: panelWidth
    height: layout.implicitHeight + 2 * Theme.px(22)
    radius: Theme.px(22)
    strong: true

    component SectionLabel: Text {
        font.family: Theme.fontFamily
        font.pixelSize: Theme.px(12)
        font.weight: Font.DemiBold
        font.letterSpacing: Theme.px(1.2)
        color: Theme.p.textTertiary
    }

    component ChoiceButton: Rectangle {
        id: choice
        property string label
        property bool selected: false
        signal chosen()

        width: (parent.width - 2 * Theme.px(10)) / 3
        height: Theme.px(36)
        radius: Theme.radiusMd
        color: selected ? Theme.p.accentSoft : (mouse.containsMouse ? Theme.p.surfaceAlt : Theme.p.surfaceAlt)
        border.width: selected ? 2 : 1
        border.color: selected ? Theme.p.accent : Theme.p.separator
        Text {
            anchors.centerIn: parent
            text: choice.label
            font.family: Theme.fontFamily
            font.pixelSize: Theme.px(13.5)
            font.weight: choice.selected ? Font.Bold : Font.Medium
            color: choice.selected ? Theme.p.accent : Theme.p.textPrimary
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: choice.chosen()
        }
    }

    Column {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.px(22)
        spacing: Theme.px(16)

        Text {
            text: qsTr("Personalise")
            font.family: Theme.fontFamily
            font.pixelSize: Theme.px(18)
            font.weight: Font.Bold
            color: Theme.p.textPrimary
        }

        // ---- Theme packs -----------------------------------------------------
        SectionLabel { text: qsTr("THEME") }
        Grid {
            columns: 3
            columnSpacing: Theme.px(10)
            rowSpacing: Theme.px(10)
            width: parent.width

            Repeater {
                model: Object.keys(Theme.packs)

                delegate: Rectangle {
                    id: packTile
                    required property string modelData
                    readonly property var info: Theme.packs[modelData]
                    readonly property bool selected: ShellSettings.themePack === modelData

                    width: (parent.width - 2 * Theme.px(10)) / 3
                    height: Theme.px(58)
                    radius: Theme.radiusMd
                    color: selected ? Theme.p.accentSoft : Theme.p.surfaceAlt
                    border.width: selected ? 2 : 1
                    border.color: selected ? Theme.p.accent : Theme.p.separator

                    Column {
                        anchors.centerIn: parent
                        spacing: Theme.px(7)
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Theme.px(34)
                            height: Theme.px(18)
                            radius: Theme.px(9)
                            gradient: Gradient {
                                GradientStop { position: 0; color: packTile.info.accent }
                                GradientStop { position: 1; color: packTile.info.violet }
                            }
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: packTile.info.label
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.px(12.5)
                            font.weight: packTile.selected ? Font.Bold : Font.Medium
                            color: packTile.selected ? Theme.p.accent : Theme.p.textPrimary
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: ShellState.applyThemePack(packTile.modelData)
                    }
                }
            }
        }

        // ---- Typeface ----------------------------------------------------------
        SectionLabel { text: qsTr("TYPEFACE") }
        Row {
            spacing: Theme.px(10)
            width: parent.width

            Repeater {
                model: [
                    { id: "Space Grotesk", label: "Grotesk" },
                    { id: "Quicksand", label: "Quicksand" },
                    { id: "Cascadia Mono", label: "Mono" }
                ]

                delegate: ChoiceButton {
                    required property var modelData
                    width: (parent.width - 2 * Theme.px(10)) / 3
                    label: modelData.label
                    selected: ShellSettings.fontFamily === modelData.id
                    onChosen: ShellSettings.fontFamily = modelData.id
                }
            }
        }

        // ---- Desktop clock -----------------------------------------------------
        SectionLabel { text: qsTr("DESKTOP CLOCK") }
        Row {
            spacing: Theme.px(10)
            width: parent.width

            Repeater {
                model: [
                    { id: "classic", label: "Classic" },
                    { id: "minimal", label: "Minimal" },
                    { id: "analog", label: "Analog" }
                ]

                delegate: ChoiceButton {
                    required property var modelData
                    width: (parent.width - 2 * Theme.px(10)) / 3
                    label: modelData.label
                    selected: ShellSettings.clockStyle === modelData.id
                    onChosen: ShellSettings.clockStyle = modelData.id
                }
            }
        }

        // ---- Desktop widgets -----------------------------------------------------
        SectionLabel { text: qsTr("DESKTOP WIDGETS") }
        Row {
            spacing: Theme.px(10)
            width: parent.width

            Repeater {
                model: [
                    { key: "widgetClock", label: qsTr("Clock") },
                    { key: "widgetNotes", label: qsTr("Notes") },
                    { key: "widgetSystem", label: qsTr("System") }
                ]

                delegate: Rectangle {
                    id: widgetChoice
                    required property var modelData
                    readonly property bool selected: ShellSettings[modelData.key]
                    width: (parent.width - 2 * Theme.px(10)) / 3
                    height: Theme.px(36)
                    radius: Theme.radiusMd
                    color: selected ? Theme.p.accentSoft : Theme.p.surfaceAlt
                    border.width: selected ? 2 : 1
                    border.color: selected ? Theme.p.accent : Theme.p.separator
                    Text {
                        anchors.centerIn: parent
                        text: widgetChoice.modelData.label
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.px(13.5)
                        font.weight: widgetChoice.selected ? Font.Bold : Font.Medium
                        color: widgetChoice.selected ? Theme.p.accent : Theme.p.textPrimary
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: ShellSettings[widgetChoice.modelData.key] =
                            !ShellSettings[widgetChoice.modelData.key]
                    }
                }
            }
        }

        // ---- Interface density ---------------------------------------------------
        SectionLabel { text: qsTr("INTERFACE SCALE") }
        Row {
            spacing: Theme.px(10)
            width: parent.width

            Repeater {
                model: [
                    { label: "Compact", value: 0.78 },
                    { label: "Standard", value: 0.85 },
                    { label: "Large", value: 1.0 }
                ]

                delegate: ChoiceButton {
                    required property var modelData
                    width: (parent.width - 2 * Theme.px(10)) / 3
                    label: modelData.label
                    selected: Math.abs(ShellSettings.density - modelData.value) < 0.01
                    onChosen: ShellSettings.density = modelData.value
                }
            }
        }
    }
}
