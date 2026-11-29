/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>
    SPDX-FileCopyrightText: 2026 Kristen McWilliam <kristen@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects

import org.kde.plasma.clock as PlasmaClock
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.private.accessibility
import org.kde.plasma.workspace.components as PW
import org.kde.plasma.workspace.keyboardlayout as Keyboards
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.kirigami as Kirigami
import org.kde.kscreenlocker as ScreenLocker
import org.kde.ki18n

import org.kde.plasma.private.sessions
import org.kde.breeze.components

Item {
    id: lockScreenUi

    readonly property bool softwareRendering: GraphicsInfo.api === GraphicsInfo.Software
    property bool expectingPrompt: false
    property bool showPrompt: false
    property string pendingPassword

    readonly property color cyberCyan: "#00F0FF"
    readonly property color cyberSky: "#38bdf8"
    readonly property color cyberBlue: "#60a5fa"
    readonly property color cyberLightBlue: "#7dd3fc"
    readonly property color cyberCobalt: "#1d4ed8"
    readonly property color cyberNavy: "#060b16"
    readonly property color cyberText: "#e0f7ff"

    function handleMessage(msg) {
        if (!root.notification) {
            root.notification += msg;
        } else if (root.notification.includes(msg)) {
            root.notificationRepeated();
        } else {
            root.notification += "\n" + msg;
        }
        lockScreenRoot.uiVisible = true;
    }

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
    Kirigami.Theme.backgroundColor: "#0b111e"
    Kirigami.Theme.textColor: "#e0f7ff"
    Kirigami.Theme.highlightColor: "#00F0FF"

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0) {
                return;
            }
            const msg = i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "Unlocking failed");
            lockScreenUi.handleMessage(msg);
            root.clearPassword();
            authenticator.startAuthenticating();
            notificationRemoveTimer.restart();
            rejectPasswordAnimation.start();
        }

        function onSucceeded() {
            authenticator.stopAuthenticating();

            if (!lockScreenUi.expectingPrompt || authenticator.hadPrompt) {
                Qt.quit();
            } else {
                mainStack.replace(null, Qt.resolvedUrl("NoPasswordUnlock.qml"),
                    {
                        userListModel: users
                    },
                    StackView.Immediate,
                );
                mainStack.forceActiveFocus();
            }
        }

        function onInfoMessageChanged() {
            lockScreenUi.handleMessage(authenticator.infoMessage);
        }

        function onErrorMessageChanged() {
            lockScreenUi.handleMessage(authenticator.errorMessage);
        }

        function onPromptChanged() {
            lockScreenUi.handleMessage(authenticator.prompt);
        }

        function onPromptForSecretChanged() {
            mainBlock.showPassword = false;
            if (activeScreenMonitor.active) {
                mainBlock.mainPasswordBox.forceActiveFocus();
            }
            if (lockScreenUi.showPrompt) {
                lockScreenUi.handleMessage(authenticator.promptForSecret);
            }
        }

        function onInPasswordDelayChanged() {
            if (!authenticator.inPasswordDelay && lockScreenUi.pendingPassword.length > 0) {
                const pwd = lockScreenUi.pendingPassword;
                lockScreenUi.pendingPassword = "";
                mainBlock.enabled = true;
                authenticator.respond(pwd);
            }
        }
    }

    SessionManagement {
        id: sessionManagement
    }

    AccessibilityStatus {
        id: accessibilityStatus
    }

    KeyboardIndicator.KeyState {
        id: capsLockState
        key: Qt.Key_CapsLock
    }

    Connections {
        target: sessionManagement
        function onAboutToSuspend() {
            root.clearPassword();
        }
    }

    RejectPasswordAnimation {
        id: rejectPasswordAnimation
        target: mainBlock
    }

    PlasmaClock.Clock {
        id: timeSource
        trackSeconds: false
    }

    // Monochrome cyan/blue action button (ignores colorful icon-theme overrides)
    component CyberActionButton : AbstractButton {
        id: actionBtn
        property string symbolSource: ""

        hoverEnabled: true
        focusPolicy: Qt.TabFocus
        implicitWidth: Math.max(btnCol.implicitWidth + 16, 72)
        implicitHeight: btnCol.implicitHeight + 12

        opacity: actionBtn.activeFocus || actionBtn.hovered ? 1.0 : 0.78
        Behavior on opacity {
            OpacityAnimator {
                duration: Kirigami.Units.shortDuration
            }
        }

        background: Rectangle {
            color: actionBtn.activeFocus || actionBtn.hovered ? lockScreenUi.cyberCobalt : "transparent"
            opacity: actionBtn.down ? 0.35 : (actionBtn.activeFocus || actionBtn.hovered ? 0.22 : 0)
            border.color: actionBtn.activeFocus || actionBtn.hovered ? lockScreenUi.cyberCyan : "transparent"
            border.width: 1
        }

        contentItem: Column {
            id: btnCol
            spacing: 6
            anchors.centerIn: parent

            Kirigami.Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 26
                height: 26
                source: actionBtn.symbolSource
                isMask: true
                color: actionBtn.activeFocus || actionBtn.hovered ? lockScreenUi.cyberCyan : lockScreenUi.cyberSky
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: actionBtn.text.replace(/&/g, "")
                font.family: "KogniGear"
                font.pointSize: 10
                color: actionBtn.activeFocus || actionBtn.hovered ? lockScreenUi.cyberCyan : lockScreenUi.cyberLightBlue
                renderType: Text.NativeRendering
            }
        }

        Keys.onReturnPressed: clicked()
        Keys.onEnterPressed: clicked()
    }

    MouseArea {
        id: lockScreenRoot

        readonly property real uiScale: Math.max(0.6, height / 1080.0)
        property bool uiVisible: false
        property bool seenPositionChange: false
        property bool blockUI: containsMouse && (mainStack.depth > 1 || mainBlock.mainPasswordBox.text.length > 0 || Keyboards.KWinVirtualKeyboard.visible)

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: uiVisible ? Qt.ArrowCursor : Qt.BlankCursor
        drag.filterChildren: true
        onPressed: uiVisible = true
        onPositionChanged: {
            if (seenPositionChange) {
                uiVisible = true;
            }
            seenPositionChange = true;
        }
        onUiVisibleChanged: {
            if (uiVisible) {
                if (Window.window) {
                    Window.window.requestActivate();
                }
                mainBlock.mainPasswordBox.forceActiveFocus();
            }

            if (blockUI) {
                fadeoutTimer.running = false;
            } else if (uiVisible) {
                fadeoutTimer.restart();
            }
            authenticator.startAuthenticating();
        }

        Timer {
            interval: 1000
            running: !authenticator.unlocked && parent.uiVisible
            repeat: true
            onTriggered: authenticator.startAuthenticating()
        }

        onBlockUIChanged: {
            if (blockUI) {
                fadeoutTimer.running = false;
                uiVisible = true;
            } else {
                fadeoutTimer.restart();
            }
        }

        // Multi-monitor: only the active monitor shows the prompt and holds focus
        ScreenLocker.ActiveScreenMonitor {
            id: activeScreenMonitor
            lockscreenState: ScreenLocker.LockscreenState
            window: lockScreenRoot.Window.window
            onActiveChanged: {
                if (active) {
                    lockScreenRoot.uiVisible = true;
                    if (lockScreenRoot.Window.window) {
                        lockScreenRoot.Window.window.requestActivate();
                    }
                    mainBlock.mainPasswordBox.forceActiveFocus();
                } else {
                    lockScreenRoot.uiVisible = false;
                }
            }
        }

        Keys.onEscapePressed: {
            if (uiVisible) {
                uiVisible = false;
                if (Keyboards.KWinVirtualKeyboard.visible) {
                    Keyboards.KWinVirtualKeyboard.active = false;
                }
                root.clearPassword();
            }
        }

        Keys.onPressed: event => {
            const wasHidden = !mainStack.visible;
            uiVisible = true;
            if (wasHidden && event.text.length > 0
                    && !(event.modifiers & Qt.ControlModifier)
                    && !(event.modifiers & Qt.AltModifier)
                    && event.key !== Qt.Key_Escape
                    && event.key !== Qt.Key_Return
                    && event.key !== Qt.Key_Enter
                    && event.key !== Qt.Key_Backspace
                    && event.key !== Qt.Key_Tab
                    && event.key !== Qt.Key_Backtab) {
                mainBlock.mainPasswordBox.text += event.text;
                mainBlock.mainPasswordBox.cursorPosition = mainBlock.mainPasswordBox.text.length;
                event.accepted = true;
                return;
            }
            event.accepted = false;
        }

        Timer {
            id: fadeoutTimer
            interval: 10000
            onTriggered: {
                if (!lockScreenRoot.blockUI) {
                    mainBlock.mainPasswordBox.showPassword = false;
                    lockScreenRoot.uiVisible = false;
                }
            }
        }

        Timer {
            id: notificationRemoveTimer
            interval: 3000
            onTriggered: root.notification = ""
        }

        PropertyAnimation {
            id: launchAnimation
            target: lockScreenRoot
            property: "opacity"
            from: 0
            to: 1
            duration: Kirigami.Units.veryLongDuration * 2
        }

        Component.onCompleted: {
            launchAnimation.start();
            Qt.callLater(() => {
                if (activeScreenMonitor.active) {
                    lockScreenRoot.uiVisible = true;
                    if (Window.window) {
                        Window.window.requestActivate();
                    }
                    mainBlock.mainPasswordBox.forceActiveFocus();
                    fadeoutTimer.restart();
                    authenticator.startAuthenticating();
                }
            });
        }

        // Seamless centered partial blur matching SDDM cyberpunk_blue.conf
        Item {
            id: centerGlassPanel
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(Math.max(parent.width / 2.5, 420), parent.width)

            property Item localWallpaper: null
            function resolveLocalWallpaper() {
                const win = centerGlassPanel.Window.window;
                if (!win) {
                    localWallpaper = null;
                    return;
                }
                if (typeof wallpaper !== "undefined" && wallpaper && wallpaper.Window.window === win) {
                    localWallpaper = wallpaper;
                    return;
                }
                const parentItem = root.parent;
                if (parentItem && parentItem.children) {
                    for (let i = 0; i < parentItem.children.length; i++) {
                        const child = parentItem.children[i];
                        if (child && child !== root && child.Window.window === win) {
                            localWallpaper = child;
                            return;
                        }
                    }
                }
                localWallpaper = null;
            }

            Connections {
                target: centerGlassPanel.Window
                function onWindowChanged() {
                    Qt.callLater(centerGlassPanel.resolveLocalWallpaper);
                }
            }
            Component.onCompleted: Qt.callLater(centerGlassPanel.resolveLocalWallpaper)

            ShaderEffectSource {
                id: blurMask
                anchors.fill: parent
                sourceItem: centerGlassPanel.localWallpaper
                sourceRect: Qt.rect(centerGlassPanel.x, centerGlassPanel.y, centerGlassPanel.width, centerGlassPanel.height)
                visible: false
                live: true
            }

            FastBlur {
                id: centerBlur
                anchors.fill: parent
                source: blurMask
                radius: 10
                visible: !lockScreenUi.softwareRendering && centerGlassPanel.localWallpaper !== null && opacity > 0
                opacity: lockScreenRoot.uiVisible ? 1 : 0
                Behavior on opacity {
                    OpacityAnimator {
                        duration: Kirigami.Units.veryLongDuration
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            Rectangle {
                id: formBackground
                anchors.fill: parent
                color: lockScreenUi.cyberNavy
                opacity: lockScreenRoot.uiVisible ? (centerGlassPanel.localWallpaper !== null ? 0.32 : 0.44) : 0
                Behavior on opacity {
                    OpacityAnimator {
                        duration: Kirigami.Units.veryLongDuration
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }

        // Clock & header scaled to match SDDM cyberpunk_blue.conf
        Column {
            id: clockBlock
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Math.round(lockScreenRoot.height * 0.115)
            spacing: Math.round(4 * lockScreenRoot.uiScale)

            readonly property bool showClockNow: config.alwaysShowClock && (!config.hideClockWhenIdle || lockScreenRoot.uiVisible)
            visible: opacity > 0
            opacity: showClockNow ? 1 : 0
            Behavior on opacity {
                OpacityAnimator {
                    duration: Kirigami.Units.veryLongDuration
                    easing.type: Easing.InOutQuad
                }
            }

            Label {
                id: headerLabel
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Loading ..."
                font.family: "KogniGear"
                font.pointSize: Math.max(16, Math.round(30 * lockScreenRoot.uiScale))
                color: lockScreenUi.cyberSky
                renderType: Text.NativeRendering
            }

            Label {
                id: timeLabel
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(timeSource.dateTime, "HH:mm")
                font.family: "KogniGear"
                font.bold: true
                font.pointSize: Math.max(48, Math.round(92 * lockScreenRoot.uiScale))
                color: lockScreenUi.cyberCyan
                renderType: Text.NativeRendering
            }

            Label {
                id: dateLabel
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(timeSource.dateTime, "M/dd yyyy")
                font.family: "KogniGear"
                font.bold: true
                font.pointSize: Math.max(15, Math.round(22 * lockScreenRoot.uiScale))
                color: lockScreenUi.cyberBlue
                renderType: Text.NativeRendering
            }
        }

        DropShadow {
            id: clockShadow
            anchors.fill: clockBlock
            source: clockBlock
            visible: !lockScreenUi.softwareRendering && clockBlock.visible
            opacity: clockBlock.opacity * 0.85
            radius: 6
            samples: 13
            spread: 0.2
            color: Qt.rgba(0, 0, 0, 0.85)
        }

        ListModel {
            id: users
            Component.onCompleted: {
                users.append({
                    name: kscreenlocker_userName,
                    realName: kscreenlocker_userName,
                    icon: kscreenlocker_userImage !== ""
                          ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/")
                          : "",
                });
            }
        }

        StackView {
            id: mainStack
            anchors {
                left: centerGlassPanel.left
                right: centerGlassPanel.right
                top: clockBlock.bottom
                bottom: footer.top
                topMargin: Math.round(lockScreenRoot.height * 0.03)
            }
            focus: true
            visible: opacity > 0
            opacity: lockScreenRoot.uiVisible ? 1 : 0
            Behavior on opacity {
                OpacityAnimator {
                    duration: Kirigami.Units.veryLongDuration
                    easing.type: Easing.InOutQuad
                }
            }

            initialItem: MainBlock {
                id: mainBlock
                lockScreenUiVisible: lockScreenRoot.uiVisible
                uiScale: lockScreenRoot.uiScale
                userListModel: users

                StackView.onStatusChanged: {
                    if (StackView.status === StackView.Activating) {
                        mainPasswordBox.clear();
                        if (activeScreenMonitor.active) {
                            mainPasswordBox.forceActiveFocus();
                        }
                        root.notification = "";
                    }
                }

                authenticationTypeItem: RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    visible: authenticationTypeRepeater.count > 1

                    Repeater {
                        id: authenticationTypeRepeater
                        model: ScreenLocker.AuthenticatorModel

                        delegate: PlasmaComponents3.Button {
                            required property int type
                            required property string iconName
                            required property bool passwordField
                            required property bool expectingPrompt
                            required property string tooltip
                            required property bool showPrompt
                            required property bool functional

                            onFunctionalChanged: {
                                if (functional) {
                                    return;
                                }
                                root.notification = "";
                                mainBlock.passwordInputVisible = false;
                                lockScreenUi.handleMessage(KI18n.i18ndc(
                                    "plasma_shell_org.kde.plasma.desktop",
                                    "@info:status",
                                    "This authentication method is not functioning correctly. Please try another method, and check your system configuration."));
                            }

                            enabled: functional
                            icon.name: iconName
                            icon.color: functional ? lockScreenUi.cyberCyan : "#fde047"
                            checked: authenticator.authenticator === type
                            onClicked: {
                                authenticator.authenticator = type;
                                root.notification = "";
                                mainBlock.passwordInputVisible = passwordField;
                                lockScreenUi.expectingPrompt = expectingPrompt;
                                lockScreenUi.showPrompt = showPrompt;
                            }

                            PlasmaComponents3.ToolTip.text: tooltip
                            PlasmaComponents3.ToolTip.delay: Kirigami.Units.toolTipDelay
                            PlasmaComponents3.ToolTip.visible: hovered

                            Component.onCompleted: {
                                if (checked) {
                                    clicked();
                                }
                            }
                        }
                    }
                }

                notificationMessage: {
                    const parts = [];
                    if (capsLockState.locked) {
                        parts.push(i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "Caps Lock is on"));
                    }
                    if (accessibilityStatus.slowKeysEnabled) {
                        parts.push(i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "Slow Keys are enabled"));
                    }
                    if (root.notification) {
                        parts.push(root.notification);
                    }
                    return parts.join(" • ");
                }

                onPasswordResult: password => {
                    if (authenticator.inPasswordDelay) {
                        lockScreenUi.pendingPassword = password;
                        mainBlock.enabled = false;
                    } else {
                        authenticator.respond(password);
                    }
                }

                actionItems: [
                    CyberActionButton {
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                        text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Sleep")
                        symbolSource: "file:///usr/share/icons/breeze/actions/32/system-suspend-symbolic.svg"
                        onClicked: sessionManagement.suspend()
                        visible: sessionManagement.canSuspend
                    },
                    CyberActionButton {
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                        text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Hibernate")
                        symbolSource: "file:///usr/share/icons/breeze/actions/32/system-hibernate-symbolic.svg"
                        onClicked: sessionManagement.hibernate()
                        visible: sessionManagement.canHibernate
                    },
                    CyberActionButton {
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                        text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Switch User")
                        symbolSource: "file:///usr/share/icons/breeze/actions/32/system-switch-user-symbolic.svg"
                        onClicked: sessionManagement.switchUser()
                        visible: sessionManagement.canSwitchUser
                    }
                ]

                Loader {
                    Layout.topMargin: Kirigami.Units.smallSpacing
                    Layout.fillWidth: true
                    Layout.preferredHeight: item ? item.implicitHeight : 0
                    active: config.showMediaControls
                    source: "MediaControls.qml"
                }
            }
        }

        Loader {
            z: 2
            active: root.viewVisible
            source: "LockOsd.qml"
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
                bottomMargin: Kirigami.Units.gridUnit
            }
        }

        RowLayout {
            id: footer
            anchors {
                bottom: parent.bottom
                left: parent.left
                right: parent.right
                margins: Kirigami.Units.smallSpacing
            }
            spacing: Kirigami.Units.smallSpacing
            opacity: lockScreenRoot.uiVisible ? 0.82 : 0
            Behavior on opacity {
                OpacityAnimator {
                    duration: Kirigami.Units.veryLongDuration
                    easing.type: Easing.InOutQuad
                }
            }

            AbstractButton {
                id: virtualKeyboardButton

                focusPolicy: Qt.TabFocus
                hoverEnabled: true
                text: i18ndc("plasma_shell_org.kde.plasma.desktop", "Button to show/hide virtual keyboard", "Virtual Keyboard")
                implicitWidth: vkbRow.implicitWidth + 12
                implicitHeight: Math.max(vkbRow.implicitHeight + 8, 28)

                background: Rectangle {
                    color: virtualKeyboardButton.hovered || virtualKeyboardButton.activeFocus ? lockScreenUi.cyberCobalt : "transparent"
                    opacity: 0.2
                }

                contentItem: Row {
                    id: vkbRow
                    spacing: 6
                    anchors.centerIn: parent

                    Kirigami.Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        isMask: true
                        source: Keyboards.KWinVirtualKeyboard.visible
                                ? "file:///usr/share/icons/breeze/status/24/input-keyboard-virtual-on-symbolic.svg"
                                : "file:///usr/share/icons/breeze/status/24/input-keyboard-virtual-off-symbolic.svg"
                        color: virtualKeyboardButton.hovered ? lockScreenUi.cyberCyan : lockScreenUi.cyberSky
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: virtualKeyboardButton.text
                        font.family: "KogniGear"
                        font.pointSize: 10
                        color: virtualKeyboardButton.hovered ? lockScreenUi.cyberCyan : lockScreenUi.cyberLightBlue
                        renderType: Text.NativeRendering
                    }
                }

                onClicked: {
                    if (Keyboards.KWinVirtualKeyboard.visible) {
                        Keyboards.KWinVirtualKeyboard.active = false;
                    } else {
                        mainBlock.mainPasswordBox.forceActiveFocus();
                        Keyboards.KWinVirtualKeyboard.forceActivate();
                    }
                }

                Layout.fillHeight: true
                containmentMask: Item {
                    parent: virtualKeyboardButton
                    anchors.fill: parent
                    anchors.leftMargin: -footer.anchors.margins
                    anchors.bottomMargin: -footer.anchors.margins
                }
            }

            PlasmaComponents3.ToolButton {
                id: keyboardButton

                focusPolicy: Qt.TabFocus
                Accessible.description: i18ndc("plasma_shell_org.kde.plasma.desktop", "Button to change keyboard layout", "Switch layout")
                icon.source: "file:///usr/share/icons/breeze/devices/24/input-keyboard-virtual-symbolic.svg"
                icon.color: hovered ? lockScreenUi.cyberCyan : lockScreenUi.cyberSky
                palette.buttonText: hovered ? lockScreenUi.cyberCyan : lockScreenUi.cyberLightBlue

                PW.KeyboardLayoutSwitcher {
                    id: keyboardLayoutSwitcher
                    anchors.fill: parent
                    acceptedButtons: Qt.NoButton
                }

                text: keyboardLayoutSwitcher.layoutNames.longName
                onClicked: keyboardLayoutSwitcher.keyboardLayout.switchToNextLayout()

                visible: keyboardLayoutSwitcher.hasMultipleKeyboardLayouts

                Layout.fillHeight: true
                containmentMask: Item {
                    parent: keyboardButton
                    anchors.fill: parent
                    anchors.leftMargin: virtualKeyboardButton.visible ? 0 : -footer.anchors.margins
                    anchors.bottomMargin: -footer.anchors.margins
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Battery {
                Kirigami.Theme.textColor: lockScreenUi.cyberLightBlue
            }
        }
    }
}
