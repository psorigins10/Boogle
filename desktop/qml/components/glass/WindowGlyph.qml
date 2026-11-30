import QtQuick
import QtQuick.Shapes
import "."

// Crisp vector icons for the window controls: "min", "max", "restore", "close".
Item {
    id: root

    property string glyph: "min"
    property color color: Theme.textPrimary

    width: 12
    height: 12
    anchors.centerIn: parent

    Shape {
        anchors.fill: parent
        layer.enabled: true
        layer.samples: 4

        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.glyph === "min" ? "M 1 6 L 11 6"
                    : root.glyph === "max" ? "M 1.5 1.5 L 10.5 1.5 L 10.5 10.5 L 1.5 10.5 Z"
                    : root.glyph === "restore"
                      ? "M 3.5 3.5 L 3.5 1.2 L 10.8 1.2 L 10.8 8.5 L 8.5 8.5 M 1.2 3.5 L 8.5 3.5 L 8.5 10.8 L 1.2 10.8 Z"
                    : "M 1.5 1.5 L 10.5 10.5 M 10.5 1.5 L 1.5 10.5"
            }
        }
    }
}
