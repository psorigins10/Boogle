import QtQuick
import QtQuick.Window
import "glass"

Item {
    id: titleBar

    // The window this title bar controls (Main.qml passes its ApplicationWindow).
    property var targetWindow

    readonly property bool maximized: targetWindow
                                      && targetWindow.visibility === Window.Maximized
    readonly property bool canMaximize: targetWindow && targetWindow.allowMaximize

    function toggleMaximize() {
        if (!canMaximize) return
        if (maximized) targetWindow.showNormal()
        else targetWindow.showMaximized()
    }

    height: 60

    // ----------------------------------------------------------
    // BRANDING
    // ----------------------------------------------------------
    Row {
        id: branding
        anchors.left: parent.left
        anchors.leftMargin: 28
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Image {
            width: 28
            height: 32
            anchors.verticalCenter: parent.verticalCenter
            source: "../assets/boogle-mark.svg"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        GlassText {
            anchors.verticalCenter: parent.verticalCenter
            text: "Boogle"
            font.pixelSize: 19
            font.weight: Font.DemiBold
        }
    }

    // ----------------------------------------------------------
    // WINDOW CONTROLS - one floating glass capsule
    // ----------------------------------------------------------
    GlassPanel {
        id: controls

        anchors.right: parent.right
        anchors.rightMargin: 22
        anchors.verticalCenter: parent.verticalCenter

        width: 3 * 38 + 2 * 4 + 12
        height: 40
        radius: 20
        frosted: false
        elevated: false

        Row {
            anchors.centerIn: parent
            spacing: 4

            // ---- Minimise ----
            Item {
                width: 38; height: 28
                Rectangle {
                    anchors.fill: parent; radius: 14
                    color: Qt.rgba(1, 1, 1, minArea.containsMouse ? 0.16 : 0)
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                }
                WindowGlyph { glyph: "min" }
                MouseArea {
                    id: minArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (titleBar.targetWindow) titleBar.targetWindow.showMinimized()
                }
            }

            // ---- Maximise / restore ----
            Item {
                width: 38; height: 28
                opacity: titleBar.canMaximize ? 1 : 0.35
                Behavior on opacity { NumberAnimation { duration: Theme.normal } }

                Rectangle {
                    anchors.fill: parent; radius: 14
                    color: Qt.rgba(1, 1, 1, maxArea.containsMouse && titleBar.canMaximize ? 0.16 : 0)
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                }
                WindowGlyph { glyph: titleBar.maximized ? "restore" : "max" }
                MouseArea {
                    id: maxArea
                    anchors.fill: parent
                    enabled: titleBar.canMaximize
                    hoverEnabled: true
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: titleBar.toggleMaximize()
                }
            }

            // ---- Close ----
            Item {
                width: 38; height: 28
                Rectangle {
                    anchors.fill: parent; radius: 14
                    color: closeArea.containsMouse ? Qt.rgba(0.98, 0.32, 0.42, 0.85) : Qt.rgba(1, 1, 1, 0)
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                }
                WindowGlyph { glyph: "close" }
                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (titleBar.targetWindow) titleBar.targetWindow.close()
                }
            }
        }
    }

    // ----------------------------------------------------------
    // DRAG + DOUBLE-CLICK AREA
    // ----------------------------------------------------------
    Item {
        anchors.left: branding.right
        anchors.leftMargin: 12
        anchors.right: controls.left
        anchors.rightMargin: 8
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        DragHandler {
            target: null
            onActiveChanged: {
                if (active && titleBar.targetWindow)
                    titleBar.targetWindow.startSystemMove()
            }
        }

        TapHandler {
            acceptedButtons: Qt.LeftButton
            onDoubleTapped: titleBar.toggleMaximize()
        }
    }
}
