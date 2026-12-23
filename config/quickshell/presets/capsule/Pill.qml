import QtQuick

Rectangle {
    id: p
    property var cap
    property bool active: false
    property bool round: false
    default property alias content: row.data
    property alias spacing: row.spacing
    signal clicked()
    signal wheel(int dir)

    implicitHeight: 30
    implicitWidth: round ? implicitHeight : row.implicitWidth + 26
    radius: height / 2
    color: active ? "#f2f2f2" : ma.containsMouse ? "#40000000" : "#73000000"
    border.width: 1
    border.color: active ? "#f2f2f2" : ma.containsMouse ? "#a6ffffff" : cap.line
    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }
    scale: ma.pressed ? 0.93 : ma.containsMouse ? 1.05 : 1
    Behavior on scale { SpringAnimation { spring: 5; damping: 0.28; epsilon: 0.002 } }
    property color ink: active ? "#111111" : cap.fg
    Behavior on ink { ColorAnimation { duration: 140 } }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: p.clicked()
        onWheel: w => p.wheel(w.angleDelta.y > 0 ? 1 : -1)
    }
}
