import QtQuick
import "."

// Staggered entrance. Wrap any block and give it a delay:
//
//   Reveal { width: parent.width; delay: 120
//       GlassText { width: parent.width; text: "Hello" }
//   }
//
// Children should size themselves from `parent.width`.
Item {
    id: root

    property int delay: 0
    property real rise: 22
    property bool autoPlay: true
    default property alias content: holder.data

    implicitWidth: holder.childrenRect.width
    implicitHeight: holder.childrenRect.height

    function play() { enter.restart() }

    Item {
        id: holder
        width: root.width
        height: childrenRect.height
        opacity: 0
        y: root.rise
        scale: 0.985
    }

    SequentialAnimation {
        id: enter
        running: root.autoPlay

        PauseAnimation { duration: root.delay }
        ParallelAnimation {
            NumberAnimation {
                target: holder; property: "opacity"; to: 1
                duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve
            }
            NumberAnimation {
                target: holder; property: "y"; to: 0
                duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve
            }
            NumberAnimation {
                target: holder; property: "scale"; to: 1
                duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve
            }
        }
    }
}
