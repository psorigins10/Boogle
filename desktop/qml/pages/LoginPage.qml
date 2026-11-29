import QtQuick
import QtQuick.Controls
import "../components/glass"

Item {
    id: root
    signal loginRequested(string email, string password, bool keepLoggedIn)
    signal signupRequested()
    signal forgotPasswordRequested()
    signal otpVerified(string email)
    signal loginCompleted(string email)

    property bool keepLoggedIn: false
    property string validationMessage: ""
    property string loginStage: "credentials"

    AuroraBackground { id: aurora; anchors.fill: parent }

    Connections {
        target: authBackend
        function onLoginOTPSent(email) {
            root.loginStage = "otp"
            otpInput.text = ""
            otpError.text = ""
            root.validationMessage = ""
            otpInput.forceActiveFocus()
        }
        function onLoginSucceeded(email) {
            root.loginStage = "success"
            otpError.text = ""
        }
        function onLoginOTPResent(message) {
            otpInput.text = ""
            otpError.text = message
            otpInput.forceActiveFocus()
        }
        function onErrorOccurred(message) {
            if (root.loginStage === "otp")
                otpError.text = message
            else
                root.validationMessage = message
        }
    }

    GlassPanel {
        id: card
        backdrop: aurora
        width: 440
        height: Math.min(parent.height - 46, root.loginStage === "otp" ? 490 : 535)
        anchors.centerIn: parent
        radius: 28
        tint: "#101A33"
        blurAmount: 26

        Column {
            anchors.fill: parent
            anchors.margins: 34
            spacing: 16

            Image {
                width: 52; height: 52
                source: "../assets/boogle-mark.svg"
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                width: parent.width
                text: root.loginStage === "credentials" ? "Welcome back"
                    : root.loginStage === "otp" ? "Check your inbox"
                    : "You're signed in"
                color: "#FFFFFF"
                font.pixelSize: 27
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                width: parent.width
                text: root.loginStage === "credentials"
                    ? "Sign in to continue to your Boogle space."
                    : root.loginStage === "otp"
                        ? "Enter the 6-digit verification code sent to your email."
                        : "Your login has been verified successfully."
                color: "#9EACC9"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            Column {
                width: parent.width
                spacing: 12
                visible: root.loginStage === "credentials"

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
                    placeholderText: "Enter your password"
                    passwordField: true
                }

                Row {
                    width: parent.width
                    spacing: 8
                    CheckBox {
                        id: keepCheck
                        checked: root.keepLoggedIn
                        onCheckedChanged: root.keepLoggedIn = checked
                        indicator.width: 18
                        indicator.height: 18
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Keep me logged in"
                        color: "#AAB6D1"
                        font.pixelSize: 11
                    }
                    Item { width: 1; height: 1 }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Forgot password?"
                        color: "#B7A7FF"
                        font.pixelSize: 11
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.forgotPasswordRequested()
                        }
                    }
                }

                Text {
                    width: parent.width
                    visible: root.validationMessage.length > 0
                    text: root.validationMessage
                    color: "#F38BA8"
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                }

                GlassButton {
                    width: parent.width
                    height: 50
                    text: authBackend.busy ? "Signing in..." : "Sign In"
                    accent: "#7664E8"
                    enabled: !authBackend.busy
                    onClicked: {
                        const email = emailField.text.trim()
                        if (!email.length) {
                            root.validationMessage = "Please enter your email address."
                        } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
                            root.validationMessage = "Please enter a valid email address."
                        } else if (!passwordField.text.length) {
                            root.validationMessage = "Please enter your password."
                        } else {
                            root.validationMessage = ""
                            authBackend.login(email, passwordField.text, root.keepLoggedIn)
                        }
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 5
                    Text { text: "New to Boogle?"; color: "#8392B2"; font.pixelSize: 12 }
                    Text {
                        text: "Create account"
                        color: "#B7A7FF"
                        font.pixelSize: 12
                        font.bold: true
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.signupRequested()
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 15
                visible: root.loginStage === "otp"

                Item {
                    width: parent.width
                    height: 56
                    Row {
                        anchors.centerIn: parent
                        spacing: 9
                        Repeater {
                            model: 6
                            delegate: Rectangle {
                                width: 43; height: 52
                                radius: 12
                                color: index === otpInput.text.length && otpInput.activeFocus
                                    ? "#282344" : "#121D35"
                                border.width: index === otpInput.text.length && otpInput.activeFocus ? 2 : 1
                                border.color: index === otpInput.text.length && otpInput.activeFocus
                                    ? "#A99BFF" : "#2D3A5B"
                                Text {
                                    anchors.centerIn: parent
                                    text: index < otpInput.text.length ? otpInput.text.charAt(index) : ""
                                    color: "#FFFFFF"
                                    font.pixelSize: 22
                                    font.bold: true
                                }
                            }
                        }
                    }
                    TextInput {
                        id: otpInput
                        anchors.fill: parent
                        opacity: 0
                        focus: root.loginStage === "otp"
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

                GlassButton {
                    width: parent.width
                    height: 50
                    text: authBackend.busy ? "Verifying..." : "Verify & Sign In"
                    accent: "#7664E8"
                    enabled: !authBackend.busy
                    onClicked: {
                        otpError.text = ""
                        if (otpInput.text.length !== 6)
                            otpError.text = "Please enter the complete 6-digit code."
                        else
                            authBackend.verifyLoginOTP(emailField.text.trim(), otpInput.text, root.keepLoggedIn)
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
                            authBackend.resendLoginOTP(emailField.text.trim())
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: "Back to credentials"
                    color: "#8492B2"
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                    MouseArea {
                        anchors.fill: parent
                        enabled: !authBackend.busy
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.loginStage = "credentials"
                            otpInput.text = ""
                            otpError.text = ""
                            root.validationMessage = ""
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 14
                visible: root.loginStage === "success"
                Text {
                    width: parent.width
                    text: "✓"
                    color: "#7CE6B1"
                    font.pixelSize: 58
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                }
                GlassButton {
                    width: parent.width
                    height: 50
                    text: "Continue to Boogle"
                    accent: "#7664E8"
                    enabled: !authBackend.busy
                    onClicked: root.loginCompleted(emailField.text.trim())
                }
            }
        }
    }
}
