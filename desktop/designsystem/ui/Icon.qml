import QtQuick
import Kova.Ui

/**
 * A member of the Kova icon family, tinted to any color.
 *
 * Icons are rendered on demand by the design system's image provider, so the
 * same source works on every scene-graph backend and in every theme. The
 * provider is registered with the engine by the IconRegistration object below
 * the first time an icon is created.
 */
Item {
    id: root

    /*! Icon name from branding/icons/kova (without extension). */
    property string name: ""
    /*! Rendered size in pixels. */
    property real size: Theme.iconSizeLg
    /*! Tint color. */
    property color color: Theme.p.textPrimary

    implicitWidth: size
    implicitHeight: size

    IconRegistration {
        id: registration
    }

    Image {
        objectName: "iconImage"
        anchors.fill: parent
        visible: root.name !== "" && registration.ready
        asynchronous: false
        smooth: true
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(root.size, root.size)
        // The color is passed without its "#" so it cannot be mistaken for
        // the URL fragment.
        source: root.name !== "" && registration.ready
            ? "image://kova-icon/" + root.name + "/" + String(root.color).replace("#", "") + "/"
              + Math.max(1, Math.round(root.size))
            : ""
    }
}
