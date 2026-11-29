import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components/glass"

Item {
    id: root
    signal logoutRequested()
    property string userEmail: ""
    property string currentSection: "Home"
    property date today: new Date()

    readonly property int currentYear: today.getFullYear()
    readonly property int daysInYear: (new Date(currentYear, 1, 29).getMonth() === 1) ? 366 : 365
    readonly property int dayOfYear: Math.floor((Date.UTC(today.getFullYear(), today.getMonth(), today.getDate()) - Date.UTC(today.getFullYear(), 0, 1)) / 86400000) + 1
    readonly property int daysRemaining: daysInYear - dayOfYear
    readonly property real yearProgress: dayOfYear / daysInYear * 100
    readonly property string formattedDate: Qt.formatDate(today, "dddd, d MMMM yyyy")
    readonly property var navigationItems: [
        { name: "Home", symbol: "⌂" },
        { name: "File Manager", symbol: "▤" },
        { name: "Notes", symbol: "▧" },
        { name: "Tasks", symbol: "✓" },
        { name: "Online Messages", symbol: "✉" },
        { name: "Yearbook", symbol: "▦" },
        { name: "Settings", symbol: "⚙" }
    ]

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.today = new Date()
    }

    AuroraBackground { id: aurora; anchors.fill: parent }

    GlassPanel {
        id: sidebar
        backdrop: aurora
        x: 14
        y: 14
        width: 232
        height: parent.height - 28
        radius: 24
        tint: "#0D172D"
        blurAmount: 24

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 13

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle {
                    Layout.preferredWidth: 36
                    Layout.preferredHeight: 36
                    radius: 12
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#38BDF8" }
                        GradientStop { position: 1; color: "#8B5CF6" }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "B"
                        color: "white"
                        font.pixelSize: 22
                        font.bold: true
                    }
                }
                Column {
                    Layout.fillWidth: true
                    spacing: 1
                    Text { text: "Boogle"; color: "#FFFFFF"; font.pixelSize: 18; font.bold: true }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#FFFFFF18"; Layout.topMargin: 5; Layout.bottomMargin: 3 }

            Text {
                text: "WORKSPACE"
                color: "#7485A8"
                font.pixelSize: 9
                font.bold: true
                Layout.leftMargin: 5
            }

            Repeater {
                model: root.navigationItems
                delegate: Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 12
                    color: root.currentSection === modelData.name ? "#8170E52A" : "transparent"
                    border.width: root.currentSection === modelData.name ? 1 : 0
                    border.color: "#A99BFF55"
                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        spacing: 12
                        Text {
                            width: 20
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.symbol
                            color: root.currentSection === modelData.name ? "#C7BBFF" : "#8192B3"
                            font.pixelSize: 17
                            horizontalAlignment: Text.AlignHCenter
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name
                            color: root.currentSection === modelData.name ? "#FFFFFF" : "#AAB6D1"
                            font.pixelSize: 11
                            font.weight: root.currentSection === modelData.name ? Font.DemiBold : Font.Normal
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.currentSection = modelData.name
                    }
                    Behavior on color { ColorAnimation { duration: 140 } }
                }
            }

            Item { Layout.fillHeight: true }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#FFFFFF18" }

            RowLayout {
                Layout.fillWidth: true
                spacing: 9
                Rectangle {
                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34
                    radius: 17
                    color: "#7C6CE52A"
                    border.color: "#A99BFF55"
                    Text {
                        anchors.centerIn: parent
                        text: root.userEmail.length > 0 ? root.userEmail.charAt(0).toUpperCase() : "U"
                        color: "#D8D0FF"
                        font.bold: true
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text { text: "Your account"; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                    Text {
                        Layout.fillWidth: true
                        text: root.userEmail
                        color: "#8192B3"
                        font.pixelSize: 9
                        elide: Text.ElideMiddle
                    }
                }
            }

            GlassButton {
                Layout.fillWidth: true
                height: 36
                text: "↪  Sign out"
                accent: "#A84D77"
                onClicked: root.logoutRequested()
            }
        }
    }

    Item {
        id: mainArea
        x: 266
        y: 16
        width: parent.width - x - 20
        height: parent.height - 32

        ScrollView {
            id: scroll
            anchors.fill: parent
            clip: true
            ScrollBar.vertical.policy: ScrollBar.AsNeeded

            Column {
                width: scroll.availableWidth
                spacing: 20

                Row {
                    width: parent.width
                    spacing: 14
                    Column {
                        width: parent.width - 170
                        spacing: 5
                        Text {
                            text: root.currentSection === "Home" ? "Welcome to Boogle" : root.currentSection
                            color: "#FFFFFF"
                            font.pixelSize: 27
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: root.currentSection === "Home"
                                ? "Your space. Your plans. Your progress."
                                : "Your Boogle " + root.currentSection.toLowerCase() + " workspace."
                            color: "#91A2BF"
                            font.pixelSize: 11
                        }
                    }
                    GlassPanel {
                        backdrop: aurora
                        width: 150
                        height: 42
                        radius: 14
                        tint: "#14213A"
                        blurAmount: 18
                        Text {
                            anchors.centerIn: parent
                            text: Qt.formatDate(root.today, "d MMM yyyy")
                            color: "#D5DDF1"
                            font.pixelSize: 11
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: 16
                    visible: root.currentSection === "Home"

                    GlassPanel {
                        backdrop: aurora
                        width: parent.width
                        height: 184
                        radius: 22
                        tint: "#242454"
                        blurAmount: 24

                        Rectangle {
                            width: 220
                            height: 220
                            radius: 110
                            x: parent.width - 110
                            y: -105
                            color: "#8B7CFF"
                            opacity: 0.10
                        }

                        Column {
                            anchors.fill: parent
                            anchors.margins: 22
                            spacing: 10
                            Text {
                                text: "YOUR YEAR, YOUR JOURNEY"
                                color: "#C0B8FF"
                                font.pixelSize: 9
                                font.bold: true
                            }
                            Row {
                                width: parent.width
                                spacing: 20
                                Column {
                                    width: parent.width - 125
                                    spacing: 3
                                    Text { text: root.currentYear.toString(); color: "#FFFFFF"; font.pixelSize: 32; font.bold: true }
                                    Text { text: root.daysRemaining + " days remaining"; color: "#D2DDF5"; font.pixelSize: 12 }
                                }
                                Text {
                                    text: root.yearProgress.toFixed(1) + "%"
                                    color: "#FFFFFF"
                                    font.pixelSize: 27
                                    font.bold: true
                                }
                            }
                            Rectangle {
                                width: parent.width
                                height: 9
                                radius: 5
                                color: "#FFFFFF20"
                                clip: true
                                Rectangle {
                                    width: parent.width * root.yearProgress / 100
                                    height: parent.height
                                    radius: 5
                                    gradient: Gradient {
                                        GradientStop { position: 0; color: "#77D8FF" }
                                        GradientStop { position: 1; color: "#B6A4FF" }
                                    }
                                }
                            }
                            Text { text: "Day " + root.dayOfYear + " of " + root.daysInYear; color: "#D2DDF5"; font.pixelSize: 10 }
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: 12
                        Repeater {
                            model: [
                                { title: "Today's tasks", detail: "Plan your day", symbol: "✓" },
                                { title: "Notes", detail: "Capture a thought", symbol: "▧" },
                                { title: "Messages", detail: "Your conversations", symbol: "✉" }
                            ]
                            delegate: GlassPanel {
                                backdrop: aurora
                                width: (parent.width - 24) / 3
                                height: 122
                                radius: 18
                                tint: "#111D35"
                                blurAmount: 20
                                Column {
                                    anchors.fill: parent
                                    anchors.margins: 15
                                    spacing: 7
                                    Text { text: modelData.symbol; color: "#A99BFF"; font.pixelSize: 20 }
                                    Text { text: modelData.title; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true }
                                    Text { text: modelData.detail; color: "#91A2BF"; font.pixelSize: 10 }
                                }
                            }
                        }
                    }

                    GlassPanel {
                        backdrop: aurora
                        width: parent.width
                        height: 126
                        radius: 18
                        tint: "#111D35"
                        blurAmount: 20
                        Column {
                            anchors.fill: parent
                            anchors.margins: 18
                            spacing: 8
                            Text { text: "Make today count."; color: "#FFFFFF"; font.pixelSize: 17; font.bold: true }
                            Text {
                                width: parent.width
                                text: "Your daily tasks, progress check-ins and end-of-day snapshots will live here."
                                color: "#91A2BF"
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                            }
                            Text {
                                text: "Open Tasks  →"
                                color: "#B7A7FF"
                                font.pixelSize: 11
                                font.bold: true
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.currentSection = "Tasks"
                                }
                            }
                        }
                    }
                }

                GlassPanel {
                    backdrop: aurora
                    width: parent.width
                    height: 230
                    radius: 20
                    tint: "#111D35"
                    blurAmount: 20
                    visible: root.currentSection !== "Home"

                    Column {
                        anchors.centerIn: parent
                        width: parent.width - 48
                        spacing: 12
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.currentSection === "Yearbook" ? "▦" : "✦"
                            color: "#A99BFF"
                            font.pixelSize: 38
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.currentSection
                            color: "#FFFFFF"
                            font.pixelSize: 20
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            text: "This section is ready for development. We'll build its features and connect them to your Boogle account next."
                            color: "#91A2BF"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Back to Home"
                            color: "#B7A7FF"
                            font.pixelSize: 12
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.currentSection = "Home"
                            }
                        }
                    }
                }
            }
        }
    }
}
