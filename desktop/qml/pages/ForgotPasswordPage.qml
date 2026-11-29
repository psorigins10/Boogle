import QtQuick
import QtQuick.Controls
import "../components/glass"

Item {
    id: root
    signal backToLogin()
    signal resetRequested(string email)
    signal verifyOtpRequested(string email, string otp)
    signal passwordResetRequested(string email, string otp, string newPassword)

    property string stage: "email"
    property string emailAddress: ""
    property string otpCode: ""
    property string validationMessage: ""

    function goToEmail() {
        stage = "email"
        otpCode = ""
        otpInput.text = ""
        validationMessage = ""
    }

    AuroraBackground { id: aurora; anchors.fill: parent }

    GlassPanel {
        id: card
        backdrop: aurora
        width: 440
        height: Math.min(parent.height - 40, root.stage === "password" ? 520 : 465)
        anchors.centerIn: parent
        radius: 28
        tint: "#101A33"
        blurAmount: 26

        Column {
            anchors.fill: parent
            anchors.margins: 32
            spacing: 15

            Image {
                width: 48; height: 48
                source: "../assets/boogle-mark.svg"
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                width: parent.width
                text: root.stage === "email" ? "Reset your password"
                    : root.stage === "otp" ? "Verify your email"
                    : root.stage === "password" ? "Choose a new password"
                    : "Password updated"
                color: "#FFFFFF"
                font.pixelSize: 26
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                width: parent.width
                text: root.stage === "email"
                    ? "Enter your email and we'll send you a verification code."
                    : root.stage === "otp"
                        ? "Enter the 6-digit code sent to " + root.emailAddress
                        : root.stage === "password"
                            ? "Choose a strong new password for your Boogle account."
                            : "Your password has been reset. You can now sign in."
                color: "#9EACC9"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            Column {
                width: parent.width
                spacing: 12
                visible: root.stage === "email"

                GlassInput {
                    id: emailField
                    width: parent.width
                    label: "EMAIL ADDRESS"
                    placeholderText: "you@example.com"
                    emailField: true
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
                    height: 50
                    text: "Send verification code"
                    accent: "#7664E8"
                    onClicked: {
                        const email = emailField.text.trim()
                        if (!email.length)
                            root.validationMessage = "Please enter your email address."
                        else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))
                            root.validationMessage = "Please enter a valid email address."
                        else {
                            root.validationMessage = ""
                            root.emailAddress = email
                            root.resetRequested(email)
                            root.stage = "otp"
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 13
                visible: root.stage === "otp"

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
                        focus: root.stage === "otp"
                        maximumLength: 6
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: RegularExpressionValidator { regularExpression: /[0-9]{0,6}/ }
                        onTextChanged: root.otpCode = text
                    }
                    MouseArea { anchors.fill: parent; onClicked: otpInput.forceActiveFocus() }
                }

                Text {
                    width: parent.width
                    text: root.validationMessage
                    visible: text.length > 0
                    color: "#F38BA8"
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                }

                GlassButton {
                    width: parent.width
                    height: 50
                    text: "Verify code"
                    accent: "#7664E8"
                    onClicked: {
                        if (otpInput.text.length !== 6)
                            root.validationMessage = "Please enter the complete 6-digit code."
                        else {
                            root.validationMessage = ""
                            root.otpCode = otpInput.text
                            root.verifyOtpRequested(root.emailAddress, root.otpCode)
                            root.stage = "password"
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: "Resend code"
                    color: "#B7A7FF"
                    font.pixelSize: 12
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            otpInput.text = ""
                            otpInput.forceActiveFocus()
                            root.otpCode = ""
                            root.validationMessage = ""
                            root.resetRequested(root.emailAddress)
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 12
                visible: root.stage === "password"

                GlassInput {
                    id: newPasswordField
                    width: parent.width
                    label: "NEW PASSWORD"
                    placeholderText: "At least 8 characters"
                    passwordField: true
                }
                GlassInput {
                    id: confirmPasswordField
                    width: parent.width
                    label: "CONFIRM PASSWORD"
                    placeholderText: "Re-enter new password"
                    passwordField: true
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
                    height: 50
                    text: "Reset password"
                    accent: "#7664E8"
                    onClicked: {
                        const password = newPasswordField.text
                        const confirmation = confirmPasswordField.text
                        if (password.length < 8)
                            root.validationMessage = "Password must be at least 8 characters."
                        else if (password !== confirmation)
                            root.validationMessage = "Passwords do not match."
                        else {
                            root.validationMessage = ""
                            root.passwordResetRequested(root.emailAddress, root.otpCode, password)
                            root.stage = "success"
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 12
                visible: root.stage === "success"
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
                    text: "Back to Login"
                    accent: "#7664E8"
                    onClicked: root.backToLogin()
                }
            }

            Text {
                width: parent.width
                text: "←  Back to Login"
                color: "#8492B2"
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
                visible: root.stage !== "success"
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.backToLogin()
                }
            }
        }
    }
}
