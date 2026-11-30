import QtQuick
import "."

// Six glass cells driven by one hidden TextInput (paste works).
Item {
    id: root

    property int length: 6
    property alias text: input.text
    property alias inputItem: input
    property bool invalid: false

    signal completed(string code)

    implicitWidth: 360
    implicitHeight: 58

    function clear() { input.text = "" }
    function focusInput() { input.forceActiveFocus() }
    function shake() {
        invalid = true
        shakeAnim.restart()
    }

    transform: Translate { id: shiftT }
    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: shiftT; property: "x"; to: -9; duration: 55 }
        NumberAnimation { target: shiftT; property: "x"; to: 8; duration: 70 }
        NumberAnimation { target: shiftT; property: "x"; to: -5; duration: 60 }
        NumberAnimation { target: shiftT; property: "x"; to: 3; duration: 50 }
        NumberAnimation { target: shiftT; property: "x"; to: 0; duration: 50 }
    }

    Row {
        anchors.fill: parent
        spacing: 10

        Repeater {
            model: root.length

            delegate: Item {
                id: cell
                required property int index

                readonly property bool active: input.activeFocus
                                               && index === Math.min(input.text.length, root.length - 1)
                readonly property bool filled: index < input.text.length

                width: (root.width - (root.length - 1) * 10) / root.length
                height: root.height

                GlassSurface {
                    anchors.fill: parent
                    radius: 14
                    topColor: Qt.rgba(0, 0, 0, 0.18)
                    midColor: Qt.rgba(1, 1, 1, cell.filled ? 0.12 : 0.05)
                    bottomColor: Qt.rgba(1, 1, 1, 0.04)
                    specular: false
                    focusAmount: (root.invalid || cell.active) ? 1 : 0
                    focusColor: root.invalid ? Theme.danger : Theme.blue
                }

                GlassText {
                    anchors.centerIn: parent
                    text: input.text.charAt(cell.index)
                    font.pixelSize: 24
                    font.weight: Font.DemiBold

                    opacity: cell.filled ? 1 : 0
                    scale: cell.filled ? 1 : 0.35
                    Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                    Behavior on scale {
                        SpringAnimation { spring: 4.5; damping: 0.3; epsilon: 0.001 }
                    }
                }

                // Blinking caret in the active empty cell
                Rectangle {
                    anchors.centerIn: parent
                    width: 2
                    height: 24
                    radius: 1
                    color: Theme.sky
                    visible: cell.active && !cell.filled

                    SequentialAnimation on opacity {
                        running: cell.active && !cell.filled
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.1; duration: 520 }
                        NumberAnimation { to: 1.0; duration: 520 }
                    }
                }
            }
        }
    }

    TextInput {
        id: input
        anchors.fill: parent
        opacity: 0
        maximumLength: root.length
        inputMethodHints: Qt.ImhDigitsOnly
        enabled: root.enabled
        activeFocusOnTab: true
        validator: RegularExpressionValidator { regularExpression: /[0-9]*/ }

        onTextEdited: root.invalid = false
        onTextChanged: {
            if (text.length === root.length) root.completed(text)
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: Qt.IBeamCursor
        onClicked: input.forceActiveFocus()
    }
}
