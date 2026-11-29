import QtQuick
import QtQuick.Controls
import "../components/glass"

Item {
    id: page
    signal getStarted()

    AuroraBackground {
        id: aurora
        anchors.fill: parent
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: Math.max(42, page.width * 0.07)
        anchors.rightMargin: Math.max(42, page.width * 0.07)
        anchors.topMargin: 28
        anchors.bottomMargin: 28
        spacing: 36

        Item {
            width: parent.width * 0.49
            height: parent.height

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * 0.92
                spacing: 24

                Row {
                    spacing: 14
                    Image {
                        width: 58
                        height: 58
                        source: "../assets/boogle-mark.svg"
                        fillMode: Image.PreserveAspectFit
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            text: "BOOGLE"
                            color: "#F6F7FF"
                            font.pixelSize: 17
                            font.bold: true
                        }
                        Text {
                            text: "YOUR PERSONAL SPACE"
                            color: "#8D9AB9"
                            font.pixelSize: 9
                            font.bold: true
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: "Make room for\nwhat matters."
                    color: "#FFFFFF"
                    font.pixelSize: Math.min(52, page.width * 0.043)
                    font.weight: Font.DemiBold
                    lineHeight: 1.06
                }

                Text {
                    width: parent.width * 0.85
                    text: "A calmer home for your work, notes, tasks and the little things you want to keep close."
                    color: "#AAB6D1"
                    font.pixelSize: 15
                    lineHeight: 1.5
                    wrapMode: Text.WordWrap
                }

                Row {
                    spacing: 10
                    Repeater {
                        model: ["FOCUS", "ORGANIZE", "FLOW"]
                        delegate: Rectangle {
                            width: label.implicitWidth + 24
                            height: 30
                            radius: 15
                            color: "#FFFFFF10"
                            border.color: "#FFFFFF20"
                            Text {
                                id: label
                                anchors.centerIn: parent
                                text: modelData
                                color: "#C7D0EA"
                                font.pixelSize: 9
                                font.bold: true
                            }
                        }
                    }
                }
            }
        }

        GlassPanel {
            id: welcomeCard
            backdrop: aurora
            width: parent.width * 0.43
            height: parent.height * 0.78
            anchors.verticalCenter: parent.verticalCenter
            radius: 30
            tint: "#101B35"
            blurAmount: 28
            shadowOpacity: 0.28

            Column {
                anchors.fill: parent
                anchors.margins: 34
                spacing: 20

                Rectangle {
                    width: 58
                    height: 58
                    radius: 18
                    color: "#8B5CF626"
                    border.color: "#B9A6FF55"
                    Text {
                        anchors.centerIn: parent
                        text: "✦"
                        color: "#C9B8FF"
                        font.pixelSize: 28
                    }
                }

                Text {
                    width: parent.width
                    text: "Welcome to Boogle"
                    color: "#FFFFFF"
                    font.pixelSize: 28
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                }

                Text {
                    width: parent.width
                    text: "Your next chapter starts here."
                    color: "#AAB6D1"
                    font.pixelSize: 14
                }

                Item { width: 1; height: 8 }

                GlassButton {
                    width: parent.width
                    height: 54
                    text: "Get Started  →"
                    accent: "#8B5CF6"
                    onClicked: page.getStarted()
                }

                Text {
                    width: parent.width
                    text: "A thoughtful space, designed around you."
                    color: "#7786A8"
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
