import QtQuick
import QtQuick.Effects
import "."

// Liquid-glass surface: optional backdrop blur, soft shadow, the glass skin,
// and optional hover / press behaviour.
//
//   GlassPanel { width: 260; height: 400; Text { ... } }
//
// `frosted: false` skips the blur (cheaper - use it on small cards).
// `elevated: false` skips the shadow.
Item {
    id: root

    // The layer to look through (set automatically by AuroraBackground).
    property Item backdrop: Theme.backdrop

    property real radius: Theme.radiusLarge
    property bool frosted: true
    property bool elevated: true
    property real blurAmount: 1.0
    property color tint: Theme.glassTint
    property real shadowOpacity: 0.30

    // interactive: lifts + sheens on hover.  clickable: also emits clicked().
    property bool interactive: false
    property bool clickable: false
    readonly property bool hovered: hover.hovered
    readonly property bool pressed: tap.pressed
    signal clicked()

    default property alias content: contentHolder.data

    // ---- Backdrop region tracking (so the blur stays correct while the
    //      panel or a parent page animates) ----
    readonly property real _pad: 48
    property rect _region: Qt.rect(0, 0, width, height)
    function _syncRegion() {
        if (!backdrop) return
        const a = mapToItem(backdrop, 0, 0)
        const b = mapToItem(backdrop, width, height)
        _region = Qt.rect(a.x, a.y, b.x - a.x, b.y - a.y)
    }
    FrameAnimation {
        running: root.frosted && root.backdrop !== null && root.visible && root.opacity > 0
        onTriggered: root._syncRegion()
    }
    Component.onCompleted: _syncRegion()

    // ---- Hover / press ----
    HoverHandler { id: hover; enabled: root.interactive || root.clickable }
    TapHandler { id: tap; enabled: root.clickable; onTapped: root.clicked() }

    scale: root.pressed ? 0.982
         : (root.hovered && (root.interactive || root.clickable)) ? 1.012 : 1.0
    Behavior on scale {
        SpringAnimation { spring: Theme.springStrength; damping: Theme.springDamping; epsilon: 0.001 }
    }

    // ---- Shadow ----
    Loader {
        anchors.fill: parent
        active: root.elevated
        sourceComponent: Item {
            Rectangle {
                id: caster
                anchors.fill: parent
                anchors.margins: 1                 // hides a dark fringe on the rounded corners
                radius: root.radius
                color: "black"
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: caster
                source: caster
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: root.shadowOpacity
                shadowBlur: 1.0
                shadowVerticalOffset: (root.hovered && root.interactive) ? 18 : 12
                Behavior on shadowVerticalOffset {
                    NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic }
                }
            }
        }
    }

    // ---- Blurred backdrop ----
    Loader {
        anchors.fill: parent
        active: root.frosted && root.backdrop !== null
        sourceComponent: Item {
            ShaderEffectSource {
                id: snapshot
                anchors.fill: parent
                anchors.margins: -root._pad
                sourceItem: root.backdrop
                sourceRect: Qt.rect(root._region.x - root._pad,
                                    root._region.y - root._pad,
                                    root._region.width + root._pad * 2,
                                    root._region.height + root._pad * 2)
                // Half resolution: same look once blurred, a quarter of the cost.
                textureSize: Qt.size(Math.max(1, Math.ceil(width / 2)),
                                     Math.max(1, Math.ceil(height / 2)))
                live: true
                visible: false
            }
            MultiEffect {
                anchors.fill: snapshot
                source: snapshot
                autoPaddingEnabled: false
                blurEnabled: true
                blurMax: 24
                blur: root.blurAmount
                saturation: 0.45                    // vibrancy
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
        }
    }

    // ---- Glass skin ----
    GlassSurface {
        anchors.fill: parent
        radius: root.radius
        midColor: root.tint
        sheen: root.interactive || root.clickable
        sheenPoint: hover.point.position
        sheenAmount: root.hovered ? 1 : 0
    }

    Item { id: contentHolder; anchors.fill: parent }
}
