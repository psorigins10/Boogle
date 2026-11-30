import QtQuick
import "."

// Text link with an underline that draws in on hover.
Item {
    id: root

    property alias text: label.text
    property color linkColor: Theme.sky
    property color hoverColor: "#FFFFFF"
    property int pixelSize: 13
    property int weight: Font.DemiBold
    property alias horizontalAlignment: label.horizontalAlignment

    signal clicked()

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight + 4

    opacity: enabled ? 1 : 0.5

    GlassText {
        id: label
        width: root.width > 0 ? root.width : implicitWidth
        color: area.containsMouse ? root.hoverColor : root.linkColor
        font.pixelSize: root.pixelSize
        font.weight: root.weight
        Behavior on color { ColorAnimation { duration: Theme.fast } }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        x: label.horizontalAlignment === Text.AlignHCenter ? (root.width - width) / 2 : 0
        height: 1
        radius: 0.5
        color: root.hoverColor
        opacity: 0.7
        width: area.containsMouse ? Math.min(label.implicitWidth, root.width) : 0
        Behavior on width { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
