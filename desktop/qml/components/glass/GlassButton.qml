import QtQuick
import QtQuick.Controls.Basic
import "."

// Pill button with spring-feel press/hover. Set `accent` for a primary action.
AbstractButton {
    id: control

    property color accent: "transparent"

    implicitWidth: Math.max(96, contentItem.implicitWidth + 40)
    implicitHeight: 44

    scale: control.down ? 0.96 : (control.hovered ? 1.02 : 1.0)
    Behavior on scale {
        NumberAnimation {
            duration: Theme.fast
            easing.type: Easing.BezierCurve
            easing.bezierCurve: Theme.curve
        }
    }

    contentItem: Text {
        text: control.text
        color: Theme.textPrimary
        font.pixelSize: 14
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: height / 2
        color: Qt.rgba(1, 1, 1, control.down ? 0.26 : control.hovered ? 0.20 : 0.12)
        border.width: 1
        border.color: Theme.glassEdge
        Behavior on color { ColorAnimation { duration: Theme.fast } }

        Rectangle {                                   // accent wash for primary buttons
            anchors.fill: parent
            radius: parent.radius
            color: control.accent
            opacity: control.accent.a > 0 ? 0.55 : 0
        }
    }
}
