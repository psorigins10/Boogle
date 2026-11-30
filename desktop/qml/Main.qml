import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Window

// Reusable components and application pages.
import "pages"
import "components"
import "components/glass"


ApplicationWindow {
    id: root

    // ========================================================
    // WINDOW STATE
    // ========================================================

    property bool allowMaximize: false
    property string currentUserEmail: ""

    readonly property bool isMaximized: visibility === Window.Maximized

    // True when the app should open straight into the dashboard.
    // Debug flags win; otherwise use the persisted session.
    readonly property bool startsAuthenticated:
        debugStartPage === "dashboard"
        || (debugStartPage === "" && authBackend.state === "AUTHENTICATED")

    onVisibilityChanged: function(visibility) {
        if (!allowMaximize && visibility === Window.Maximized) {
            showNormal()
        }
    }

    Component.onCompleted: {
        if (startsAuthenticated)
            allowMaximize = true
    }

    // ========================================================
    // WINDOW CONFIGURATION
    // ========================================================

    width: 1280
    height: 720

    minimumWidth: allowMaximize ? 1024 : 1280
    minimumHeight: allowMaximize ? 640 : 720

    maximumWidth: allowMaximize ? 16777215 : 1280
    maximumHeight: allowMaximize ? 16777215 : 720

    visible: true
    title: "Boogle"

    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"


    // ========================================================
    // WINDOW SHELL
    // ========================================================

    Item {
        id: shell
        anchors.fill: parent

        // Share the pointer position with the aurora + welcome parallax.
        HoverHandler { id: pointerTracker }
        Binding {
            target: Theme
            property: "pointerX"
            value: pointerTracker.hovered && shell.width > 0
                   ? pointerTracker.point.position.x / shell.width : 0.5
            restoreMode: Binding.RestoreNone
        }
        Binding {
            target: Theme
            property: "pointerY"
            value: pointerTracker.hovered && shell.height > 0
                   ? pointerTracker.point.position.y / shell.height : 0.5
            restoreMode: Binding.RestoreNone
        }


        // ====================================================
        // LIVING BACKDROP  (every glass panel looks through this)
        // ====================================================

        AuroraBackground {
            id: aurora
            anchors.fill: parent

            // Square corners when maximised, rounded otherwise.
            radius: root.isMaximized ? 0 : 20
        }


        // ====================================================
        // CUSTOM TITLE BAR
        // ====================================================

        TitleBar {
            id: titleBar

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right

            targetWindow: root

            z: 10
        }


        // ====================================================
        // PAGE COMPONENTS
        // ====================================================

        Component {
            id: welcomePageComponent

            WelcomePage {
                onGetStarted: pageStack.push(loginPageComponent)
            }
        }

        Component {
            id: savedAccountsPageComponent

            SavedAccountsPage {
                onBackRequested: pageStack.pop()

                // These backend members are not implemented in AuthBackend
                // yet, so every access is guarded to avoid QML errors.
                accounts: authBackend.savedAccounts !== undefined
                          ? authBackend.savedAccounts : []

                onRefreshRequested: {
                    if (authBackend.loadSavedAccounts)
                        authBackend.loadSavedAccounts()
                }

                onRemoveAccountRequested: function(accountId) {
                    if (authBackend.removeSavedAccount)
                        authBackend.removeSavedAccount(accountId)
                }
            }
        }

        Component {
            id: signupPageComponent

            SignupPage {
                onLoginRequested: pageStack.replace(loginPageComponent)
            }
        }

        Component {
            id: loginPageComponent

            LoginPage {
                onLoginCompleted: function(email) {
                    root.currentUserEmail = email
                    root.allowMaximize = true
                    pageStack.replace(dashboardPageComponent)
                }

                onSignupRequested: pageStack.replace(signupPageComponent)

                onForgotPasswordRequested:
                    pageStack.push(forgotPasswordPageComponent)
            }
        }

        Component {
            id: dashboardPageComponent

            DashboardPage {
                userEmail: root.currentUserEmail

                onLogoutRequested: {
                    // Clear the Python authentication session.
                    authBackend.logout()

                    // Reset the desktop window.
                    root.currentUserEmail = ""
                    root.allowMaximize = false

                    // Return to login.
                    pageStack.replace(loginPageComponent)
                }
            }
        }

        Component {
            id: forgotPasswordPageComponent

            ForgotPasswordPage {
                onBackToLogin: pageStack.replace(loginPageComponent)

                onResetRequested: function(email) {
                    console.log("OTP requested for:", email)
                    // Your backend will send the OTP.
                }

                onVerifyOtpRequested: function(email, otp) {
                    console.log("OTP verification requested for:", email)
                    // Your backend will verify the OTP.
                }

                onPasswordResetRequested: function(email, otp, newPassword) {
                    console.log("Password reset requested for:", email)
                    // Your backend will verify and update the password.
                }
            }
        }


        // ====================================================
        // PAGE NAVIGATION
        // ====================================================

        GlassStackView {
            id: pageStack

            anchors {
                top: titleBar.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }

            // Open on the right page straight away (no Welcome flash for a
            // saved session). Debug flags take priority over normal startup.
            initialItem: {
                if (debugStartPage === "login")         return loginPageComponent
                if (debugStartPage === "welcome")       return welcomePageComponent
                if (debugStartPage === "savedAccounts") return savedAccountsPageComponent
                if (debugStartPage === "signup")        return signupPageComponent
                if (root.startsAuthenticated)           return dashboardPageComponent
                return welcomePageComponent
            }
        }


        // ====================================================
        // WINDOW EDGE HIGHLIGHT
        // ====================================================

        Rectangle {
            anchors.fill: parent
            radius: aurora.radius
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
            z: 900
        }


        // ====================================================
        // WINDOW RESIZE HANDLER
        // ====================================================

        WindowResizeHandler {
            anchors.fill: parent

            targetWindow: root

            z: 1000
        }
    }
}
