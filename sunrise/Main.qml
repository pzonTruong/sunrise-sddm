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
    FontLoader { id: terminalFont; source: "VT323-Regular.ttf" }
    readonly property string mono: terminalFont.status === FontLoader.Ready ? terminalFont.name : "monospace"
    property color rose: "#ff9cb8"
    property color ice: "#8ce9ee"
    Rectangle { anchors.fill: parent; color: "#24101938" }

    component Action: Button {
        font.family: root.mono
        font.pixelSize: 20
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
        color: "#b813102b"
        transformOrigin: Item.Left
        scale: Math.min(1.4, Math.max(0.82, root.width / 1400), (root.height-32)/height, (root.width-32)/width)
        x: Math.max(16, root.width * 0.20 - width * scale / 2)
        anchors.verticalCenter: parent.verticalCenter
        // Faint CRT lines stay behind the controls.
        Repeater {
            model: 75
            Rectangle { y: index * 4; width: 340; height: 1; color: "#13050020" }
        }
        Row {
            Repeater {
                model: [root.ice, "#ada4f6", root.rose, "#ffbb93", "#ffe1a8"]
                Rectangle { width: 68; height: 4; color: modelData }
            }
        }
        Row {
            id: clock
            x: 28; y: 32; spacing: 6
            readonly property string time: Qt.formatTime(root.now, "HH:mm")
            // Each row is a five-bit mask, leftmost pixel first.
            readonly property var digits: [
                [14,17,19,21,25,17,14], [4,12,4,4,4,4,14],
                [14,17,1,2,4,8,31], [30,1,1,14,1,1,30],
                [2,6,10,18,31,2,2], [31,16,16,30,1,1,30],
                [14,16,16,30,17,17,14], [31,1,2,4,8,8,8],
                [14,17,17,14,17,17,14], [14,17,17,15,1,1,14]
            ]
            Repeater {
                model: 5
                Item {
                    id: digit
                    readonly property bool dots: index === 2
                    readonly property var rows: dots ? [0,0,16,0,16,0,0] : clock.digits[Number(clock.time[index])]
                    width: dots ? 6 : 30
                    height: 42
                    Repeater {
                        model: 35
                        Rectangle {
                            x: index % 5 * 6
                            y: Math.floor(index / 5) * 6
                            width: 6; height: 6
                            visible: (digit.rows[Math.floor(index / 5)] & (16 >> (index % 5))) !== 0
                            color: digit.dots ? root.rose : "#ffe6c1"
                        }
                    }
                }
            }
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 28
            y: 27
            text: Qt.formatDate(root.now, "ddd\ndd MMM").toUpperCase()
            horizontalAlignment: Text.AlignRight
            font.family: root.mono
            font.letterSpacing: 1
            font.pixelSize: 24
            color: root.ice
        }
        component Field: TextField {
            x: 28; width: 284; height: 44
            leftPadding: 32
            font.family: root.mono
            font.pixelSize: 24
            color: "white"
            placeholderTextColor: "#e1e6f3"
            background: Rectangle {
                color: "#55080620"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: root.mono
                    font.pixelSize: 24
                    text: ">"
                    color: parent.parent.activeFocus ? root.rose : root.ice
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width; height: 1
                    color: parent.parent.activeFocus ? root.rose : "#9aa8be"
                }
            }
        }
        Field {
            id: account
            y: 100
            placeholderText: "Username"
            Accessible.name: "Username"
            text: userModel.lastUser
            onAccepted: password.forceActiveFocus()
            onTextEdited: password.clear()
        }
        Field {
            id: password
            y: 156
            placeholderText: "Password"
            Accessible.name: "Password"
            rightPadding: 44
            echoMode: TextInput.Password
            onAccepted: root.login()
        }
        Action {
            x: 272; y: 157; width: 40; height: 40
            text: "→"
            font.pixelSize: 24
            Accessible.name: "Sign in"
            ToolTip.visible: hovered
            ToolTip.text: "Sign in"
            onClicked: root.login()
        }
        Text {
            id: status
            x: 28; y: 204
            color: root.rose
            font.family: root.mono
            font.pixelSize: 20
        }
        ComboBox {
            id: session
            x: 28; y: 240; width: 190; height: 36
            model: sessionModel
            textRole: "name"
            currentIndex: Math.max(0, sessionModel.lastIndex)
            Accessible.name: "Session"
            font.family: root.mono
            font.pixelSize: 20
            palette.text: "white"
            palette.windowText: "white"
            palette.window: root.ink
            palette.base: root.ink
            palette.highlight: "#465478"
            palette.highlightedText: "white"
            leftPadding: 0
            rightPadding: 18
            contentItem: Text {
                text: session.displayText.toUpperCase()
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
                font.family: "JetBrainsMono Nerd Font"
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
                font.family: "JetBrainsMono Nerd Font"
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
