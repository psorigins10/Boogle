import QtQuick
import QtQuick.Controls.Basic

import "../components/glass"

Item {
    id: page

    // Signal emitted when the user clicks Get Started.
    signal getStarted()

    // Pointer offset from the window centre (-0.5 .. 0.5) for parallax.
    readonly property real px: Theme.pointerX - 0.5
    readonly property real py: Theme.pointerY - 0.5

    // ========================================================
    // A small floating glass chip (inline component)
    // ========================================================

    component FloatChip: Item {
        id: chip

        property string label: ""
        property color dot: Theme.sky
        property real floatAmount: 8
        property int floatMs: 3200

        width: chipRow.implicitWidth + 32
        height: 40

        transform: Translate { id: bob }

        SequentialAnimation {
            running: true
            loops: Animation.Infinite

            NumberAnimation {
                target: bob; property: "y"
                from: -chip.floatAmount; to: chip.floatAmount
                duration: chip.floatMs; easing.type: Easing.InOutSine
            }
            NumberAnimation {
                target: bob; property: "y"
                from: chip.floatAmount; to: -chip.floatAmount
                duration: chip.floatMs; easing.type: Easing.InOutSine
            }
        }

        GlassPanel {
            anchors.fill: parent
            radius: 20
            frosted: false
            shadowOpacity: 0.22

            Row {
                id: chipRow
                anchors.centerIn: parent
                spacing: 9

                Rectangle {
                    width: 9; height: 9; radius: 4.5
                    color: chip.dot
                    anchors.verticalCenter: parent.verticalCenter
                }

                GlassText {
                    text: chip.label
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    // ========================================================
    // LEFT SIDE - GLASS ILLUSTRATION
    // ========================================================

    Item {
        id: art

        x: 36
        width: page.width * 0.50
        height: page.height

        // ---- Back violet glass card ----
        GlassPanel {
            width: 232
            height: 304
            radius: 30
            frosted: false
            tint: Qt.rgba(0.55, 0.36, 1.0, 0.20)

            x: art.width / 2 - width / 2 - 84 + page.px * -26
            y: art.height / 2 - height / 2 + 56 + page.py * -18

            rotation: -9

            SequentialAnimation on rotation {
                loops: Animation.Infinite
                NumberAnimation { to: -5; duration: 4200; easing.type: Easing.InOutSine }
                NumberAnimation { to: -9; duration: 4200; easing.type: Easing.InOutSine }
            }
        }

        // ---- Main "browser" glass card ----
        GlassPanel {
            id: browser

            width: Math.min(384, art.width * 0.9)
            height: 326
            radius: 32
            frosted: false

            x: art.width / 2 - width / 2 + 16 + page.px * 20
            y: art.height / 2 - height / 2 - 6 + page.py * 14

            rotation: 5

            SequentialAnimation on rotation {
                loops: Animation.Infinite
                NumberAnimation { to: 6.5; duration: 4800; easing.type: Easing.InOutSine }
                NumberAnimation { to: 3.5; duration: 4800; easing.type: Easing.InOutSine }
            }

            // Window dots
            Row {
                x: 24
                y: 22
                spacing: 9

                Repeater {
                    model: [Theme.sky, Theme.blue, Theme.violet]

                    Rectangle {
                        required property var modelData
                        width: 12; height: 12; radius: 6
                        color: modelData
                        opacity: 0.95
                    }
                }
            }

            Rectangle {
                x: 0; y: 54
                width: parent.width; height: 1
                color: Qt.rgba(1, 1, 1, 0.10)
            }

            // Pulsing glow behind the logo
            Rectangle {
                id: logoGlow
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -12
                width: 168; height: 168; radius: 84
                color: Theme.blue
                opacity: 0.14

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.28; duration: 2400; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0.12; duration: 2400; easing.type: Easing.InOutSine }
                }
                SequentialAnimation on scale {
                    loops: Animation.Infinite
                    NumberAnimation { to: 1.12; duration: 2400; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0.94; duration: 2400; easing.type: Easing.InOutSine }
                }
            }

            Image {
                width: 112
                height: 112
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -12
                source: "../assets/boogle-mark.svg"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            // Search pill with a typewriter
            GlassSurface {
                id: searchPill

                width: parent.width * 0.80
                height: 50
                radius: 25
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 34

                topColor: Qt.rgba(0, 0, 0, 0.16)
                midColor: Qt.rgba(1, 1, 1, 0.08)
                specular: false

                property var phrases: [
                    "Plan today's tasks",
                    "Find a saved note",
                    "Open any file",
                    "Message a friend"
                ]
                property int phraseIndex: 0
                property int shown: 0
                property bool deleting: false
                property int hold: 0

                Timer {
                    interval: searchPill.deleting ? 26 : 62
                    running: page.visible
                    repeat: true

                    onTriggered: {
                        const full = searchPill.phrases[searchPill.phraseIndex]

                        if (!searchPill.deleting) {
                            if (searchPill.shown < full.length) {
                                searchPill.shown++
                            } else if (++searchPill.hold > 26) {
                                searchPill.hold = 0
                                searchPill.deleting = true
                            }
                        } else {
                            if (searchPill.shown > 0) {
                                searchPill.shown--
                            } else {
                                searchPill.deleting = false
                                searchPill.phraseIndex =
                                    (searchPill.phraseIndex + 1) % searchPill.phrases.length
                            }
                        }
                    }
                }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 16
                    spacing: 12

                    GlassText {
                        text: "⌕"
                        font.pixelSize: 26
                        color: Theme.textSecondary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    GlassText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: searchPill.phrases[searchPill.phraseIndex]
                                  .substring(0, searchPill.shown)
                        color: Theme.textPrimary
                        font.pixelSize: 14
                    }

                    Rectangle {
                        width: 2; height: 18; radius: 1
                        color: Theme.sky
                        anchors.verticalCenter: parent.verticalCenter

                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            NumberAnimation { to: 0.1; duration: 500 }
                            NumberAnimation { to: 1.0; duration: 500 }
                        }
                    }
                }
            }
        }

        // ---- Floating chips, each at its own depth ----
        FloatChip {
            label: "Tasks"; dot: Theme.sky
            floatMs: 3000
            x: art.width * 0.70 + page.px * 54
            y: art.height * 0.17 + page.py * 36
        }

        FloatChip {
            label: "Messages"; dot: Theme.mint
            floatMs: 3600
            x: art.width * 0.05 + page.px * 40
            y: art.height * 0.24 + page.py * 28
        }

        FloatChip {
            label: "Notes"; dot: Theme.violet
            floatMs: 3300
            x: art.width * 0.08 + page.px * 62
            y: art.height * 0.80 + page.py * 40
        }

        FloatChip {
            label: "Files"; dot: Theme.pink
            floatMs: 3900
            x: art.width * 0.66 + page.px * 70
            y: art.height * 0.78 + page.py * 44
        }
    }

    // ========================================================
    // RIGHT SIDE - WELCOME CONTENT
    // ========================================================

    Column {
        id: welcomeContent

        x: page.width * 0.55
        width: page.width * 0.37
        anchors.verticalCenter: parent.verticalCenter

        spacing: 22

        Reveal {
            width: parent.width
            delay: 80

            Row {
                spacing: 14

                Image {
                    width: 46
                    height: 50
                    source: "../assets/boogle-mark.svg"
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                GlassText {
                    text: "Boogle"
                    font.pixelSize: 30
                    font.weight: Font.DemiBold
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Reveal {
            width: parent.width
            delay: 160

            GlassText {
                width: parent.width
                text: "Welcome to Boogle"
                font.pixelSize: Math.min(54, Math.max(38, page.width * 0.041))
                font.weight: Font.Bold
                font.letterSpacing: -1
                wrapMode: Text.WordWrap
                lineHeight: 1.05
            }
        }

        Reveal {
            width: parent.width
            delay: 240

            GlassText {
                width: parent.width
                text: "A modern, fast, and secure desktop experience for your daily needs."
                color: Theme.textSecondary
                font.pixelSize: 18
                wrapMode: Text.WordWrap
                lineHeight: 1.35
            }
        }

        Reveal {
            width: parent.width
            delay: 340

            GlassButton {
                variant: "primary"
                text: "Get Started  →"
                width: 264
                height: 58
                pixelSize: 17
                onClicked: page.getStarted()
            }
        }

        Reveal {
            width: parent.width
            delay: 420

            GlassText {
                width: parent.width
                text: "Sign in is protected with an email verification code."
                color: Theme.textTertiary
                font.pixelSize: 12
            }
        }
    }
}
