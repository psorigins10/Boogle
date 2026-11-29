import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic

TextField {
    id: control

    property string label: ""
    property bool passwordField: false
    property bool emailField: false

    implicitHeight: 76
    echoMode: passwordField ? TextInput.Password : TextInput.Normal
    inputMethodHints: emailField
        ? Qt.ImhEmailCharactersOnly
        : passwordField
            ? Qt.ImhSensitiveData
            : Qt.ImhNone

    color: "#F4F7FF"
    placeholderTextColor: "#7183A8"
    font.pixelSize: 14
    selectByMouse: true
    leftPadding: 15
    rightPadding: 15
    topPadding: 30
    bottomPadding: 10

    background: Rectangle {
        radius: 14
        color: control.activeFocus ? "#1A2440" : "#111A2F"
        border.width: control.activeFocus ? 1.5 : 1
        border.color: control.activeFocus ? "#8B7CFF" : "#2A3857"

        Behavior on color {
            ColorAnimation { duration: 140 }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 15
            anchors.top: parent.top
            anchors.topMargin: 10
            text: control.label
            color: control.activeFocus ? "#B9B0FF" : "#8495B8"
            font.pixelSize: 10
            font.weight: Font.DemiBold
        }
    }
}
