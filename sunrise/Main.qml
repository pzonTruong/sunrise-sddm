import QtQuick
import QtQuick.Controls.Basic

Rectangle {
    id: root
    color: "#101629"
    property color ink: "#101629"
    property bool busy: false
    property date now: new Date()
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.now = new Date()
    }
    Image {
        anchors.fill: parent
        source: "ichika_sunrise.png"
        fillMode: Image.PreserveAspectCrop
        clip: true
    }
    function login() {
        if (busy || !account.text.trim() || session.currentIndex < 0) return
        busy = true
        status.text = "Signing in…"
        sddm.login(account.text.trim(), password.text, session.currentIndex)
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            status.text = "Sign-in failed. Try again."
            password.clear()
            password.forceActiveFocus()
        }
    }
    property string mono: "JetBrainsMono Nerd Font"
    property color rose: "#ffa0b2"
    property color ice: "#90dbfa"
    Rectangle { anchors.fill: parent; color: "#24101938" }

    component Action: Button {
        font.family: root.mono
        font.pixelSize: 13
        contentItem: Text {
            text: parent.text
            font: parent.font
            color: parent.hovered || parent.visualFocus ? root.rose : "#ccd4e6"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle { color: parent.down ? "#34405a" : "transparent" }
    }
    Rectangle {
        width: 340
        height: 302
        color: "#b8101629"
        transformOrigin: Item.Left
        scale: Math.min(1.4, Math.max(0.82, root.width / 1400), (root.height-32)/height, (root.width-32)/width)
        x: Math.max(16, root.width * 0.20 - width * scale / 2)
        anchors.verticalCenter: parent.verticalCenter
        Text {
            x: 28; y: 17
            text: Qt.formatTime(root.now, "HH:mm")
            font.family: root.mono
            font.pixelSize: 46
            color: "#fff3ec"
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 28
            y: 47
            text: Qt.formatDate(root.now, "ddd dd MMM").toUpperCase()
            font.family: root.mono
            font.pixelSize: 14
            color: root.ice
        }
        component Field: TextField {
            x: 28; width: 284; height: 44
            leftPadding: 0
            font.family: root.mono
            font.pixelSize: 16
            color: "white"
            placeholderTextColor: "#e1e6f3"
            background: Item {
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width; height: 1
                    color: parent.parent.activeFocus ? root.rose : "#9aa8be"
                }
            }
        }
        Field {
            id: account
            y: 92
            placeholderText: "Username"
            Accessible.name: "Username"
            text: userModel.lastUser
            onAccepted: password.forceActiveFocus()
            onTextEdited: password.clear()
        }
        Field {
            id: password
            y: 148
            placeholderText: "Password"
            Accessible.name: "Password"
            rightPadding: 44
            echoMode: TextInput.Password
            onAccepted: root.login()
        }
        Action {
            x: 272; y: 149; width: 40; height: 40
            text: "→"
            font.pixelSize: 24
            Accessible.name: "Sign in"
            ToolTip.visible: hovered
            ToolTip.text: "Sign in"
            onClicked: root.login()
        }
        Text {
            id: status
            x: 28; y: 201
            color: root.rose
            font.family: root.mono
            font.pixelSize: 13
        }
        ComboBox {
            id: session
            x: 28; y: 240; width: 120; height: 36
            model: sessionModel
            textRole: "name"
            currentIndex: Math.max(0, sessionModel.lastIndex)
            Accessible.name: "Session"
            font.family: root.mono
            font.pixelSize: 13
            palette.text: "white"
            palette.windowText: "white"
            palette.window: root.ink
            palette.base: root.ink
            palette.highlight: "#465478"
            palette.highlightedText: "white"
            leftPadding: 0
            rightPadding: 18
            contentItem: Text {
                text: session.displayText
                font: session.font
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
                color: session.visualFocus || session.hovered ? root.rose : root.ice
            }
            indicator: Text {
                x: Math.min(session.contentItem.implicitWidth + 6, session.width - 16)
                anchors.verticalCenter: parent.verticalCenter
                text: "▾"
                color: root.ice
            }
            background: Item {}
            popup.width: 284
        }
        Row {
            x: 232; y: 240; spacing: 4
            Action {
                width: 38; height: 36
                visible: sddm.canReboot
                text: "\uf01e"
                font.pixelSize: 18
                Accessible.name: "Restart"
                ToolTip.text: "Restart"
                ToolTip.visible: hovered || visualFocus
                onClicked: sddm.reboot()
            }
            Action {
                width: 38; height: 36
                visible: sddm.canPowerOff
                text: "\uf011"
                font.pixelSize: 18
                Accessible.name: "Shut down"
                ToolTip.text: "Shut down"
                ToolTip.visible: hovered || visualFocus
                onClicked: sddm.powerOff()
            }
        }
    }
    Component.onCompleted: (account.text ? password : account).forceActiveFocus()
}
