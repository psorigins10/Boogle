import QtQuick
import QtQuick.Controls.Basic
import "."

// Pill button with spring press / hover, a cursor-following sheen and,
// for the primary variant, a luminous gradient fill.
//   variant: "primary" | "secondary" | "ghost" | "danger"
AbstractButton {
    id: control

    property string variant: "secondary"
    property real radius: height / 2
    property color accentStart: Theme.sky
    property color accentEnd: Theme.violet
    property color textColor: variant === "danger" ? "#FFB4C0"
                              : variant === "ghost" ? Theme.textSecondary
                              : "#FFFFFF"
    property int pixelSize: 15

    readonly property bool _primary: variant === "primary"
    readonly property bool _danger: variant === "danger"
    readonly property bool _ghost: variant === "ghost"

    implicitWidth: Math.max(112, contentItem.implicitWidth + 48)
    implicitHeight: 48

    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1.0 : 0.5
    Behavior on opacity { NumberAnimation { duration: Theme.fast } }

    Keys.onReturnPressed: control.click()
    Keys.onEnterPressed: control.click()

    scale: control.down ? 0.965 : (control.hovered ? 1.025 : 1.0)
    Behavior on scale {
        SpringAnimation { spring: Theme.springStrength; damping: Theme.springDamping; epsilon: 0.001 }
    }

    contentItem: Text {
        text: control.text
        color: control.textColor
        font.family: Theme.fontFamily
        font.pixelSize: control.pixelSize
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Item {
        HoverHandler { id: hh }

        // Pointer cursor without touching click handling
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            cursorShape: Qt.PointingHandCursor
        }

        // Soft coloured glow under primary buttons
        Rectangle {
            visible: control._primary
            anchors.fill: parent
            anchors.margins: -8
            anchors.topMargin: -2
            anchors.bottomMargin: -14
            radius: control.radius + 8
            color: control.accentEnd
            opacity: control.hovered ? 0.30 : 0.16
            Behavior on opacity { NumberAnimation { duration: Theme.normal } }
        }
        Rectangle {
            visible: control._primary
            anchors.fill: parent
            anchors.margins: -3
            anchors.bottomMargin: -8
            radius: control.radius + 3
            color: control.accentStart
            opacity: control.hovered ? 0.24 : 0.10
            Behavior on opacity { NumberAnimation { duration: Theme.normal } }
        }

        // Luminous fill (primary)
        Rectangle {
            visible: control._primary
            anchors.fill: parent
            radius: control.radius
            opacity: control.down ? 0.80 : 0.94
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: control.accentStart }
                GradientStop { position: 1.0; color: control.accentEnd }
            }
        }

        // Danger tint
        Rectangle {
            visible: control._danger
            anchors.fill: parent
            radius: control.radius
            color: Qt.rgba(0.98, 0.44, 0.52, control.hovered ? 0.26 : 0.16)
            Behavior on color { ColorAnimation { duration: Theme.fast } }
        }

        // Glass skin on top of everything
        GlassSurface {
            anchors.fill: parent
            radius: control.radius
            visible: !control._ghost || control.hovered
            topColor: control._primary ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, control.hovered ? 0.22 : 0.15)
            midColor: control._primary ? Qt.rgba(1, 1, 1, 0.03)
                      : Qt.rgba(1, 1, 1, control.down ? 0.17 : control.hovered ? 0.10 : 0.06)
            bottomColor: control._primary ? Qt.rgba(0, 0, 0, 0.10) : Qt.rgba(1, 1, 1, 0.03)
            sheen: true
            sheenPoint: hh.point.position
            sheenAmount: control.hovered ? 1 : 0
            focusAmount: control.visualFocus ? 1 : 0
            focusColor: control._danger ? Theme.danger : Theme.sky
        }
    }
}
