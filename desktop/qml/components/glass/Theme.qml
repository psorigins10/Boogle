pragma Singleton
import QtQuick

// Shared motion + glass tokens. Tweak here and the whole UI follows.
QtObject {
    // ---- Motion ----
    readonly property int fast: 140      // press, hover, small state changes
    readonly property int normal: 280    // panels, color changes
    readonly property int slow: 480      // page transitions, entrances

    // Apple-style ease-out: quick start, long soft settle.
    // QML bezier format: [c1x, c1y, c2x, c2y, 1, 1]
    readonly property var curve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]

    // ---- Shape ----
    readonly property real radiusLarge: 28
    readonly property real radiusMedium: 20
    readonly property real radiusSmall: 14

    // ---- Glass ----
    readonly property color glassTint: Qt.rgba(1, 1, 1, 0.10)
    readonly property color glassEdge: Qt.rgba(1, 1, 1, 0.26)
    readonly property color glassHighlight: Qt.rgba(1, 1, 1, 0.60)

    // ---- Text ----
    readonly property color textPrimary: Qt.rgba(1, 1, 1, 0.95)
    readonly property color textSecondary: Qt.rgba(1, 1, 1, 0.62)
}
