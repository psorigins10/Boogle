pragma Singleton
import QtQuick

// ============================================================
// BOOGLE - Liquid Glass design tokens
// One place for motion, shape, colour and type. Tweak here and the
// whole app follows.
// ============================================================
QtObject {
    // The layer every GlassPanel looks through. AuroraBackground registers
    // itself here automatically.
    property Item backdrop: null

    // Smoothed pointer position (0..1 across the window). Main.qml feeds it.
    // Used for gentle parallax on the aurora and the welcome illustration.
    property real pointerX: 0.5
    property real pointerY: 0.5
    Behavior on pointerX { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
    Behavior on pointerY { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }

    // ---- Motion ----
    readonly property int fast: 140       // press, hover, small state changes
    readonly property int normal: 300     // panels, colour changes
    readonly property int slow: 520       // page transitions, entrances

    // Apple-style ease-out: quick start, long soft settle.
    // QML bezier format: [c1x, c1y, c2x, c2y, 1, 1]
    readonly property var curve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]

    // Spring values for the "liquid" overshoot (SpringAnimation)
    readonly property real springStrength: 3.2
    readonly property real springDamping: 0.26

    // ---- Shape ----
    readonly property real radiusXL: 32
    readonly property real radiusLarge: 26
    readonly property real radiusMedium: 18
    readonly property real radiusSmall: 12

    // ---- Brand colours ----
    readonly property color base: "#070A1A"
    readonly property color blue: "#4F8BFF"
    readonly property color sky: "#38BDF8"
    readonly property color violet: "#8B5CF6"
    readonly property color pink: "#E879F9"
    readonly property color mint: "#4ADE80"
    readonly property color danger: "#FB7185"

    // ---- Glass ----
    readonly property color glassTint: Qt.rgba(1, 1, 1, 0.09)
    readonly property color glassFill: Qt.rgba(1, 1, 1, 0.07)
    readonly property color glassFillHover: Qt.rgba(1, 1, 1, 0.13)
    readonly property color glassFillPressed: Qt.rgba(1, 1, 1, 0.19)

    // ---- Text ----
    readonly property color textPrimary: Qt.rgba(1, 1, 1, 0.96)
    readonly property color textSecondary: Qt.rgba(1, 1, 1, 0.66)
    readonly property color textTertiary: Qt.rgba(1, 1, 1, 0.44)

    // ---- Type ----
    // SF Pro on macOS, Segoe UI Variable on Windows 11, Inter elsewhere.
    // Qt quietly falls back to the system font when a family is missing.
    readonly property string fontFamily:
        Qt.platform.os === "osx" ? "SF Pro Display"
        : Qt.platform.os === "windows" ? "Segoe UI Variable Display"
        : "Inter"
}
