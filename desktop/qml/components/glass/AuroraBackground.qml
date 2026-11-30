import QtQuick
import QtQuick.Effects
import "."

// Colourful, slowly drifting backdrop. Glass only looks like glass when
// there is something luminous behind it, so every GlassPanel looks through
// this. It registers itself as Theme.backdrop.
Item {
    id: root

    property real radius: 0               // rounds the window corners
    property bool animated: true          // false = static (saves GPU)
    property color base: Theme.base
    property bool registerAsBackdrop: true

    property var blobs: [
        { color: "#6D4CFF", x: 0.16, y: 0.20, size: 0.58, parallax: 1.0 },
        { color: "#2F7BFF", x: 0.84, y: 0.82, size: 0.62, parallax: 1.6 },
        { color: "#E25CF5", x: 0.80, y: 0.14, size: 0.36, parallax: 0.7 },
        { color: "#18C8E6", x: 0.38, y: 0.96, size: 0.40, parallax: 1.2 }
    ]

    property real phase: 0
    NumberAnimation on phase {
        running: root.animated && root.visible
        from: 0
        to: Math.PI * 2
        duration: 70000
        loops: Animation.Infinite
    }

    Component.onCompleted: {
        if (registerAsBackdrop) Theme.backdrop = root
    }

    Item {
        id: scene
        anchors.fill: parent

        // Only mask when the window is rounded (not maximised)
        layer.enabled: root.radius > 0
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: sceneMask
        }

        Rectangle { anchors.fill: parent; color: root.base }

        // Blobs are rendered at low resolution and blurred - they are soft
        // anyway, so it looks identical and costs very little.
        Item {
            anchors.fill: parent
            layer.enabled: true
            layer.smooth: true
            layer.textureSize: Qt.size(Math.max(1, Math.ceil(width / 3)),
                                       Math.max(1, Math.ceil(height / 3)))
            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 40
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
                    opacity: 0.50

                    x: root.width * modelData.x - width / 2
                       + Math.cos(root.phase + index * 1.7) * root.width * 0.05
                       + (Theme.pointerX - 0.5) * root.width * 0.07 * modelData.parallax
                    y: root.height * modelData.y - height / 2
                       + Math.sin(root.phase + index * 2.3) * root.height * 0.05
                       + (Theme.pointerY - 0.5) * root.height * 0.07 * modelData.parallax
                }
            }
        }

        // Vignette - gives the glass depth to sit in front of
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.10) }
                GradientStop { position: 0.55; color: Qt.rgba(0, 0, 0, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.34) }
            }
        }
    }

    Item {
        id: sceneMask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        layer.smooth: true
        Rectangle { anchors.fill: parent; radius: root.radius }
    }
}
