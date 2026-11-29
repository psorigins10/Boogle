import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components/glass"

Item {
    id: root
    property var accounts: []
    signal backRequested()
    signal refreshRequested()
    signal removeAccountRequested(string accountId)

    AuroraBackground { id: aurora; anchors.fill: parent }

    Column {
        anchors.fill: parent
        anchors.margins: 28
        spacing: 16

        Row {
            width: parent.width
            spacing: 14

            Rectangle {
                width: 48; height: 48
                radius: 15
                gradient: Gradient {
                    GradientStop { position: 0; color: "#38BDF8" }
                    GradientStop { position: 1; color: "#8B5CF6" }
                }
                Text {
                    anchors.centerIn: parent
                    text: "⌘"
                    color: "#FFFFFF"
                    font.pixelSize: 24
                    font.bold: true
                }
            }

            Column {
                width: parent.width - 230
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Text { text: "Saved Accounts"; color: "#FFFFFF"; font.pixelSize: 25; font.weight: Font.DemiBold }
                Text { text: "Accounts stored on this computer"; color: "#91A2BF"; font.pixelSize: 11 }
            }

            GlassButton {
                width: 82; height: 40
                text: "Refresh"
                accent: "#526DAA"
                onClicked: root.refreshRequested()
            }
            GlassButton {
                width: 70; height: 40
                text: "Back"
                accent: "#394763"
                onClicked: root.backRequested()
            }
        }

        GlassPanel {
            backdrop: aurora
            width: parent.width
            height: 74
            radius: 16
            tint: "#111D35"
            blurAmount: 20
            Row {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12
                Text {
                    text: "ⓘ"
                    color: "#B7A7FF"
                    font.pixelSize: 22
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    width: parent.width - 40
                    anchors.verticalCenter: parent.verticalCenter
                    text: "These accounts are saved in your computer's secure storage. This list does not verify whether their tokens are valid."
                    color: "#AAB6D1"
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                }
            }
        }

        Row {
            width: parent.width
            Text {
                text: "LOCAL ACCOUNTS"
                color: "#7485A8"
                font.pixelSize: 9
                font.bold: true
            }
            Item { width: parent.width - countLabel.width - 100; height: 1 }
            Text {
                id: countLabel
                text: root.accounts.length + " saved"
                color: "#C0B8FF"
                font.pixelSize: 11
                font.bold: true
            }
        }

        ListView {
            id: accountList
            width: parent.width
            height: parent.height - 165
            clip: true
            spacing: 10
            model: root.accounts

            delegate: GlassPanel {
                required property var modelData
                backdrop: aurora
                width: accountList.width
                height: 82
                radius: 17
                tint: "#111D35"
                blurAmount: 20

                Row {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Rectangle {
                        width: 44; height: 44
                        radius: 14
                        color: "#7C6CE526"
                        border.color: "#A99BFF44"
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            anchors.centerIn: parent
                            text: "●"
                            color: "#B7A7FF"
                            font.pixelSize: 19
                        }
                    }

                    Column {
                        width: parent.width - 150
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5
                        Text {
                            width: parent.width
                            text: modelData.email
                            color: "#FFFFFF"
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text { text: "Saved on this device"; color: "#8192B3"; font.pixelSize: 10 }
                    }

                    GlassButton {
                        width: 82; height: 36
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Remove"
                        accent: "#A84D77"
                        onClicked: root.removeAccountRequested(modelData.account_id)
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: 9
                visible: root.accounts.length === 0
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "◇"
                    color: "#64759B"
                    font.pixelSize: 38
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "No saved accounts"
                    color: "#DCE5F5"
                    font.pixelSize: 15
                    font.bold: true
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Accounts saved with Remember Me will appear here."
                    color: "#8192B3"
                    font.pixelSize: 11
                }
            }
        }
    }
}
