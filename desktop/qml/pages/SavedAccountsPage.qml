import QtQuick
import QtQuick.Controls.Basic

import "../components/glass"

Item {
    id: root

    // The Python backend will provide this list.
    // Each account: { account_id: string, email: string }
    property var accounts: []

    // Never crash the page if the backend hands us undefined / null.
    readonly property var safeAccounts: accounts ? accounts : []

    signal backRequested()
    signal refreshRequested()
    signal removeAccountRequested(string accountId)

    Column {
        anchors.fill: parent
        anchors.leftMargin: 48
        anchors.rightMargin: 48
        anchors.topMargin: 12
        anchors.bottomMargin: 36
        spacing: 20

        // ====================================================
        // HEADER
        // ====================================================

        Reveal {
            width: parent.width
            delay: 0

            Item {
                width: parent.width
                height: 56

                Item {
                    id: headerIcon
                    width: 52
                    height: 52
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: 18
                        opacity: 0.55
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Theme.sky }
                            GradientStop { position: 1.0; color: Theme.violet }
                        }
                    }
                    GlassSurface {
                        anchors.fill: parent
                        radius: 18
                        topColor: Qt.rgba(1, 1, 1, 0.30)
                        midColor: Qt.rgba(1, 1, 1, 0.04)
                        bottomColor: Qt.rgba(1, 1, 1, 0.03)
                    }
                    GlassText {
                        anchors.centerIn: parent
                        text: "⌘"
                        font.pixelSize: 24
                        font.weight: Font.Bold
                    }
                }

                Column {
                    anchors.left: headerIcon.right
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    GlassText {
                        text: "Saved Accounts"
                        font.pixelSize: 26
                        font.weight: Font.Bold
                        font.letterSpacing: -0.5
                    }

                    GlassText {
                        text: "Accounts stored on this computer"
                        color: Theme.textSecondary
                        font.pixelSize: 13
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12

                    GlassButton {
                        text: "Refresh"
                        height: 42
                        pixelSize: 13
                        onClicked: root.refreshRequested()
                    }

                    GlassButton {
                        text: "Back"
                        height: 42
                        pixelSize: 13
                        variant: "ghost"
                        onClicked: root.backRequested()
                    }
                }
            }
        }

        // ====================================================
        // INFO CARD
        // ====================================================

        Reveal {
            width: parent.width
            delay: 80

            GlassPanel {
                width: parent.width
                height: 76
                radius: Theme.radiusLarge
                frosted: false
                shadowOpacity: 0.20

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 22
                    anchors.rightMargin: 22
                    spacing: 16

                    GlassText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "ⓘ"
                        color: Theme.sky
                        font.pixelSize: 24
                    }

                    GlassText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 60
                        text: "These accounts are saved in your computer's secure storage. "
                              + "This list does not verify whether their tokens are valid."
                        color: Theme.textSecondary
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        // ====================================================
        // COUNT
        // ====================================================

        Reveal {
            width: parent.width
            delay: 140

            Item {
                width: parent.width
                height: 20

                GlassText {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Local accounts"
                    color: Theme.textSecondary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                GlassText {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.safeAccounts.length + " saved"
                    color: Theme.sky
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }
            }
        }

        // ====================================================
        // ACCOUNT LIST
        // ====================================================

        ListView {
            id: accountList

            width: parent.width
            height: parent.height - y

            clip: true
            spacing: 12
            model: root.safeAccounts

            // Rows glide in one after another, and close the gap smoothly
            // when one is removed.
            populate: Transition {
                SequentialAnimation {
                    PropertyAction { property: "opacity"; value: 0 }
                    PauseAnimation { duration: 200 + ViewTransition.index * 70 }
                    ParallelAnimation {
                        NumberAnimation { property: "opacity"; to: 1; duration: Theme.slow
                            easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
                        NumberAnimation { property: "y"; from: ViewTransition.destination.y + 24
                            duration: Theme.slow
                            easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
                    }
                }
            }
            add: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.slow }
                    NumberAnimation { property: "scale"; from: 0.92; to: 1; duration: Theme.slow
                        easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
                }
            }
            remove: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; to: 0; duration: Theme.normal }
                    NumberAnimation { property: "scale"; to: 0.92; duration: Theme.normal }
                }
            }
            displaced: Transition {
                NumberAnimation { property: "y"; duration: Theme.slow
                    easing.type: Easing.BezierCurve; easing.bezierCurve: Theme.curve }
            }

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
                contentItem: Rectangle {
                    implicitWidth: 6
                    radius: 3
                    color: Qt.rgba(1, 1, 1, parent.pressed ? 0.45 : 0.24)
                }
                background: Item {}
            }

            delegate: Item {
                id: row

                required property var modelData

                width: accountList.width
                height: 88

                GlassPanel {
                    anchors.fill: parent
                    anchors.leftMargin: 2
                    anchors.rightMargin: 2
                    radius: Theme.radiusLarge
                    frosted: false
                    interactive: true
                    shadowOpacity: 0.20

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        spacing: 16

                        // Account avatar
                        Item {
                            width: 48
                            height: 48
                            anchors.verticalCenter: parent.verticalCenter

                            Rectangle {
                                anchors.fill: parent
                                radius: 24
                                opacity: 0.45
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: Theme.sky }
                                    GradientStop { position: 1.0; color: Theme.violet }
                                }
                            }
                            GlassSurface {
                                anchors.fill: parent
                                radius: 24
                                topColor: Qt.rgba(1, 1, 1, 0.28)
                                midColor: Qt.rgba(1, 1, 1, 0.04)
                                bottomColor: Qt.rgba(1, 1, 1, 0.03)
                                specular: false
                            }
                            GlassText {
                                anchors.centerIn: parent
                                text: row.modelData.email
                                      ? row.modelData.email.charAt(0).toUpperCase() : "?"
                                font.pixelSize: 18
                                font.weight: Font.Bold
                            }
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 48 - 110 - 32
                            spacing: 4

                            GlassText {
                                width: parent.width
                                text: row.modelData.email
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }

                            GlassText {
                                text: "Saved on this device"
                                color: Theme.textTertiary
                                font.pixelSize: 12
                            }
                        }

                        GlassButton {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 110
                            height: 40
                            text: "Remove"
                            variant: "danger"
                            pixelSize: 13
                            onClicked: root.removeAccountRequested(row.modelData.account_id)
                        }
                    }
                }
            }

            // ------------------------------------------------
            // EMPTY STATE
            // ------------------------------------------------

            Column {
                anchors.centerIn: parent
                spacing: 12

                opacity: root.safeAccounts.length === 0 ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: Theme.slow } }

                GlassText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "◇"
                    color: Theme.textTertiary
                    font.pixelSize: 44
                }

                GlassText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "No saved accounts"
                    font.pixelSize: 18
                    font.weight: Font.Bold
                }

                GlassText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Accounts saved with Remember Me will appear here."
                    color: Theme.textSecondary
                    font.pixelSize: 13
                }
            }
        }
    }
}
