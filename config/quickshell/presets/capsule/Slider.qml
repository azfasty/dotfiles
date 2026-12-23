import QtQuick

Item {
    id: s
    property real value: 0
    property color fill: "#f2f2f2"
    property color track: "#26ffffff"
    property real thickness: 6
    property bool dragging: ma.pressed
    property real shown: dragging ? dragValue : value
    Behavior on shown { enabled: !s.dragging; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    property real dragValue: 0
    signal moved(real v)
    signal committed(real v)

    implicitHeight: 22
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width; height: s.thickness; radius: height / 2
        color: s.track
        Rectangle {
            width: Math.max(height, parent.width * Math.max(0, Math.min(1, s.shown)))
            height: parent.height; radius: height / 2
            color: s.fill
        }
    }
    Rectangle {
        x: Math.max(0, Math.min(s.width - width, s.width * s.shown - width / 2))
        anchors.verticalCenter: parent.verticalCenter
        width: s.dragging || ma.containsMouse ? 14 : 0; height: width; radius: width / 2
        color: s.fill
        Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        function frac(x) { return Math.max(0, Math.min(1, (x - 4) / s.width)) }
        onPressed: m => { s.dragValue = frac(m.x); s.moved(s.dragValue) }
        onPositionChanged: m => { if (pressed) { s.dragValue = frac(m.x); s.moved(s.dragValue) } }
        onReleased: s.committed(s.dragValue)
        onWheel: w => s.committed(Math.max(0, Math.min(1, s.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
