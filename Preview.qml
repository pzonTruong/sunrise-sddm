import QtQuick
import "sunrise"
Window {
    width: 1324
    height: 746
    visible: true
    property QtObject userModel: QtObject { property string lastUser: "guest" }
    property ListModel sessionModel: ListModel {
        property int lastIndex: 0
        ListElement { name: "Hyprland" }
    }
    property QtObject sddm: QtObject {
        signal loginFailed()
        property bool canReboot: true
        property bool canPowerOff: true
    }
    Main { id: screen; anchors.fill: parent }
    Timer {
        running: true
        interval: 500
        onTriggered: screen.grabToImage(function(result) {
            result.saveToFile("preview.png")
            Qt.exit(0)
        })
    }
}
