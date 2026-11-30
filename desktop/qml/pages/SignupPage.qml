import QtQuick
import QtQuick.Controls.Basic

import "../components"
import "../components/glass"

Item {
    id: root

    signal loginRequested()

    property bool termsAccepted: false
    property string validationMessage: ""
    property string signupStage: "form"
    property string pendingEmail: ""

    readonly property var emailPattern: /^[^\s@]+@[^\s@]+\.[^\s@]+$/

    // ========================================================
    // ACTIONS
    // ========================================================

    function submitForm() {
        root.validationMessage = ""

        const email = emailField.text.trim()

        if (fullNameField.text.trim().length === 0) {
            root.validationMessage = "Please enter your full name."
            fullNameField.shake()
            return
        }

        if (email.length === 0) {
            root.validationMessage = "Please enter your email address."
            emailField.shake()
            return
        }

        if (!root.emailPattern.test(email)) {
            root.validationMessage = "Please enter a valid email address."
            emailField.shake()
            return
        }

        if (passwordField.text.length < 8) {
            root.validationMessage = "Password must contain at least 8 characters."
            passwordField.shake()
            return
        }

        if (confirmPasswordField.text !== passwordField.text) {
            root.validationMessage = "Passwords do not match."
            confirmPasswordField.shake()
            return
        }

        if (!root.termsAccepted) {
            root.validationMessage = "Please accept the Terms & Conditions."
            return
        }

        // Send registration request to FastAPI.
        authBackend.signup(
            fullNameField.text.trim(),
            email,
            passwordField.text
        )
    }

    function submitOtp() {
        otpError.text = ""
        otpStatus.text = ""

        if (otpInput.text.length !== 6) {
            otpError.text = "Please enter the complete 6-digit code."
            otpInput.shake()
            return
        }

        // Verify OTP with FastAPI.
        authBackend.verifySignupOTP(root.pendingEmail, otpInput.text)
    }

    // (Helpers so handlers never mix an id with a same-named property.)
    function focusEmail()    { emailField.inputField.forceActiveFocus() }
    function focusPassword() { passwordField.inputField.forceActiveFocus() }
    function focusConfirm()  { confirmPasswordField.inputField.forceActiveFocus() }

    // ========================================================
    // BACKEND CONNECTIONS
    // ========================================================

    Connections {
        target: authBackend

        function onSignupSucceeded(email) {
            root.pendingEmail = email
            root.signupStage = "otp"
            root.validationMessage = ""
            otpInput.clear()
            otpError.text = ""
            otpStatus.text = ""
            otpInput.focusInput()
        }

        function onOtpVerified(email) {
            root.signupStage = "success"
            otpError.text = ""
            otpStatus.text = ""
        }

        function onOtpResent(message) {
            otpInput.clear()
            otpError.text = ""
            otpStatus.text = message
            otpInput.focusInput()
        }

        function onErrorOccurred(message) {
            if (root.signupStage === "form") {
                root.validationMessage = message
            } else if (root.signupStage === "otp") {
                otpError.text = message
                otpInput.shake()
            }
        }
    }

    // ========================================================
    // LEFT - BRANDING
    // ========================================================

    Column {
        x: 78
        width: parent.width * 0.38
        anchors.verticalCenter: parent.verticalCenter
        spacing: 22

        Reveal {
            width: parent.width
            delay: 60

            Image {
                width: 78
                height: 78
                source: "../assets/boogle-mark.svg"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }
        }

        Reveal {
            width: parent.width
            delay: 130

            GlassText {
                width: parent.width
                text: "Join the\nBoogle experience."
                font.pixelSize: 44
                font.weight: Font.Bold
                font.letterSpacing: -1
                lineHeight: 1.08
            }
        }

        Reveal {
            width: parent.width
            delay: 200

            GlassText {
                width: parent.width
                text: "One account. A connected experience. Everything you need, all in one place."
                color: Theme.textSecondary
                font.pixelSize: 16
                wrapMode: Text.WordWrap
                lineHeight: 1.4
            }
        }

        // What you get - three small glass rows
        Repeater {
            model: [
                { label: "Tasks, notes and files together", dot: "#38BDF8" },
                { label: "Messages that keep you connected", dot: "#4ADE80" },
                { label: "Progress you can actually see", dot: "#E879F9" }
            ]

            delegate: Reveal {
                required property var modelData
                required property int index

                width: parent.width
                delay: 300 + index * 90

                GlassPanel {
                    width: parent.width
                    height: 48
                    radius: 24
                    frosted: false
                    shadowOpacity: 0.18

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        x: 20
                        spacing: 12

                        Rectangle {
                            width: 9; height: 9; radius: 4.5
                            color: modelData.dot
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        GlassText {
                            text: modelData.label
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
    }

    // ========================================================
    // RIGHT - SIGN UP CARD
    // ========================================================

    GlassPanel {
        id: card

        width: 520
        height: cardColumn.implicitHeight + 72

        anchors.right: parent.right
        anchors.rightMargin: parent.width * 0.07
        anchors.verticalCenter: parent.verticalCenter

        radius: Theme.radiusXL

        Column {
            id: cardColumn

            x: 40
            y: 36
            width: parent.width - 80
            spacing: 12

            Column {
                width: parent.width
                spacing: 6

                GlassText {
                    width: parent.width
                    text: root.signupStage === "form" ? "Create your account"
                          : root.signupStage === "otp" ? "Verify your email"
                          : "Account created!"
                    font.pixelSize: 28
                    font.weight: Font.Bold
                    font.letterSpacing: -0.5
                }

                GlassText {
                    width: parent.width
                    text: root.signupStage === "form" ? "Get started with Boogle today."
                          : root.signupStage === "otp" ? "Enter the 6-digit verification code."
                          : "Your Boogle account is ready."
                    color: Theme.textSecondary
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }
            }

            Item {
                id: stageHost

                width: parent.width
                height: (root.signupStage === "form" ? formStage
                         : root.signupStage === "otp" ? otpStage
                         : successStage).implicitHeight + 8

                Behavior on height {
                    NumberAnimation {
                        duration: Theme.slow
                        easing.type: Easing.BezierCurve
                        easing.bezierCurve: Theme.curve
                    }
                }

                // ====== FORM ======
                Column {
                    id: formStage

                    y: 8 + (root.signupStage === "form" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.signupStage === "form" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.signupStage === "form"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    CustomTextField {
                        id: fullNameField
                        width: parent.width
                        label: "Full name"
                        placeholder: "Enter your full name"
                        enabled: !authBackend.busy
                        onAccepted: root.focusEmail()
                    }

                    CustomTextField {
                        id: emailField
                        width: parent.width
                        label: "Email address"
                        placeholder: "you@example.com"
                        emailField: true
                        enabled: !authBackend.busy
                        onAccepted: root.focusPassword()
                    }

                    Row {
                        width: parent.width
                        spacing: 14

                        CustomTextField {
                            id: passwordField
                            width: (parent.width - 14) / 2
                            label: "Password"
                            placeholder: "Create a password"
                            passwordField: true
                            enabled: !authBackend.busy
                            onAccepted: root.focusConfirm()
                        }

                        CustomTextField {
                            id: confirmPasswordField
                            width: (parent.width - 14) / 2
                            label: "Confirm password"
                            placeholder: "Re-enter it"
                            passwordField: true
                            enabled: !authBackend.busy
                            onAccepted: root.submitForm()
                        }
                    }

                    GlassCheck {
                        text: "I agree to the Terms & Conditions"
                        checked: root.termsAccepted
                        onCheckedChanged: root.termsAccepted = checked
                    }

                    GlassNotice {
                        width: parent.width
                        text: root.validationMessage
                    }

                    CustomButton {
                        width: parent.width
                        text: authBackend.busy ? "Creating account..." : "Create Account"
                        enabled: !authBackend.busy
                        onClicked: root.submitForm()
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 6

                        GlassText {
                            text: "Already have an account?"
                            color: Theme.textSecondary
                            font.pixelSize: 13
                        }

                        GlassLink {
                            text: "Log in"
                            onClicked: root.loginRequested()
                        }
                    }
                }

                // ====== OTP ======
                Column {
                    id: otpStage

                    y: 8 + (root.signupStage === "otp" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.signupStage === "otp" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.signupStage === "otp"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    Column {
                        width: parent.width
                        spacing: 3

                        GlassText {
                            width: parent.width
                            text: "A verification code has been sent to:"
                            color: Theme.textSecondary
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                        }

                        GlassText {
                            width: parent.width
                            text: root.pendingEmail
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideMiddle
                        }
                    }

                    GlassOtpInput {
                        id: otpInput
                        width: parent.width
                        enabled: !authBackend.busy
                        onCompleted: root.submitOtp()
                    }

                    GlassNotice {
                        id: otpError
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                    }

                    GlassNotice {
                        id: otpStatus
                        width: parent.width
                        color: Theme.mint
                        horizontalAlignment: Text.AlignHCenter
                    }

                    CustomButton {
                        width: parent.width
                        text: authBackend.busy ? "Verifying..." : "Verify & Create Account"
                        enabled: !authBackend.busy
                        onClicked: root.submitOtp()
                    }

                    GlassLink {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: authBackend.busy ? "Please wait..." : "Resend OTP"
                        enabled: !authBackend.busy
                        onClicked: {
                            otpError.text = ""
                            otpStatus.text = ""
                            // Request a fresh code from FastAPI.
                            authBackend.resendSignupOTP(root.pendingEmail)
                        }
                    }

                    GlassLink {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "Back to signup"
                        linkColor: Theme.textSecondary
                        pixelSize: 12
                        enabled: !authBackend.busy
                        onClicked: {
                            root.signupStage = "form"
                            otpInput.clear()
                            otpError.text = ""
                            otpStatus.text = ""
                        }
                    }
                }

                // ====== SUCCESS ======
                Column {
                    id: successStage

                    y: 8 + (root.signupStage === "success" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.signupStage === "success" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.signupStage === "success"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    SuccessMark {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: root.signupStage === "success"
                    }

                    GlassText {
                        width: parent.width
                        text: "Your account has been successfully created!"
                        color: Theme.textSecondary
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                        horizontalAlignment: Text.AlignHCenter
                    }

                    CustomButton {
                        width: parent.width
                        text: "Go to Login"
                        onClicked: root.loginRequested()
                    }
                }
            }
        }
    }
}
