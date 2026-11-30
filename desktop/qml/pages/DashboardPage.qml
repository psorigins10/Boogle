import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Shapes

import "../components/glass"

Item {
    id: root

    signal logoutRequested()

    property string userEmail: ""
    property string currentSection: "Home"   // what the user picked
    property string shownSection: "Home"     // what is on screen (swaps mid-fade)

    property date today: new Date()

    readonly property int currentYear: today.getFullYear()
    readonly property int daysInYear:
        (new Date(currentYear, 1, 29).getMonth() === 1) ? 366 : 365

    readonly property int dayOfYear:
        Math.floor((Date.UTC(today.getFullYear(), today.getMonth(),
                            today.getDate()) -
                    Date.UTC(today.getFullYear(), 0, 1)) / 86400000) + 1

    readonly property int daysRemaining: daysInYear - dayOfYear
    readonly property real yearProgress: dayOfYear / daysInYear * 100

    readonly property string greeting: {
        const h = today.getHours()
        if (h < 5)  return "Good night"
        if (h < 12) return "Good morning"
        if (h < 18) return "Good afternoon"
        return "Good evening"
    }

    // Monday = 0 ... Sunday = 6
    readonly property int weekdayIndex: (today.getDay() + 6) % 7

    readonly property var navigationItems: [
        { name: "Home", symbol: "⌂" },
        { name: "File Manager", symbol: "▤" },
        { name: "Notes", symbol: "▧" },
        { name: "Tasks", symbol: "✓" },
        { name: "Online Messages", symbol: "✉" },
        { name: "Yearbook", symbol: "▦" },
        { name: "Settings", symbol: "⚙" }
    ]

    readonly property int navIndex: {
        for (let i = 0; i < navigationItems.length; ++i) {
            if (navigationItems[i].name === currentSection)
                return i
        }
        return 0
    }

    readonly property real navPitch: 46

    Timer {
        interval: 60000
        running: true
        repeat: true

        onTriggered: root.today = new Date()
    }

    // Fade the content out, swap it, and let the new content stagger in.
    onCurrentSectionChanged: swapAnim.restart()

    SequentialAnimation {
        id: swapAnim

        NumberAnimation {
            target: contentArea; property: "opacity"; to: 0
            duration: 120; easing.type: Easing.OutCubic
        }
        ScriptAction { script: root.shownSection = root.currentSection }
        PropertyAction { target: contentArea; property: "opacity"; value: 1 }
    }

    // ========================================================
    // Header shared by every section (inline component)
    // ========================================================

    component SectionHeader: Item {
        id: header

        property string title: ""
        property string subtitle: ""
        property date today: new Date()

        height: 64

        Column {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            GlassText {
                text: header.title
                font.pixelSize: 30
                font.weight: Font.Bold
                font.letterSpacing: -0.5
            }

            GlassText {
                text: header.subtitle
                color: Theme.textSecondary
                font.pixelSize: 13
            }
        }

        GlassPanel {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 160
            height: 44
            radius: 22
            frosted: false
            shadowOpacity: 0.20

            GlassText {
                anchors.centerIn: parent
                text: Qt.formatDate(header.today, "d MMM yyyy")
                color: Theme.textSecondary
                font.pixelSize: 13
                font.weight: Font.Medium
            }
        }
    }

    // ========================================================
    // SIDEBAR
    // ========================================================

    GlassPanel {
        id: sidebar

        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.top: parent.top
        anchors.topMargin: 4
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18

        width: 248
        radius: Theme.radiusXL

        // ---- Brand ----
        Row {
            id: brand
            x: 22
            y: 20
            spacing: 12

            Image {
                width: 34
                height: 38
                source: "../assets/boogle-mark.svg"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                GlassText {
                    text: "Boogle"
                    font.pixelSize: 20
                    font.weight: Font.Bold
                }

                GlassText {
                    text: "Your workspace"
                    color: Theme.textTertiary
                    font.pixelSize: 12
                }
            }
        }

        Rectangle {
            id: brandDivider
            x: 22
            y: 74
            width: parent.width - 44
            height: 1
            color: Qt.rgba(1, 1, 1, 0.10)
        }

        // ---- Navigation with a liquid selection lozenge ----
        Item {
            id: navList

            x: 14
            y: 90
            width: parent.width - 28
            height: root.navigationItems.length * root.navPitch

            // Selection lozenge: springs to the chosen row and stretches
            // slightly while it travels.
            Item {
                id: lozenge

                property real targetY: root.navIndex * root.navPitch
                readonly property real stretch: Math.min(14, Math.abs(targetY - y) * 0.14)

                width: parent.width
                y: targetY
                height: 40 + stretch

                Behavior on y {
                    SpringAnimation { spring: 3.4; damping: 0.28; epsilon: 0.5 }
                }

                transform: Translate { y: -lozenge.stretch / 2 }

                Rectangle {
                    anchors.fill: parent
                    radius: 16
                    opacity: 0.40
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.sky }
                        GradientStop { position: 1.0; color: Theme.violet }
                    }
                }

                GlassSurface {
                    anchors.fill: parent
                    radius: 16
                    topColor: Qt.rgba(1, 1, 1, 0.26)
                    midColor: Qt.rgba(1, 1, 1, 0.06)
                    bottomColor: Qt.rgba(1, 1, 1, 0.03)
                }
            }

            Repeater {
                model: root.navigationItems

                delegate: Item {
                    id: navItem

                    required property var modelData
                    required property int index

                    readonly property bool selected: root.currentSection === modelData.name

                    width: navList.width
                    height: 40
                    y: index * root.navPitch

                    Rectangle {
                        anchors.fill: parent
                        radius: 16
                        color: Qt.rgba(1, 1, 1, navArea.containsMouse && !navItem.selected ? 0.08 : 0)
                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                    }

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        x: 16
                        spacing: 14

                        GlassText {
                            width: 22
                            text: navItem.modelData.symbol
                            font.pixelSize: 18
                            horizontalAlignment: Text.AlignHCenter
                            color: navItem.selected ? "#FFFFFF" : Theme.textSecondary
                            Behavior on color { ColorAnimation { duration: Theme.normal } }
                            scale: navArea.containsMouse ? 1.12 : 1.0
                            Behavior on scale {
                                SpringAnimation { spring: 4; damping: 0.3; epsilon: 0.001 }
                            }
                        }

                        GlassText {
                            text: navItem.modelData.name
                            font.pixelSize: 14
                            font.weight: navItem.selected ? Font.DemiBold : Font.Normal
                            color: navItem.selected ? "#FFFFFF" : Theme.textSecondary
                            Behavior on color { ColorAnimation { duration: Theme.normal } }
                        }
                    }

                    MouseArea {
                        id: navArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.currentSection = navItem.modelData.name
                    }
                }
            }
        }

        // ---- Footer: profile + sign out ----
        Column {
            x: 14
            width: parent.width - 28
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            spacing: 12

            Rectangle {
                x: 8
                width: parent.width - 16
                height: 1
                color: Qt.rgba(1, 1, 1, 0.10)
            }

            Row {
                x: 8
                width: parent.width - 16
                spacing: 12

                Item {
                    width: 40
                    height: 40

                    Rectangle {
                        anchors.fill: parent
                        radius: 20
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Theme.sky }
                            GradientStop { position: 1.0; color: Theme.violet }
                        }
                    }
                    GlassSurface {
                        anchors.fill: parent
                        radius: 20
                        topColor: Qt.rgba(1, 1, 1, 0.28)
                        midColor: Qt.rgba(1, 1, 1, 0.0)
                        bottomColor: Qt.rgba(0, 0, 0, 0.10)
                        specular: false
                    }
                    GlassText {
                        anchors.centerIn: parent
                        text: root.userEmail.length > 0
                              ? root.userEmail.charAt(0).toUpperCase() : "U"
                        font.pixelSize: 16
                        font.weight: Font.Bold
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 52
                    spacing: 2

                    GlassText {
                        text: "Your account"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    GlassText {
                        width: parent.width
                        // The saved-session start-up path does not carry an
                        // email yet, so show a friendly fallback.
                        text: root.userEmail.length > 0 ? root.userEmail : "Signed in"
                        color: Theme.textTertiary
                        font.pixelSize: 11
                        elide: Text.ElideMiddle
                    }
                }
            }

            GlassButton {
                width: parent.width
                height: 42
                variant: "danger"
                text: "Sign out"
                pixelSize: 13
                onClicked: root.logoutRequested()
            }
        }
    }

    // ========================================================
    // MAIN CONTENT
    // ========================================================

    ScrollView {
        id: contentScroll

        anchors.left: sidebar.right
        anchors.leftMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        clip: true
        contentWidth: availableWidth

        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
            contentItem: Rectangle {
                implicitWidth: 6
                radius: 3
                color: Qt.rgba(1, 1, 1, parent.pressed ? 0.45 : 0.24)
            }
            background: Item {}
        }

        Item {
            id: contentArea

            x: 20
            width: Math.max(0, contentScroll.availableWidth - 40)
            implicitHeight: sectionLoader.height + 56

            Loader {
                id: sectionLoader

                y: 8
                width: parent.width
                height: item ? item.height : 0

                sourceComponent: root.shownSection === "Home"
                                 ? homeComponent : placeholderComponent
            }
        }
    }

    // ========================================================
    // HOME
    // ========================================================

    Component {
        id: homeComponent

        Column {
            width: parent ? parent.width : 0
            spacing: 20

            Reveal {
                width: parent.width
                delay: 0

                SectionHeader {
                    width: parent.width
                    title: root.greeting
                    subtitle: "Welcome to Boogle. Your space, your plans, your progress."
                    today: root.today
                }
            }

            // ---------- YEAR PROGRESS ----------
            Reveal {
                width: parent.width
                delay: 90

                GlassPanel {
                    id: hero

                    width: parent.width
                    height: 224
                    radius: Theme.radiusXL
                    tint: Qt.rgba(0.40, 0.45, 1.0, 0.12)

                    // Counts up from 0 once the card has appeared.
                    property real displayProgress: 0
                    Behavior on displayProgress {
                        NumberAnimation { duration: 1500; easing.type: Easing.OutCubic }
                    }
                    Timer {
                        interval: 380
                        running: true
                        onTriggered: hero.displayProgress =
                                     Qt.binding(function() { return root.yearProgress })
                    }

                    // ---- Left: numbers + month strip ----
                    Column {
                        x: 32
                        y: 28
                        width: parent.width - 64 - 190
                        spacing: 6

                        GlassText {
                            text: "Your year, your journey"
                            color: Theme.textSecondary
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }

                        GlassText {
                            text: root.currentYear.toString()
                            font.pixelSize: 54
                            font.weight: Font.Bold
                            font.letterSpacing: -1.5
                        }

                        GlassText {
                            text: root.daysRemaining + " days remaining  ·  Day "
                                  + root.dayOfYear + " of " + root.daysInYear
                            color: Theme.textSecondary
                            font.pixelSize: 13
                        }

                        Item { width: 1; height: 10 }

                        // One capsule per month, filling as the year passes
                        Row {
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: 12

                                delegate: Item {
                                    required property int index

                                    width: (parent.width - 11 * 6) / 12
                                    height: 8

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 4
                                        color: Qt.rgba(1, 1, 1, 0.12)
                                    }

                                    Rectangle {
                                        height: parent.height
                                        radius: 4
                                        width: parent.width * Math.max(0, Math.min(1,
                                                hero.displayProgress / 100 * 12 - index))
                                        gradient: Gradient {
                                            orientation: Gradient.Horizontal
                                            GradientStop { position: 0.0; color: Theme.sky }
                                            GradientStop { position: 1.0; color: Theme.violet }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ---- Right: progress ring ----
                    Item {
                        id: ring

                        width: 156
                        height: 156
                        anchors.right: parent.right
                        anchors.rightMargin: 36
                        anchors.verticalCenter: parent.verticalCenter

                        Shape {
                            anchors.fill: parent
                            layer.enabled: true
                            layer.samples: 4

                            // Track
                            ShapePath {
                                strokeColor: Qt.rgba(1, 1, 1, 0.12)
                                strokeWidth: 12
                                fillColor: "transparent"
                                capStyle: ShapePath.RoundCap
                                PathAngleArc {
                                    centerX: 78; centerY: 78
                                    radiusX: 66; radiusY: 66
                                    startAngle: 0; sweepAngle: 360
                                }
                            }

                            // Soft glow
                            ShapePath {
                                strokeColor: Qt.rgba(0.31, 0.55, 1.0, 0.22)
                                strokeWidth: 22
                                fillColor: "transparent"
                                capStyle: ShapePath.RoundCap
                                PathAngleArc {
                                    centerX: 78; centerY: 78
                                    radiusX: 66; radiusY: 66
                                    startAngle: -90
                                    sweepAngle: 360 * hero.displayProgress / 100
                                }
                            }

                            // Progress
                            ShapePath {
                                strokeColor: Theme.sky
                                strokeWidth: 12
                                fillColor: "transparent"
                                capStyle: ShapePath.RoundCap
                                PathAngleArc {
                                    centerX: 78; centerY: 78
                                    radiusX: 66; radiusY: 66
                                    startAngle: -90
                                    sweepAngle: 360 * hero.displayProgress / 100
                                }
                            }
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 0

                            GlassText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: hero.displayProgress.toFixed(1) + "%"
                                font.pixelSize: 30
                                font.weight: Font.Bold
                                font.letterSpacing: -0.5
                            }

                            GlassText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "of the year"
                                color: Theme.textTertiary
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }

            // ---------- QUICK OVERVIEW ----------
            Grid {
                id: quickGrid

                width: parent.width
                columns: width >= 700 ? 3 : 1
                spacing: 16

                Repeater {
                    model: [
                        { title: "Today's tasks", detail: "Plan your day",
                          symbol: "✓", target: "Tasks" },
                        { title: "Notes", detail: "Capture a thought",
                          symbol: "▧", target: "Notes" },
                        { title: "Messages", detail: "Your conversations",
                          symbol: "✉", target: "Online Messages" }
                    ]

                    delegate: Reveal {
                        id: quickReveal

                        required property var modelData
                        required property int index

                        width: (quickGrid.width - (quickGrid.columns - 1) * quickGrid.spacing)
                               / quickGrid.columns
                        delay: 180 + index * 80

                        GlassPanel {
                            width: parent.width
                            height: 128
                            radius: Theme.radiusLarge
                            frosted: false
                            clickable: true
                            onClicked: root.currentSection = quickReveal.modelData.target

                            Row {
                                anchors.fill: parent
                                anchors.margins: 22
                                spacing: 16

                                Item {
                                    width: 52
                                    height: 52
                                    anchors.verticalCenter: parent.verticalCenter

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 18
                                        opacity: 0.30
                                        gradient: Gradient {
                                            GradientStop { position: 0.0; color: Theme.sky }
                                            GradientStop { position: 1.0; color: Theme.violet }
                                        }
                                    }
                                    GlassSurface {
                                        anchors.fill: parent
                                        radius: 18
                                        topColor: Qt.rgba(1, 1, 1, 0.26)
                                        midColor: Qt.rgba(1, 1, 1, 0.05)
                                        bottomColor: Qt.rgba(1, 1, 1, 0.03)
                                    }
                                    GlassText {
                                        anchors.centerIn: parent
                                        text: quickReveal.modelData.symbol
                                        font.pixelSize: 24
                                    }
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4

                                    GlassText {
                                        text: quickReveal.modelData.title
                                        font.pixelSize: 16
                                        font.weight: Font.DemiBold
                                    }

                                    GlassText {
                                        text: quickReveal.modelData.detail
                                        color: Theme.textSecondary
                                        font.pixelSize: 13
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ---------- DAILY FOCUS ----------
            Reveal {
                width: parent.width
                delay: 440

                GlassPanel {
                    width: parent.width
                    height: 142
                    radius: Theme.radiusLarge
                    frosted: false

                    Column {
                        x: 28
                        y: 26
                        width: parent.width - 56 - 290
                        spacing: 8

                        GlassText {
                            text: "Make today count."
                            font.pixelSize: 20
                            font.weight: Font.Bold
                        }

                        GlassText {
                            width: parent.width
                            text: "Your daily tasks, progress check-ins and end-of-day snapshots will live here."
                            color: Theme.textSecondary
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }

                        GlassLink {
                            text: "Open Tasks  →"
                            onClicked: root.currentSection = "Tasks"
                        }
                    }

                    // This week at a glance
                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 28
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Repeater {
                            model: ["M", "T", "W", "T", "F", "S", "S"]

                            delegate: Column {
                                required property string modelData
                                required property int index

                                readonly property bool isToday: index === root.weekdayIndex
                                readonly property bool isPast: index < root.weekdayIndex

                                spacing: 8

                                Item {
                                    width: 28
                                    height: 28
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 14
                                        opacity: isToday ? 1 : 0
                                        gradient: Gradient {
                                            GradientStop { position: 0.0; color: Theme.sky }
                                            GradientStop { position: 1.0; color: Theme.violet }
                                        }
                                    }
                                    GlassSurface {
                                        anchors.fill: parent
                                        radius: 14
                                        topColor: Qt.rgba(1, 1, 1, isToday ? 0.30 : 0.12)
                                        midColor: Qt.rgba(1, 1, 1, isToday ? 0.0 : (isPast ? 0.10 : 0.04))
                                        bottomColor: Qt.rgba(1, 1, 1, 0.02)
                                        specular: false
                                    }
                                    GlassText {
                                        anchors.centerIn: parent
                                        text: isPast ? "✓" : ""
                                        font.pixelSize: 12
                                        color: Theme.textSecondary
                                    }
                                }

                                GlassText {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: modelData
                                    font.pixelSize: 11
                                    font.weight: isToday ? Font.Bold : Font.Normal
                                    color: isToday ? Theme.textPrimary : Theme.textTertiary
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ========================================================
    // OTHER SECTIONS (placeholder)
    // ========================================================

    Component {
        id: placeholderComponent

        Column {
            width: parent ? parent.width : 0
            spacing: 20

            Reveal {
                width: parent.width
                delay: 0

                SectionHeader {
                    width: parent.width
                    title: root.shownSection
                    subtitle: "Your Boogle " + root.shownSection.toLowerCase() + " workspace."
                    today: root.today
                }
            }

            Reveal {
                width: parent.width
                delay: 100

                GlassPanel {
                    width: parent.width
                    height: 300
                    radius: Theme.radiusXL

                    Column {
                        anchors.centerIn: parent
                        width: parent.width - 80
                        spacing: 14

                        Item {
                            width: 84
                            height: 84
                            anchors.horizontalCenter: parent.horizontalCenter

                            transform: Translate { id: floatShift }

                            SequentialAnimation {
                                running: true
                                loops: Animation.Infinite
                                NumberAnimation { target: floatShift; property: "y"
                                                  from: -6; to: 6; duration: 2600
                                                  easing.type: Easing.InOutSine }
                                NumberAnimation { target: floatShift; property: "y"
                                                  from: 6; to: -6; duration: 2600
                                                  easing.type: Easing.InOutSine }
                            }

                            Rectangle {
                                anchors.fill: parent
                                radius: 28
                                opacity: 0.30
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: Theme.sky }
                                    GradientStop { position: 1.0; color: Theme.violet }
                                }
                            }
                            GlassSurface {
                                anchors.fill: parent
                                radius: 28
                                topColor: Qt.rgba(1, 1, 1, 0.28)
                                midColor: Qt.rgba(1, 1, 1, 0.06)
                                bottomColor: Qt.rgba(1, 1, 1, 0.03)
                            }
                            GlassText {
                                anchors.centerIn: parent
                                text: root.shownSection === "Yearbook" ? "▦" : "✦"
                                font.pixelSize: 36
                            }
                        }

                        GlassText {
                            width: parent.width
                            text: root.shownSection
                            font.pixelSize: 22
                            font.weight: Font.Bold
                            horizontalAlignment: Text.AlignHCenter
                        }

                        GlassText {
                            width: parent.width
                            text: "This section is ready for development. We'll build its features and connect them to your Boogle account next."
                            color: Theme.textSecondary
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                        }

                        GlassLink {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: "Back to Home"
                            onClicked: root.currentSection = "Home"
                        }
                    }
                }
            }
        }
    }
}
