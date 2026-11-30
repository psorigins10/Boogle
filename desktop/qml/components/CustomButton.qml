import QtQuick
import "glass"

// Primary glass button (kept under its old name so existing code works).
GlassButton {
    id: root

    variant: "primary"

    // Backwards-compatible colour hooks.
    property alias gradientStart: root.accentStart
    property alias gradientEnd: root.accentEnd

    implicitWidth: 320
    implicitHeight: 54
    pixelSize: 15
}
