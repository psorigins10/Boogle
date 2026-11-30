import QtQuick
import QtQuick.Controls.Basic
import "."

// Label + glass text field. Drop-in replacement for the old CustomTextField.
Item {
    id: root

    property string label: ""
    property string placeholder: "Enter text"
    property alias text: textInput.text

    property bool passwordField: false
    property bool emailField: false
    property int fieldHeight: 52
    property bool showPassword: false
    property bool invalid: false

    property alias inputField: textInput
    readonly property bool focused: textInput.activeFocus

    signal accepted()

    implicitWidth: 320
    implicitHeight: (fieldLabel.visible ? fieldLabel.implicitHeight + 8 : 0) + fieldHeight

    // Call when validation fails: the field shakes and glows red until edited.
    function shake() {
        invalid = true
        shakeAnim.restart()
    }

    GlassText {
        id: fieldLabel
        visible: root.label.length > 0
        text: root.label
        color: Theme.textSecondary
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Item {
        id: box

        anchors.top: fieldLabel.visible ? fieldLabel.bottom : parent.top
        anchors.topMargin: fieldLabel.visible ? 8 : 0
        width: parent.width
        height: root.fieldHeight

        transform: Translate { id: shiftT }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: shiftT; property: "x"; to: -9; duration: 55 }
            NumberAnimation { target: shiftT; property: "x"; to: 8; duration: 70 }
            NumberAnimation { target: shiftT; property: "x"; to: -5; duration: 60 }
            NumberAnimation { target: shiftT; property: "x"; to: 3; duration: 50 }
            NumberAnimation { target: shiftT; property: "x"; to: 0; duration: 50 }
        }

        GlassSurface {
            anchors.fill: parent
            radius: Theme.radiusMedium - 2
            topColor: Qt.rgba(0, 0, 0, 0.20)
            midColor: Qt.rgba(1, 1, 1, textInput.activeFocus ? 0.10 : 0.05)
            bottomColor: Qt.rgba(1, 1, 1, 0.04)
            ringStrength: 0.9
            specular: false
            focusAmount: (root.invalid || textInput.activeFocus) ? 1 : 0
            focusColor: root.invalid ? Theme.danger : Theme.blue
        }

        TextInput {
            id: textInput

            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: root.passwordField ? toggle.left : parent.right
            anchors.rightMargin: root.passwordField ? 8 : 18
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height - 4

            verticalAlignment: TextInput.AlignVCenter
            clip: true
            enabled: root.enabled

            color: Theme.textPrimary
            selectionColor: Theme.blue
            selectedTextColor: "#FFFFFF"
            font.family: Theme.fontFamily
            font.pixelSize: 15

            echoMode: root.passwordField && !root.showPassword
                      ? TextInput.Password : TextInput.Normal
            inputMethodHints: root.emailField
                              ? (Qt.ImhEmailCharactersOnly | Qt.ImhNoAutoUppercase)
                              : Qt.ImhNone
            activeFocusOnTab: true

            onTextEdited: root.invalid = false
            onAccepted: root.accepted()
        }

        GlassText {
            anchors.left: textInput.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.placeholder
            color: Theme.textTertiary
            font.pixelSize: 15
            elide: Text.ElideRight
            width: textInput.width

            opacity: textInput.text.length === 0 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }

        // Show / hide password
        Item {
            id: toggle
            visible: root.passwordField
            width: 52
            height: 32
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                anchors.fill: parent
                radius: 16
                color: Qt.rgba(1, 1, 1, toggleArea.containsMouse ? 0.14 : 0.06)
                Behavior on color { ColorAnimation { duration: Theme.fast } }
            }
            GlassText {
                anchors.centerIn: parent
                text: root.showPassword ? "Hide" : "Show"
                color: Theme.textSecondary
                font.pixelSize: 12
                font.weight: Font.Medium
            }
            MouseArea {
                id: toggleArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.showPassword = !root.showPassword
            }
        }
    }
}
