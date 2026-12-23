import QtQuick

Item {
    id: sw

    property bool checked: false
    signal toggled(bool value)

    width: 50
    height: 30
    opacity: enabled ? 1.0 : 0.5

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: sw.checked ? "#34c759" : "#48484a"
        Behavior on color { ColorAnimation { duration: 180 } }
    }

    Rectangle {
        id: knob
        width: 26; height: 26; radius: 13
        y: 2
        x: sw.checked ? sw.width - width - 2 : 2
        color: "white"
        scale: ma.pressed ? 1.1 : 1.0
        Behavior on x { SpringAnimation { spring: 5; damping: 0.45; epsilon: 0.2 } }
        Behavior on scale { NumberAnimation { duration: 120 } }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.toggled(!sw.checked)
    }
}
