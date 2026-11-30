import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Shapes
import "."

// Glass checkbox with a springy tick.
AbstractButton {
    id: control

    checkable: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitHeight: 30
    implicitWidth: contentItem.implicitWidth

    Keys.onReturnPressed: control.toggle()

    contentItem: Row {
        spacing: 11

        Item {
            id: box
            width: 22
            height: 22
            anchors.verticalCenter: parent.verticalCenter

            scale: control.down ? 0.88 : 1.0
            Behavior on scale {
                SpringAnimation { spring: 4.5; damping: 0.3; epsilon: 0.001 }
            }

            Rectangle {
                anchors.fill: parent
                radius: 7
                opacity: control.checked ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Theme.sky }
                    GradientStop { position: 1.0; color: Theme.violet }
                }
            }

            GlassSurface {
                anchors.fill: parent
                radius: 7
                topColor: Qt.rgba(1, 1, 1, control.checked ? 0.30 : 0.14)
                midColor: Qt.rgba(1, 1, 1, control.hovered ? 0.10 : 0.05)
                bottomColor: Qt.rgba(1, 1, 1, 0.03)
                specular: false
                focusAmount: control.visualFocus ? 1 : 0
            }

            Shape {
                anchors.fill: parent
                opacity: control.checked ? 1 : 0
                scale: control.checked ? 1 : 0.3
                Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                Behavior on scale {
                    SpringAnimation { spring: 4.5; damping: 0.28; epsilon: 0.001 }
                }
                ShapePath {
                    strokeColor: "#FFFFFF"
                    strokeWidth: 2.4
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M 6 11.5 L 9.6 15 L 16.4 7.2" }
                }
            }
        }

        GlassText {
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            font.pixelSize: 13
            color: control.hovered ? Theme.textPrimary : Theme.textSecondary
            Behavior on color { ColorAnimation { duration: Theme.fast } }
        }
    }

    background: Item {
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            cursorShape: Qt.PointingHandCursor
        }
    }
}
