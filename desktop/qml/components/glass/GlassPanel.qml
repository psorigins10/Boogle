import QtQuick
import QtQuick.Effects
import "."

// Frosted "liquid glass" surface: blurs whatever is behind it, adds a tint,
// a light-catching gradient, a specular rim and a soft shadow.
//
//   AuroraBackground { id: bg; anchors.fill: parent }
//   GlassPanel { backdrop: bg; width: 260; height: 400; Text { ... } }
//
// `backdrop` must be a SIBLING layer behind the panel, never a parent of it.
Item {
    id: root

    required property Item backdrop

    property real radius: Theme.radiusLarge
    property real blurAmount: 1.0            // 0..1
    property color tint: Theme.glassTint
    property real shadowOpacity: 0.28
    property bool interactive: false         // lifts + grows slightly on hover
    readonly property bool hovered: hover.hovered

    default property alias content: contentHolder.data

    // Extra backdrop sampled around the panel so the blur is correct at the edges.
    readonly property real _pad: 48

    // Region of the backdrop that sits behind this panel. Re-measured every
    // frame so glass stays correct while the panel (or a parent page) animates.
    property rect _region: Qt.rect(0, 0, width, height)
    function _syncRegion() {
        if (!backdrop) return
        const a = mapToItem(backdrop, 0, 0)
        const b = mapToItem(backdrop, width, height)
        _region = Qt.rect(a.x, a.y, b.x - a.x, b.y - a.y)
    }
    FrameAnimation {
        running: root.visible && root.opacity > 0
        onTriggered: root._syncRegion()
    }
    Component.onCompleted: _syncRegion()

    // ---- Hover lift ----
    HoverHandler { id: hover; enabled: root.interactive }
    scale: root.interactive && hover.hovered ? 1.015 : 1.0
    Behavior on scale {
        NumberAnimation {
            duration: Theme.normal
            easing.type: Easing.BezierCurve
            easing.bezierCurve: Theme.curve
        }
    }

    // ---- Shadow ----
    Rectangle {
        id: shadowCaster
        anchors.fill: parent
        anchors.margins: 1                   // hides dark fringe on rounded corners
        radius: root.radius
        color: "black"
        visible: false
        layer.enabled: true
    }
    MultiEffect {
        anchors.fill: shadowCaster
        source: shadowCaster
        shadowEnabled: true
        shadowColor: "black"
        shadowOpacity: root.shadowOpacity
        shadowBlur: 1.0
        shadowVerticalOffset: root.interactive && root.hovered ? 16 : 10
        Behavior on shadowVerticalOffset {
            NumberAnimation {
                duration: Theme.normal
                easing.type: Easing.BezierCurve
                easing.bezierCurve: Theme.curve
            }
        }
    }

    // ---- Blurred backdrop ----
    ShaderEffectSource {
        id: snapshot
        anchors.fill: parent
        anchors.margins: -root._pad
        sourceItem: root.backdrop
        sourceRect: Qt.rect(root._region.x - root._pad,
                            root._region.y - root._pad,
                            root._region.width + root._pad * 2,
                            root._region.height + root._pad * 2)
        live: true
        visible: false
    }
    MultiEffect {
        anchors.fill: snapshot
        source: snapshot
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 40
        blur: root.blurAmount
        saturation: 0.45                     // vibrancy
        brightness: 0.05
        contrast: -0.05
        maskEnabled: true
        maskSource: glassMask
    }
    Item {
        id: glassMask
        anchors.fill: snapshot
        visible: false
        layer.enabled: true
        layer.smooth: true
        Rectangle {
            anchors.fill: parent
            anchors.margins: root._pad
            radius: root.radius
        }
    }

    // ---- Surface: light falls from the top-left ----
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.20) }
            GradientStop { position: 0.5; color: root.tint }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.04) }
        }
    }

    // ---- Edge ----
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: 1
        border.color: Theme.glassEdge
    }
    // Specular rim along the top edge
    Rectangle {
        height: 1
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            leftMargin: root.radius * 0.8
            rightMargin: root.radius * 0.8
        }
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0) }
            GradientStop { position: 0.5; color: Theme.glassHighlight }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0) }
        }
    }

    Item { id: contentHolder; anchors.fill: parent }
}
