import QtQuick
import Kova.Ui
import Kova.Shell

/**
 * Shortcuts on the left of the desktop.
 *
 * Shortcuts activate on a double click. "Home" and "Recycle Bin" open
 * through the system's registered handlers; "Kova Store" starts when it is
 * installed. Shortcuts for features that are still under development report
 * that when activated instead of pretending to work.
 */
Column {
    id: root

    spacing: Theme.spaceLg

    readonly property var shortcuts: [
        { label: qsTr("This PC"), icon: "monitor", color: "#4C8DFF", action: "this-pc" },
        { label: qsTr("Home"), icon: "folder", color: "#F0B43C", action: "home" },
        { label: qsTr("Recycle Bin"), icon: "trash", color: "#8A93A6", action: "trash" },
        { label: qsTr("Kova Store"), icon: "store", color: "#7C5CFC", action: "store" }
    ]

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

    Repeater {
        model: root.shortcuts

        delegate: AppTile {
            required property var modelData
            label: modelData.label
            icon: modelData.icon
            tileColor: modelData.color
            activateOnSingleClick: false
            onActivated: root.activate(modelData.action)
        }
    }

    // The browser shortcut appears only when a default browser is installed.
    AppTile {
        readonly property string browserId: AppModel.defaultHandler("x-scheme-handler/http")
        visible: browserId !== ""
        label: browserId !== "" ? AppModel.app(browserId).name : ""
        source: browserId !== "" && AppModel.app(browserId).iconPath.toString() !== ""
               ? AppModel.app(browserId).iconPath : ""
        activateOnSingleClick: false
        onActivated: if (browserId !== "")
            AppModel.launch(browserId)
    }
}
