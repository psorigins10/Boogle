import QtQuick
import "."

// Inline message (error / hint) that grows and fades in smoothly.
// Set `width`; the height animates between 0 and the text height.
Item {
    id: root

    property string text: ""
    property color color: Theme.danger
    property int pixelSize: 12
    property int horizontalAlignment: Text.AlignLeft

    height: root.text.length > 0 ? label.implicitHeight + 4 : 0
    clip: true

    Behavior on height {
        NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic }
    }

    GlassText {
        id: label
        width: parent.width
        text: root.text
        color: root.color
        font.pixelSize: root.pixelSize
        wrapMode: Text.WordWrap
        horizontalAlignment: root.horizontalAlignment

        opacity: root.text.length > 0 ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.normal } }
    }
}
