import QtQuick
import QtQuick.Controls.Basic
import "."

// StackView with soft liquid page transitions: pages drift sideways a
// little, scale and fade. Glass panels re-measure their backdrop every
// frame, so they stay correct while pages move.
StackView {
    id: root

    readonly property real _drift: 46

    pushEnter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "x"; from: root._drift; to: 0; duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "scale"; from: 0.965; to: 1; duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
        }
    }
    pushExit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.normal
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "x"; from: 0; to: -root._drift; duration: Theme.normal
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "scale"; from: 1; to: 0.975; duration: Theme.normal
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
        }
    }
    popEnter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "x"; from: -root._drift; to: 0; duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "scale"; from: 0.965; to: 1; duration: Theme.slow
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
        }
    }
    popExit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.normal
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "x"; from: 0; to: root._drift; duration: Theme.normal
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "scale"; from: 1; to: 0.975; duration: Theme.normal
                easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
        }
    }
    replaceEnter: pushEnter
    replaceExit: pushExit
}
