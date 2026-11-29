import QtQuick
import QtQuick.Controls.Basic
import "."

// Drop-in StackView with soft fade + scale page transitions.
// Only opacity and scale are animated (no sliding), which keeps glass
// panels inside pages looking right mid-transition.
StackView {
    id: root

    pushEnter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1
                duration: Theme.normal; easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "scale"; from: 0.97; to: 1
                duration: Theme.slow; easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
        }
    }
    pushExit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1; to: 0
                duration: Theme.fast; easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "scale"; from: 1; to: 1.02
                duration: Theme.normal; easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
        }
    }
    popEnter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1
                duration: Theme.normal; easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "scale"; from: 1.03; to: 1
                duration: Theme.slow; easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
        }
    }
    popExit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1; to: 0
                duration: Theme.fast; easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            NumberAnimation { property: "scale"; from: 1; to: 0.97
                duration: Theme.normal; easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
        }
    }
    replaceEnter: pushEnter
    replaceExit: pushExit
}
