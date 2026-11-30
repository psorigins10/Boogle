import QtQuick
import QtQuick.Controls.Basic

import "../components"
import "../components/glass"

Item {
    id: root

    // Navigation signals.
    signal loginRequested(string email, string password, bool keepLoggedIn)
    signal signupRequested()
    signal forgotPasswordRequested()
    signal otpVerified(string email)
    signal loginCompleted(string email)

    // UI state.
    property bool keepLoggedIn: false
    property string validationMessage: ""
    property string loginStage: "credentials"

    readonly property var emailPattern: /^[^\s@]+@[^\s@]+\.[^\s@]+$/

    // ========================================================
    // ACTIONS
    // ========================================================

    // (Called from emailField so the id is not confused with its own
    //  `passwordField` property name.)
    function focusPassword() {
        passwordField.inputField.forceActiveFocus()
    }

    function submitCredentials() {
        root.validationMessage = ""

        const email = emailField.text.trim()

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

        if (passwordField.text.length === 0) {
            root.validationMessage = "Please enter your password."
            passwordField.shake()
            return
        }

        authBackend.login(email, passwordField.text, root.keepLoggedIn)
    }

    function submitOtp() {
        otpError.text = ""

        if (otpInput.text.length !== 6) {
            otpError.text = "Please enter the complete 6-digit code."
            otpInput.shake()
            return
        }

        authBackend.verifyLoginOTP(
            emailField.text.trim(),
            otpInput.text,
            root.keepLoggedIn
        )
    }

    // ========================================================
    // BACKEND CONNECTIONS
    // ========================================================

    Connections {
        target: authBackend

        function onLoginOTPSent(email) {
            root.loginStage = "otp"
            otpInput.clear()
            otpError.text = ""
            root.validationMessage = ""
            otpInput.focusInput()
        }

        function onLoginSucceeded(email) {
            root.loginStage = "success"
            otpError.text = ""
            root.validationMessage = ""
        }

        function onLoginOTPResent(message) {
            otpInput.clear()
            otpError.text = message
        }

        function onErrorOccurred(message) {
            if (root.loginStage === "otp") {
                otpError.text = message
                otpInput.shake()
            } else {
                root.validationMessage = message
            }
        }
    }

    // ========================================================
    // GLASS CARD
    // ========================================================

    GlassPanel {
        id: card

        width: 444
        height: cardColumn.implicitHeight + 72

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        radius: Theme.radiusXL

        Column {
            id: cardColumn

            x: 38
            y: 36
            width: parent.width - 76
            spacing: 14

            // ------------------------------------------------
            // LOGO
            // ------------------------------------------------

            Reveal {
                width: parent.width
                delay: 40

                Image {
                    width: 62
                    height: 62
                    x: (parent.width - width) / 2
                    source: "../assets/boogle-mark.svg"
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }
            }

            // ------------------------------------------------
            // HEADING
            // ------------------------------------------------

            Reveal {
                width: parent.width
                delay: 110

                Column {
                    width: parent.width
                    spacing: 6

                    GlassText {
                        width: parent.width
                        text: root.loginStage === "credentials"
                              ? "Welcome back!"
                              : root.loginStage === "otp"
                                ? "Verify your login"
                                : "Login successful!"
                        font.pixelSize: 30
                        font.weight: Font.Bold
                        font.letterSpacing: -0.5
                        horizontalAlignment: Text.AlignHCenter
                    }

                    GlassText {
                        width: parent.width
                        text: root.loginStage === "credentials"
                              ? "Sign in to continue to Boogle."
                              : root.loginStage === "otp"
                                ? "Enter the 6-digit verification code."
                                : "Welcome back to Boogle."
                        color: Theme.textSecondary
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // ------------------------------------------------
            // STAGES (the card morphs to the height of the active one)
            // ------------------------------------------------

            Item {
                id: stageHost

                width: parent.width
                height: (root.loginStage === "credentials" ? credentialsStage
                         : root.loginStage === "otp" ? otpStage
                         : successStage).implicitHeight + 8

                Behavior on height {
                    NumberAnimation {
                        duration: Theme.slow
                        easing.type: Easing.BezierCurve
                        easing.bezierCurve: Theme.curve
                    }
                }

                // ====== CREDENTIALS ======
                Column {
                    id: credentialsStage

                    y: 8 + (root.loginStage === "credentials" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.loginStage === "credentials" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.loginStage === "credentials"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    CustomTextField {
                        id: emailField
                        width: parent.width
                        label: "Email address"
                        placeholder: "Enter your email address"
                        emailField: true
                        enabled: !authBackend.busy
                        onAccepted: root.focusPassword()
                    }

                    CustomTextField {
                        id: passwordField
                        width: parent.width
                        label: "Password"
                        placeholder: "Enter your password"
                        passwordField: true
                        enabled: !authBackend.busy
                        onAccepted: root.submitCredentials()
                    }

                    // Keep me logged in  +  Forgot password?
                    Item {
                        width: parent.width
                        height: 30

                        GlassCheck {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Keep me logged in"
                            checked: root.keepLoggedIn
                            onCheckedChanged: root.keepLoggedIn = checked
                        }

                        GlassLink {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Forgot password?"
                            pixelSize: 12
                            onClicked: root.forgotPasswordRequested()
                        }
                    }

                    GlassNotice {
                        width: parent.width
                        text: root.validationMessage
                    }

                    CustomButton {
                        width: parent.width
                        text: authBackend.busy ? "Please wait..." : "Sign In"
                        enabled: !authBackend.busy
                        onClicked: root.submitCredentials()
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 6

                        GlassText {
                            text: "Don't have an account?"
                            color: Theme.textSecondary
                            font.pixelSize: 13
                        }

                        GlassLink {
                            text: "Create account"
                            onClicked: root.signupRequested()
                        }
                    }
                }

                // ====== OTP ======
                Column {
                    id: otpStage

                    y: 8 + (root.loginStage === "otp" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.loginStage === "otp" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.loginStage === "otp"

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
                            text: emailField.text.trim()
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
                        onTextChanged: otpError.text = ""
                        onCompleted: root.submitOtp()
                    }

                    GlassNotice {
                        id: otpError
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                    }

                    CustomButton {
                        width: parent.width
                        text: authBackend.busy ? "Verifying..." : "Verify & Sign In"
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
                            authBackend.resendLoginOTP(emailField.text.trim())
                        }
                    }

                    GlassLink {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "Back to login"
                        linkColor: Theme.textSecondary
                        pixelSize: 12
                        enabled: !authBackend.busy
                        onClicked: {
                            root.loginStage = "credentials"
                            otpInput.clear()
                            otpError.text = ""
                            root.validationMessage = ""
                        }
                    }
                }

                // ====== SUCCESS ======
                Column {
                    id: successStage

                    y: 8 + (root.loginStage === "success" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.loginStage === "success" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.loginStage === "success"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    SuccessMark {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: root.loginStage === "success"
                    }

                    GlassText {
                        width: parent.width
                        text: "You have successfully verified your login."
                        color: Theme.textSecondary
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                        horizontalAlignment: Text.AlignHCenter
                    }

                    CustomButton {
                        width: parent.width
                        text: "Continue"
                        enabled: !authBackend.busy
                        onClicked: root.loginCompleted(emailField.text.trim())
                    }
                }
            }
        }
    }
}
