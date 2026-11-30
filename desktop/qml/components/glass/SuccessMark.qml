import QtQuick
import QtQuick.Shapes
import "."

// Animated "done" badge: glass disc pops in, tick springs, ripple expands.
Item {
    id: root

    property color color: Theme.mint

    implicitWidth: 96
    implicitHeight: 96

    Rectangle {
        id: ripple
        anchors.centerIn: parent
        width: 76
        height: 76
        radius: 38
        color: "transparent"
        border.width: 2
        border.color: root.color
        opacity: 0
    }

    Item {
        id: disc
        anchors.centerIn: parent
        width: 76
        height: 76
        scale: 0.4
        opacity: 0

        Rectangle {
            anchors.fill: parent
            anchors.margins: -10
            radius: width / 2
            color: root.color
            opacity: 0.14
        }
        GlassSurface {
            anchors.fill: parent
            radius: 38
            topColor: Qt.rgba(root.color.r, root.color.g, root.color.b, 0.40)
            midColor: Qt.rgba(root.color.r, root.color.g, root.color.b, 0.16)
            bottomColor: Qt.rgba(root.color.r, root.color.g, root.color.b, 0.08)
        }

        Shape {
            id: tick
            anchors.centerIn: parent
            width: 34
            height: 34
            scale: 0.2
            opacity: 0
            ShapePath {
                strokeColor: "#FFFFFF"
                strokeWidth: 4
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M 6 18 L 14 26 L 28 9" }
            }
        }
    }

    SequentialAnimation {
        running: root.visible
        loops: 1

        ParallelAnimation {
            NumberAnimation { target: disc; property: "opacity"; to: 1; duration: 220 }
            SpringAnimation { target: disc; property: "scale"; to: 1; spring: 3.6; damping: 0.24; epsilon: 0.001 }
        }
        ParallelAnimation {
            NumberAnimation { target: tick; property: "opacity"; to: 1; duration: 160 }
            SpringAnimation { target: tick; property: "scale"; to: 1; spring: 4.2; damping: 0.22; epsilon: 0.001 }
            SequentialAnimation {
                NumberAnimation { target: ripple; property: "opacity"; from: 0.7; to: 0; duration: 900; easing.type: Easing.OutCubic }
            }
            NumberAnimation { target: ripple; property: "scale"; from: 1; to: 1.9; duration: 900; easing.type: Easing.OutCubic }
        }
    }
}
