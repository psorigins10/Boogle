import QtQuick
import QtQuick.Controls
import "../components/glass"

Item {
    id: root
    signal loginRequested()

    property bool termsAccepted: false
    property string validationMessage: ""
    property string signupStage: "form"
    property string pendingEmail: ""

    AuroraBackground { id: aurora; anchors.fill: parent }

    Connections {
        target: authBackend
        function onSignupSucceeded(email) {
            root.pendingEmail = email
            root.signupStage = "otp"
            root.validationMessage = ""
            otpInput.text = ""
            otpError.text = ""
            otpStatus.text = ""
            otpInput.forceActiveFocus()
        }
        function onOtpVerified(email) {
            root.signupStage = "success"
            otpError.text = ""
            otpStatus.text = ""
        }
        function onOtpResent(message) {
            otpInput.text = ""
            otpError.text = ""
            otpStatus.text = message
            otpInput.forceActiveFocus()
        }
        function onErrorOccurred(message) {
            if (root.signupStage === "form")
                root.validationMessage = message
            else if (root.signupStage === "otp")
                otpError.text = message
        }
    }

    Row {
        anchors.fill: parent
        anchors.margins: 44
        spacing: 40

        Item {
            width: parent.width * 0.40
            height: parent.height
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * 0.9
                spacing: 22
                Image {
                    width: 66; height: 66
                    source: "../assets/boogle-mark.svg"
                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    width: parent.width
                    text: "A fresh start,\nall in one place."
                    color: "#FFFFFF"
                    font.pixelSize: 38
                    font.weight: Font.DemiBold
                    lineHeight: 1.1
                }
                Text {
                    width: parent.width
                    text: "Create your Boogle account and bring your daily essentials into one connected space."
                    color: "#AAB6D1"
                    font.pixelSize: 14
                    lineHeight: 1.5
                    wrapMode: Text.WordWrap
                }
                Text {
                    text: "NOTES  ·  TASKS  ·  FOCUS"
                    color: "#B7A7FF"
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }

        GlassPanel {
            id: signupCard
            backdrop: aurora
            width: parent.width * 0.48
            height: Math.min(parent.height, root.signupStage === "form" ? 610 : 500)
            anchors.verticalCenter: parent.verticalCenter
            radius: 26
            tint: "#101A33"
            blurAmount: 26

            Column {
                anchors.fill: parent
                anchors.margins: 28
                spacing: 13

                Text {
                    width: parent.width
                    text: root.signupStage === "form" ? "Create account"
                        : root.signupStage === "otp" ? "Verify your email"
                        : "You're all set"
                    color: "#FFFFFF"
                    font.pixelSize: 26
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: root.signupStage === "form"
                        ? "Set up your personal Boogle space."
                        : root.signupStage === "otp"
                            ? "We sent a 6-digit code to " + root.pendingEmail
                            : "Your account has been verified."
                    color: "#9EACC9"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Column {
                    width: parent.width
                    spacing: 10
                    visible: root.signupStage === "form"

                    GlassInput {
                        id: fullNameField
                        width: parent.width
                        label: "FULL NAME"
                        placeholderText: "Your name"
                    }
                    GlassInput {
                        id: emailField
                        width: parent.width
                        label: "EMAIL ADDRESS"
                        placeholderText: "you@example.com"
                        emailField: true
                    }
                    GlassInput {
                        id: passwordField
                        width: parent.width
                        label: "PASSWORD"
                        placeholderText: "At least 8 characters"
                        passwordField: true
                    }
                    GlassInput {
                        id: confirmPasswordField
                        width: parent.width
                        label: "CONFIRM PASSWORD"
                        placeholderText: "Re-enter your password"
                        passwordField: true
                    }

                    CheckBox {
                        id: termsCheckbox
                        text: "I agree to the Terms & Conditions"
                        checked: root.termsAccepted
                        onCheckedChanged: root.termsAccepted = checked
                        contentItem: Text {
                            text: termsCheckbox.text
                            color: "#AAB6D1"
                            font.pixelSize: 11
                            leftPadding: termsCheckbox.indicator.width + termsCheckbox.spacing
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Text {
                        width: parent.width
                        text: root.validationMessage
                        visible: text.length > 0
                        color: "#F38BA8"
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }

                    GlassButton {
                        width: parent.width
                        height: 48
                        text: authBackend.busy ? "Creating account..." : "Create Account"
                        accent: "#7664E8"
                        enabled: !authBackend.busy
                        onClicked: {
                            root.validationMessage = ""
                            const name = fullNameField.text.trim()
                            const email = emailField.text.trim()
                            if (!name.length) {
                                root.validationMessage = "Please enter your full name."
                            } else if (!email.length) {
                                root.validationMessage = "Please enter your email address."
                            } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
                                root.validationMessage = "Please enter a valid email address."
                            } else if (passwordField.text.length < 8) {
                                root.validationMessage = "Password must contain at least 8 characters."
                            } else if (confirmPasswordField.text !== passwordField.text) {
                                root.validationMessage = "Passwords do not match."
                            } else if (!root.termsAccepted) {
                                root.validationMessage = "Please accept the Terms & Conditions."
                            } else {
                                authBackend.signup(name, email, passwordField.text)
                            }
                        }
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 5
                        Text { text: "Already have an account?"; color: "#8392B2"; font.pixelSize: 11 }
                        Text {
                            text: "Log in"
                            color: "#B7A7FF"
                            font.pixelSize: 11
                            font.bold: true
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.loginRequested()
                            }
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: 14
                    visible: root.signupStage === "otp"

                    Item {
                        width: parent.width
                        height: 56
                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            Repeater {
                                model: 6
                                delegate: Rectangle {
                                    width: 40; height: 50
                                    radius: 11
                                    color: index === otpInput.text.length && otpInput.activeFocus
                                        ? "#282344" : "#121D35"
                                    border.width: index === otpInput.text.length && otpInput.activeFocus ? 2 : 1
                                    border.color: index === otpInput.text.length && otpInput.activeFocus
                                        ? "#A99BFF" : "#2D3A5B"
                                    Text {
                                        anchors.centerIn: parent
                                        text: index < otpInput.text.length ? otpInput.text.charAt(index) : ""
                                        color: "#FFFFFF"
                                        font.pixelSize: 21
                                        font.bold: true
                                    }
                                }
                            }
                        }
                        TextInput {
                            id: otpInput
                            anchors.fill: parent
                            opacity: 0
                            focus: root.signupStage === "otp" && !authBackend.busy
                            maximumLength: 6
                            inputMethodHints: Qt.ImhDigitsOnly
                            validator: RegularExpressionValidator { regularExpression: /[0-9]{0,6}/ }
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: otpInput.forceActiveFocus()
                        }
                    }

                    Text {
                        id: otpError
                        width: parent.width
                        text: ""
                        visible: text.length > 0
                        color: "#F38BA8"
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        id: otpStatus
                        width: parent.width
                        text: ""
                        visible: text.length > 0
                        color: "#7CE6B1"
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }

                    GlassButton {
                        width: parent.width
                        height: 48
                        text: authBackend.busy ? "Verifying..." : "Verify & Create Account"
                        accent: "#7664E8"
                        enabled: !authBackend.busy
                        onClicked: {
                            otpError.text = ""
                            otpStatus.text = ""
                            if (otpInput.text.length !== 6)
                                otpError.text = "Please enter the complete 6-digit code."
                            else
                                authBackend.verifySignupOTP(root.pendingEmail, otpInput.text)
                        }
                    }

                    Text {
                        width: parent.width
                        text: authBackend.busy ? "Please wait..." : "Resend OTP"
                        color: authBackend.busy ? "#64748B" : "#B7A7FF"
                        font.pixelSize: 12
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        MouseArea {
                            anchors.fill: parent
                            enabled: !authBackend.busy
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                otpError.text = ""
                                otpStatus.text = ""
                                authBackend.resendSignupOTP(root.pendingEmail)
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        text: "Back to signup"
                        color: "#8492B2"
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        MouseArea {
                            anchors.fill: parent
                            enabled: !authBackend.busy
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.signupStage = "form"
                                otpInput.text = ""
                                otpError.text = ""
                                otpStatus.text = ""
                            }
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: 14
                    visible: root.signupStage === "success"
                    Text {
                        width: parent.width
                        text: "✓"
                        color: "#7CE6B1"
                        font.pixelSize: 58
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Text {
                        width: parent.width
                        text: "Your account has been successfully created!"
                        color: "#AAB6D1"
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }
                    GlassButton {
                        width: parent.width
                        height: 48
                        text: "Go to Login"
                        accent: "#7664E8"
                        onClicked: root.loginRequested()
                    }
                }
            }
        }
    }
}
