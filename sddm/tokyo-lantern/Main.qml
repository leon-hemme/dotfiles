// Tokyo Lantern login screen for SDDM (Qt6 greeter, Theme-API 2.0).
// Context objects provided by SDDM: sddm, userModel, sessionModel, config.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: c.bg

    Colors {
        id: c
        readonly property string font: "Noto Sans"
        readonly property string iconFont: "Symbols Nerd Font"
        readonly property color surfaceHover: Qt.tint(surface, Qt.rgba(white.r, white.g, white.b, 0.15))
    }

    property bool busy: false

    function login() {
        if (busy) return
        busy = true
        message.text = ""
        sddm.login(userBox.currentText, password.text, sessionBox.currentIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            busy = false
            password.text = ""
            message.text = "Wrong password"
            password.forceActiveFocus()
        }
        function onLoginSucceeded() { message.text = "" }
    }

    // ---------- background ----------
    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
    }
    Rectangle { anchors.fill: parent; color: c.bg_dark; opacity: 0.75 }

    // ---------- clock ----------
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: card.top
        anchors.bottomMargin: 40
        spacing: 4
        Text {
            id: time
            anchors.horizontalCenter: parent.horizontalCenter
            color: c.fg
            font { family: c.font; pixelSize: 96; weight: Font.Bold }
        }
        Text {
            id: date
            anchors.horizontalCenter: parent.horizontalCenter
            color: c.fg
            font { family: c.font; pixelSize: 22; weight: Font.Bold }
        }
        Timer {
            interval: 1000; running: true; repeat: true; triggeredOnStart: true
            onTriggered: {
                const now = new Date()
                time.text = Qt.formatTime(now, "HH:mm")
                date.text = Qt.formatDate(now, "dddd, d MMMM yyyy")
            }
        }
    }

    // ---------- reusable controls ----------
    component TnCombo: ComboBox {
        id: combo
        Layout.fillWidth: true
        implicitHeight: 44
        font { family: c.font; pixelSize: 16 }
        background: Rectangle {
            radius: 3
            color: combo.hovered ? c.surfaceHover : c.surface
            border.width: combo.visualFocus || combo.popup.visible ? 2 : 1
            border.color: combo.visualFocus || combo.popup.visible ? c.magenta : c.bg_hl
        }
        contentItem: Text {
            leftPadding: 12
            text: combo.displayText
            color: c.fg
            font: combo.font
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        indicator: Text {
            x: combo.width - width - 12
            anchors.verticalCenter: parent.verticalCenter
            text: "▾"
            color: c.muted
            font.pixelSize: 16
        }
        delegate: ItemDelegate {
            required property int index
            required property var model
            width: combo.width
            height: 40
            highlighted: combo.highlightedIndex === index
            contentItem: Text {
                text: model[combo.textRole]
                color: highlighted ? c.bg : c.fg
                font: combo.font
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle { color: highlighted ? c.magenta : c.surface }
        }
        popup: Popup {
            y: combo.height + 4
            width: combo.width
            padding: 1
            implicitHeight: Math.min(contentItem.implicitHeight + 2, 300)
            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: combo.popup.visible ? combo.delegateModel : null
                currentIndex: combo.highlightedIndex
            }
            background: Rectangle { color: c.surface; border.color: c.border; radius: 3 }
        }
    }

    component TnTextButton: AbstractButton {
        id: tb
        property string glyph: ""
        implicitHeight: 40
        leftPadding: 14
        rightPadding: 14
        implicitWidth: implicitContentWidth + leftPadding + rightPadding
        contentItem: Item {
            implicitWidth: row.implicitWidth
            implicitHeight: row.implicitHeight
            Row {
                id: row
                spacing: 8
                anchors.centerIn: parent
                Text {
                    width: 22
                    horizontalAlignment: Text.AlignHCenter
                    text: tb.glyph
                    color: tb.visualFocus ? c.magenta : (tb.hovered ? c.fg : c.fg_dim)
                    font { family: c.iconFont; pixelSize: 18 }
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: tb.text
                    color: tb.hovered || tb.visualFocus ? c.fg : c.fg_dim
                    font { family: c.font; pixelSize: 15 }
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
        background: Rectangle {
            radius: 3
            color: tb.hovered ? c.surfaceHover : c.surface
            border.width: tb.visualFocus ? 2 : 1
            border.color: tb.visualFocus ? c.magenta : c.bg_hl
        }
    }

    // ---------- login card ----------
    Rectangle {
        id: card
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 60
        width: 400
        height: form.implicitHeight + 64
        radius: 6
        color: Qt.rgba(c.bg.r, c.bg.g, c.bg.b, 0.92)
        border.color: c.bg_hl
        border.width: 1

        ColumnLayout {
            id: form
            anchors.fill: parent
            anchors.margins: 32
            spacing: 14

            Text {
                text: sddm.hostName
                visible: text !== ""
                color: c.muted
                font { family: c.font; pixelSize: 14; letterSpacing: 1 }
                Layout.alignment: Qt.AlignHCenter
            }

            TnCombo {
                id: userBox
                model: userModel
                textRole: "name"
                currentIndex: userModel.lastIndex
                KeyNavigation.tab: password
            }

            TextField {
                id: password
                Layout.fillWidth: true
                implicitHeight: 44
                focus: true
                echoMode: TextInput.Password
                passwordCharacter: "•"
                placeholderText: "Password"
                placeholderTextColor: c.muted
                color: c.fg
                selectionColor: c.blue
                selectedTextColor: c.bg
                leftPadding: 12
                font { family: c.font; pixelSize: 16 }
                enabled: !root.busy
                background: Rectangle {
                    radius: 3
                    color: c.surface
                    border.width: password.activeFocus ? 2 : 1
                    border.color: message.text !== "" ? c.red : keyboard.capsLock ? c.yellow : password.activeFocus ? c.magenta : c.bg_hl
                }
                onAccepted: root.login()
                Keys.onEscapePressed: text = ""
                KeyNavigation.tab: sessionBox
                Component.onCompleted: forceActiveFocus()
            }

            Text {
                id: message
                Layout.alignment: Qt.AlignHCenter
                color: c.red
                font { family: c.font; pixelSize: 14 }
                visible: text !== ""
            }

            // hint instead of a login button, as on hyprlock
            Text {
                text: root.busy ? "Logging in…" : "Press Enter to log in"
                color: c.muted
                font { family: c.font; pixelSize: 14 }
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    // ---------- Caps Lock, below the card as on hyprlock ----------
    Row {
        anchors { horizontalCenter: parent.horizontalCenter; top: card.bottom; topMargin: 14 }
        spacing: 8
        visible: keyboard.capsLock
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "󰘲"
            color: c.yellow
            font { family: c.iconFont; pixelSize: 16 }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Caps Lock is on"
            color: c.fg
            font { family: c.font; pixelSize: 16 }
        }
    }

    // ---------- bottom bar: session (left), power (right) ----------
    RowLayout {
        anchors { left: parent.left; bottom: parent.bottom; margins: 24 }
        spacing: 10
        Text {
            text: ""   // nf-fa-window_maximize
            color: c.fg
            font { family: c.iconFont; pixelSize: 18 }
        }
        TnCombo {
            id: sessionBox
            Layout.fillWidth: false
            Layout.preferredWidth: 240
            model: sessionModel
            textRole: "name"
            currentIndex: sessionModel.lastIndex
            KeyNavigation.tab: suspendButton
        }
    }

    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
        spacing: 6
        TnTextButton {
            id: suspendButton
            glyph: ""   // moon
            text: "Suspend"
            visible: sddm.canSuspend
            onClicked: sddm.suspend()
            KeyNavigation.tab: rebootButton
        }
        TnTextButton {
            id: rebootButton
            glyph: ""   // refresh
            text: "Reboot"
            visible: sddm.canReboot
            onClicked: sddm.reboot()
            KeyNavigation.tab: powerButton
        }
        TnTextButton {
            id: powerButton
            glyph: ""   // power-off
            text: "Shut down"
            visible: sddm.canPowerOff
            onClicked: sddm.powerOff()
            KeyNavigation.tab: userBox
        }
    }
}
