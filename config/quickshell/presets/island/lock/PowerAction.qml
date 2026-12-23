import QtQuick

Item {
    id: a

    property string icon: "power"
    property string label: ""
    property bool confirm: true
    property bool shown: true
    property real s: 1
    property string fontFamily: "monospace"
    property color danger: "#ff453a"

    property bool armed: false
    signal triggered()

    width: 78 * s
    height: 84 * s

    onShownChanged: if (!shown) { armed = false; rst.stop(); }

    Timer { id: rst; interval: 2500; onTriggered: a.armed = false }

    function press() {
        if (!confirm) { triggered(); return; }
        if (armed) { armed = false; rst.stop(); triggered(); }
        else { armed = true; rst.restart(); }
    }

    Rectangle {
        id: disc
        width: 52 * a.s
        height: width
        radius: width / 2
        anchors.horizontalCenter: parent.horizontalCenter
        color: a.armed ? a.danger
             : ma.pressed ? "#40ffffff"
             : ma.containsMouse ? "#2effffff" : "#1affffff"
        scale: ma.pressed ? 0.88 : (ma.containsMouse ? 1.06 : 1.0)
        Behavior on color { ColorAnimation { duration: 130 } }
        Behavior on scale { SpringAnimation { spring: 6; damping: 0.4; epsilon: 0.005 } }

        UiIcon {
            anchors.centerIn: parent
            name: a.icon
            size: 24 * a.s
            color: "white"
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: a.press()
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: disc.bottom
        anchors.topMargin: 9 * a.s
        text: a.armed ? "Confirm" : a.label
        color: a.armed ? a.danger : "#b3ffffff"
        font.family: a.fontFamily
        font.pixelSize: 12 * a.s
        Behavior on color { ColorAnimation { duration: 130 } }
    }
}
