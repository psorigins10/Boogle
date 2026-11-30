import QtQuick
import QtQuick.Controls.Basic

import "../components"
import "../components/glass"

Item {
    id: root

    signal backToLogin()
    signal resetRequested(string email)
    signal verifyOtpRequested(string email, string otp)
    signal passwordResetRequested(string email, string otp, string newPassword)

    // "email" -> "otp" -> "password" -> "success"
    property string stage: "email"
    property string emailAddress: ""
    property string otpCode: ""
    property string validationMessage: ""

    readonly property var emailPattern: /^[^\s@]+@[^\s@]+\.[^\s@]+$/

    function goToEmail() {
        stage = "email"
        otpCode = ""
        otpInput.clear()
        validationMessage = ""
    }

    function submitEmail() {
        const email = emailField.text.trim()

        if (email.length === 0) {
            root.validationMessage = "Please enter your email address."
            emailField.shake()
        } else if (!root.emailPattern.test(email)) {
            root.validationMessage = "Please enter a valid email address."
            emailField.shake()
        } else {
            root.validationMessage = ""
            root.emailAddress = email
            root.resetRequested(email)
            root.stage = "otp"
            otpInput.clear()
            otpInput.focusInput()
        }
    }

    function submitOtp() {
        if (otpInput.text.length !== 6) {
            root.validationMessage = "Please enter the complete 6-digit code."
            otpInput.shake()
        } else {
            root.validationMessage = ""
            root.otpCode = otpInput.text
            root.verifyOtpRequested(root.emailAddress, root.otpCode)
            root.stage = "password"
        }
    }

    function submitPassword() {
        const password = newPasswordField.text
        const confirmation = confirmPasswordField.text

        if (password.length < 8) {
            root.validationMessage = "Password must be at least 8 characters."
            newPasswordField.shake()
        } else if (password !== confirmation) {
            root.validationMessage = "Passwords do not match."
            confirmPasswordField.shake()
        } else {
            root.validationMessage = ""
            root.passwordResetRequested(root.emailAddress, root.otpCode, password)
            root.stage = "success"
        }
    }

    function focusConfirm() { confirmPasswordField.inputField.forceActiveFocus() }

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

            Reveal {
                width: parent.width
                delay: 110

                Column {
                    width: parent.width
                    spacing: 6

                    GlassText {
                        width: parent.width
                        text: root.stage === "email" ? "Forgot your password?"
                              : root.stage === "otp" ? "Verify your email"
                              : root.stage === "password" ? "Create new password"
                              : "Password reset!"
                        font.pixelSize: 28
                        font.weight: Font.Bold
                        font.letterSpacing: -0.5
                        horizontalAlignment: Text.AlignHCenter
                    }

                    GlassText {
                        width: parent.width
                        text: root.stage === "email"
                              ? "Enter your email address and we'll send you a verification code."
                              : root.stage === "otp"
                                ? "Enter the 6-digit code sent to " + root.emailAddress
                                : root.stage === "password"
                                  ? "Choose a strong new password for your Boogle account."
                                  : "Your password has been reset. You can now sign in with your new password."
                        color: Theme.textSecondary
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                        horizontalAlignment: Text.AlignHCenter
                        lineHeight: 1.3
                    }
                }
            }

            Item {
                id: stageHost

                width: parent.width
                height: (root.stage === "email" ? emailStage
                         : root.stage === "otp" ? otpStage
                         : root.stage === "password" ? passwordStage
                         : successStage).implicitHeight + 8

                Behavior on height {
                    NumberAnimation {
                        duration: Theme.slow
                        easing.type: Easing.BezierCurve
                        easing.bezierCurve: Theme.curve
                    }
                }

                // ====== EMAIL ======
                Column {
                    id: emailStage

                    y: 8 + (root.stage === "email" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.stage === "email" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.stage === "email"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    CustomTextField {
                        id: emailField
                        width: parent.width
                        label: "Email address"
                        placeholder: "Enter your email"
                        emailField: true
                        onAccepted: root.submitEmail()
                    }

                    GlassNotice {
                        width: parent.width
                        text: root.stage === "email" ? root.validationMessage : ""
                    }

                    CustomButton {
                        width: parent.width
                        text: "Send OTP"
                        onClicked: root.submitEmail()
                    }
                }

                // ====== OTP ======
                Column {
                    id: otpStage

                    y: 8 + (root.stage === "otp" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.stage === "otp" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.stage === "otp"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    GlassOtpInput {
                        id: otpInput
                        width: parent.width
                        onTextChanged: root.otpCode = text
                        onCompleted: root.submitOtp()
                    }

                    GlassNotice {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: root.stage === "otp" ? root.validationMessage : ""
                    }

                    CustomButton {
                        width: parent.width
                        text: "Verify OTP"
                        onClicked: root.submitOtp()
                    }

                    GlassLink {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "Resend OTP"
                        onClicked: {
                            otpInput.clear()
                            otpInput.focusInput()
                            root.otpCode = ""
                            root.validationMessage = ""
                            root.resetRequested(root.emailAddress)
                        }
                    }
                }

                // ====== NEW PASSWORD ======
                Column {
                    id: passwordStage

                    y: 8 + (root.stage === "password" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.stage === "password" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.stage === "password"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    CustomTextField {
                        id: newPasswordField
                        width: parent.width
                        label: "New password"
                        placeholder: "Enter your new password"
                        passwordField: true
                        onAccepted: root.focusConfirm()
                    }

                    CustomTextField {
                        id: confirmPasswordField
                        width: parent.width
                        label: "Confirm password"
                        placeholder: "Confirm your new password"
                        passwordField: true
                        onAccepted: root.submitPassword()
                    }

                    GlassNotice {
                        width: parent.width
                        text: root.stage === "password" ? root.validationMessage : ""
                    }

                    CustomButton {
                        width: parent.width
                        text: "Reset Password"
                        onClicked: root.submitPassword()
                    }
                }

                // ====== SUCCESS ======
                Column {
                    id: successStage

                    y: 8 + (root.stage === "success" ? 0 : 16)
                    width: parent.width
                    spacing: 14

                    opacity: root.stage === "success" ? 1 : 0
                    visible: opacity > 0.01
                    enabled: root.stage === "success"

                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                    Behavior on y {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierCurve
                                          easing.bezierCurve: Theme.curve }
                    }

                    SuccessMark {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: root.stage === "success"
                    }

                    CustomButton {
                        width: parent.width
                        text: "Back to Login"
                        onClicked: root.backToLogin()
                    }
                }
            }

            // Back link (hidden once the reset is done)
            GlassLink {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Back to Login"
                linkColor: Theme.textSecondary
                pixelSize: 12
                visible: root.stage !== "success"
                onClicked: root.backToLogin()
            }
        }
    }
}
