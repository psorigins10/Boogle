import QtQuick
import QtQuick.Shapes
import "."

// The glass "skin": gradient body, a light-catching rim (bright top-left,
// soft bottom-right), a specular line, an optional cursor-following sheen
// and an optional focus glow. No blur or shadow here, so it is cheap enough
// to use on buttons, fields and small cards.
Item {
    id: root

    property real radius: Theme.radiusLarge

    // Body gradient
    property color topColor: Qt.rgba(1, 1, 1, 0.20)
    property color midColor: Theme.glassTint
    property color bottomColor: Qt.rgba(1, 1, 1, 0.04)

    property real ringStrength: 1.0
    property bool specular: true

    // Cursor-following sheen (0..1 fades it in and out)
    property bool sheen: false
    property point sheenPoint: Qt.point(width / 2, height / 2)
    property real sheenAmount: 0
    Behavior on sheenAmount { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

    // Focus / error glow (0..1)
    property real focusAmount: 0
    property color focusColor: Theme.blue
    Behavior on focusAmount { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

    // Rounded-rectangle outline as an SVG path (used for ring + sheen)
    function _rrect(x, y, w, h, r) {
        r = Math.max(0, Math.min(r, w / 2, h / 2))
        return "M " + (x + r) + " " + y
             + " L " + (x + w - r) + " " + y
             + " A " + r + " " + r + " 0 0 1 " + (x + w) + " " + (y + r)
             + " L " + (x + w) + " " + (y + h - r)
             + " A " + r + " " + r + " 0 0 1 " + (x + w - r) + " " + (y + h)
             + " L " + (x + r) + " " + (y + h)
             + " A " + r + " " + r + " 0 0 1 " + x + " " + (y + h - r)
             + " L " + x + " " + (y + r)
             + " A " + r + " " + r + " 0 0 1 " + (x + r) + " " + y
             + " Z"
    }

    // ---- Body ----
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.topColor }
            GradientStop { position: 0.5; color: root.midColor }
            GradientStop { position: 1.0; color: root.bottomColor }
        }
    }

    // ---- Cursor sheen ----
    Shape {
        anchors.fill: parent
        visible: root.sheen && root.sheenAmount > 0.01
        opacity: root.sheenAmount

        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: root.sheenPoint.x
                centerY: root.sheenPoint.y
                centerRadius: Math.max(140, Math.max(root.width, root.height) * 0.6)
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.20) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
            }
            PathSvg { path: root._rrect(0, 0, root.width, root.height, root.radius) }
        }
    }

    // ---- Gradient rim (outer rounded rect minus inner rounded rect) ----
    Shape {
        anchors.fill: parent
        layer.enabled: true
        layer.samples: 4

        ShapePath {
            strokeWidth: -1
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x1: 0; y1: 0
                x2: root.width; y2: root.height
                GradientStop { position: 0.00; color: Qt.rgba(1, 1, 1, 0.62 * root.ringStrength) }
                GradientStop { position: 0.30; color: Qt.rgba(1, 1, 1, 0.15 * root.ringStrength) }
                GradientStop { position: 0.70; color: Qt.rgba(1, 1, 1, 0.07 * root.ringStrength) }
                GradientStop { position: 1.00; color: Qt.rgba(1, 1, 1, 0.34 * root.ringStrength) }
            }
            PathSvg {
                path: root._rrect(0, 0, root.width, root.height, root.radius) + " "
                      + root._rrect(1.25, 1.25, root.width - 2.5, root.height - 2.5,
                                    root.radius - 1.25)
            }
        }
    }

    // ---- Specular line along the top edge ----
    Rectangle {
        visible: root.specular && root.width > root.radius * 2
        height: 1
        anchors {
            top: parent.top
            topMargin: 1
            left: parent.left
            right: parent.right
            leftMargin: root.radius * 0.75
            rightMargin: root.radius * 0.75
        }
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0) }
            GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.70) }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0) }
        }
    }

    // ---- Focus / error glow ----
    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: root.radius + 1
        color: "transparent"
        border.width: 1.5
        border.color: Qt.rgba(root.focusColor.r, root.focusColor.g,
                              root.focusColor.b, 0.95 * root.focusAmount)
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: -5
        radius: root.radius + 5
        color: "transparent"
        border.width: 4
        border.color: Qt.rgba(root.focusColor.r, root.focusColor.g,
                              root.focusColor.b, 0.20 * root.focusAmount)
    }
}
