/*
    SPDX-FileCopyrightText: 2016 David Edmundson <davidedmundson@kde.org>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import org.kde.kscreenlocker as ScreenLocker

import org.kde.breeze.components

FocusScope {
    id: sessionManager

    property alias passwordInputVisible: passwordRow.visible
    readonly property alias mainPasswordBox: passwordBox
    property bool lockScreenUiVisible: false
    property real uiScale: 1.0
    property alias showPassword: passwordBox.showPassword

    property string notificationMessage: ""
    property alias actionItems: actionItemsLayout.children
    property alias actionItemsVisible: actionItemsLayout.visible
    property var userListModel: null
    property Item authenticationTypeItem: null
    default property alias _children: innerLayout.children

    readonly property color cyberCyan: "#00F0FF"
    readonly property color cyberSky: "#38bdf8"
    readonly property color cyberCobalt: "#1d4ed8"
    readonly property color cyberRoyal: "#1e40af"
    readonly property color cyberText: "#e0f7ff"
    readonly property color cyberPlaceholder: "#7dd3fc"
    readonly property color cyberWarning: "#fde047"

    readonly property int boxWidth: Math.min(Math.round(sessionManager.width * 0.5), Math.round(384 * uiScale))
    readonly property int boxHeight: Math.max(36, Math.round(42 * uiScale))

    property int visibleBoundary: mapFromItem(loginButton, 0, 0).y + loginButton.height + Kirigami.Units.smallSpacing
    onHeightChanged: visibleBoundary = mapFromItem(loginButton, 0, 0).y + loginButton.height + Kirigami.Units.smallSpacing

    signal passwordResult(string password)

    function playHighlightAnimation() {
        bounceAnimation.start();
    }

    function startLogin() {
        const password = passwordBox.text;
        loginButton.forceActiveFocus();
        passwordResult(password);
    }

    ColumnLayout {
        id: mainColumn
        anchors.fill: parent
        spacing: Math.round(14 * sessionManager.uiScale)

        Item {
            Layout.fillHeight: true
            Layout.maximumHeight: Math.round(28 * sessionManager.uiScale)
        }

        RowLayout {
            Layout.maximumWidth: sessionManager.boxWidth
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            spacing: 0
            visible: sessionManager.authenticationTypeItem !== null
            children: [sessionManager.authenticationTypeItem]
        }

        PlasmaComponents3.Label {
            id: notificationsLabel
            Layout.maximumWidth: sessionManager.boxWidth
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: sessionManager.notificationMessage
            visible: text.length > 0
            font.family: "KogniGear"
            font.pointSize: 11
            font.italic: true
            color: sessionManager.cyberWarning
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap

            SequentialAnimation {
                id: bounceAnimation
                loops: 1
                PropertyAnimation {
                    target: notificationsLabel
                    properties: "scale"
                    from: 1.0
                    to: 1.1
                    duration: Kirigami.Units.longDuration
                    easing.type: Easing.OutQuad
                }
                PropertyAnimation {
                    target: notificationsLabel
                    properties: "scale"
                    from: 1.1
                    to: 1.0
                    duration: Kirigami.Units.longDuration
                    easing.type: Easing.InQuad
                }
            }
        }

        ColumnLayout {
            id: innerLayout
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: sessionManager.boxWidth
            Layout.maximumWidth: sessionManager.boxWidth
            spacing: Math.round(16 * sessionManager.uiScale)

            // Sleek SDDM-style user box (borderless translucent cobalt glass)
            Item {
                id: userRow
                Layout.fillWidth: true
                Layout.preferredHeight: sessionManager.boxHeight

                Rectangle {
                    anchors.fill: parent
                    color: sessionManager.cyberCobalt
                    opacity: 0.2
                }

                Kirigami.Icon {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    isMask: true
                    source: "file:///usr/share/sddm/themes/sddm-astronaut-theme/Assets/User.svg"
                    color: sessionManager.cyberCyan
                }

                QQC2.Label {
                    anchors.centerIn: parent
                    width: parent.width - 64
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: kscreenlocker_userName
                    font.family: "KogniGear"
                    font.bold: true
                    font.pointSize: 12
                    color: sessionManager.cyberText
                }
            }

            // Sleek SDDM-style password box (1px subtle cyan focus border)
            Item {
                id: passwordRow
                Layout.fillWidth: true
                Layout.preferredHeight: sessionManager.boxHeight

                Rectangle {
                    anchors.fill: parent
                    color: sessionManager.cyberCobalt
                    opacity: 0.2
                }
                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.color: passwordBox.activeFocus ? Qt.rgba(0, 0.94, 1.0, 0.7) : "transparent"
                    border.width: 1
                }

                QQC2.TextField {
                    id: passwordBox
                    property bool showPassword: false

                    anchors.fill: parent
                    leftPadding: 38
                    rightPadding: 38
                    horizontalAlignment: TextInput.AlignHCenter
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: "KogniGear"
                    font.bold: true
                    font.pointSize: 12
                    color: sessionManager.cyberText
                    placeholderText: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:placeholder in text field", "Password")
                    placeholderTextColor: Qt.rgba(0.49, 0.83, 0.99, 0.8)
                    echoMode: showPassword ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "•"
                    focus: true
                    cursorVisible: visible
                    selectByMouse: true
                    text: PasswordSync.password

                    background: Item {}

                    onAccepted: {
                        if (sessionManager.lockScreenUiVisible) {
                            sessionManager.startLogin();
                        }
                    }

                    Connections {
                        target: root
                        function onClearPassword() {
                            passwordBox.forceActiveFocus();
                            passwordBox.text = "";
                            passwordBox.text = Qt.binding(() => PasswordSync.password);
                        }
                        function onNotificationRepeated() {
                            sessionManager.playHighlightAnimation();
                        }
                    }
                }

                QQC2.AbstractButton {
                    id: revealButton
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28
                    height: 28
                    hoverEnabled: true
                    onClicked: passwordBox.showPassword = !passwordBox.showPassword
                    Accessible.name: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Reveal password")

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        isMask: true
                        source: passwordBox.showPassword
                                ? "file:///usr/share/sddm/themes/sddm-astronaut-theme/Assets/Password.svg"
                                : "file:///usr/share/sddm/themes/sddm-astronaut-theme/Assets/Password2.svg"
                        color: revealButton.hovered ? sessionManager.cyberPlaceholder : sessionManager.cyberCyan
                    }
                }

                Binding {
                    target: PasswordSync
                    property: "password"
                    value: passwordBox.text
                }
            }

            // Sleek SDDM-style translucent Unlock button
            QQC2.Button {
                id: loginButton
                Layout.fillWidth: true
                Layout.preferredHeight: sessionManager.boxHeight
                hoverEnabled: true
                enabled: passwordBox.text.length > 0
                text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button accessible only", "Unlock")
                onClicked: sessionManager.startLogin()
                Keys.onEnterPressed: clicked()
                Keys.onReturnPressed: clicked()

                background: Rectangle {
                    color: sessionManager.cyberRoyal
                    opacity: !loginButton.enabled ? 0.2 : (loginButton.down ? 0.95 : (loginButton.hovered ? 0.9 : 0.78))
                    border.color: loginButton.enabled && (loginButton.hovered || loginButton.activeFocus) ? sessionManager.cyberCyan : "transparent"
                    border.width: 1
                }

                contentItem: QQC2.Label {
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: loginButton.text
                    font.family: "KogniGear"
                    font.bold: true
                    font.pointSize: 12
                    color: loginButton.enabled ? sessionManager.cyberText : sessionManager.cyberPlaceholder
                    opacity: loginButton.enabled ? 1.0 : 0.78
                }
            }

            component FailableLabel : PlasmaComponents3.Label {
                id: _failableLabel
                required property int kind
                required property string label

                visible: authenticator.authenticatorTypes & kind
                text: label
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignHCenter
                Layout.fillWidth: true
                color: sessionManager.cyberPlaceholder

                RejectPasswordAnimation {
                    id: _rejectAnimation
                    target: _failableLabel
                    onFinished: _timer.restart()
                }

                Connections {
                    target: authenticator
                    function onNoninteractiveError(kind, authenticator) {
                        if (kind & _failableLabel.kind) {
                            _failableLabel.text = Qt.binding(() => authenticator.errorMessage);
                            _rejectAnimation.start();
                        }
                    }
                }
                Timer {
                    id: _timer
                    interval: Kirigami.Units.humanMoment
                    onTriggered: {
                        _failableLabel.text = Qt.binding(() => _failableLabel.label);
                    }
                }
            }

            FailableLabel {
                kind: ScreenLocker.Authenticator.Fingerprint
                label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:usagetip", "(or scan your fingerprint on the reader)")
            }
            FailableLabel {
                kind: ScreenLocker.Authenticator.Smartcard
                label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:usagetip", "(or scan your smartcard)")
            }
        }

        Item {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: Math.round(18 * sessionManager.uiScale)
            implicitHeight: actionItemsLayout.implicitHeight
            implicitWidth: actionItemsLayout.implicitWidth
            GridLayout {
                id: actionItemsLayout
                anchors.centerIn: parent

                readonly property int spacing: Kirigami.Units.largeSpacing
                rowSpacing: spacing
                columnSpacing: spacing

                readonly property int buttonCount: visibleChildren.length
                readonly property int singleRowWidth: visibleChildren.length > 0 ? (visibleChildren[0].implicitWidth * buttonCount) + (spacing * (buttonCount - 1)) : 0
                columns: singleRowWidth < sessionManager.width ? Math.max(1, buttonCount) : Math.max(1, Math.ceil(buttonCount / 2))
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
