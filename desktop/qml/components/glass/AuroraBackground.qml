import QtQuick
import QtQuick.Effects

// Colorful, slowly drifting backdrop. Glass only looks like glass when there
// is something colorful behind it to blur, so every GlassPanel points at this.
Item {
    id: root

    property color base: "#0a0d1c"
    property bool animated: true          // set false to save GPU
    property var blobs: [
        { color: "#6d5cff", x: 0.18, y: 0.22, size: 0.55 },
        { color: "#ff5fa2", x: 0.82, y: 0.18, size: 0.42 },
        { color: "#18c8e6", x: 0.62, y: 0.86, size: 0.58 },
        { color: "#ffb454", x: 0.10, y: 0.90, size: 0.34 }
    ]

    property real phase: 0
    NumberAnimation on phase {
        running: root.animated && root.visible
        from: 0
        to: Math.PI * 2
        duration: 60000
        loops: Animation.Infinite
    }

    Rectangle { anchors.fill: parent; color: root.base }

    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect {
            blurEnabled: true
            blurMax: 64
            blur: 1.0
        }

        Repeater {
            model: root.blobs
            delegate: Rectangle {
                required property var modelData
                required property int index

                width: root.width * modelData.size
                height: width
                radius: width / 2
                color: modelData.color
                opacity: 0.55
                x: root.width * modelData.x - width / 2
                   + Math.cos(root.phase + index * 1.7) * root.width * 0.05
                y: root.height * modelData.y - height / 2
                   + Math.sin(root.phase + index * 2.3) * root.height * 0.05
            }
        }
    }
}
