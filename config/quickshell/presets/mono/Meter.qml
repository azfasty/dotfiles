import QtQuick

Item {
    id: m
    property var t
    property real value: 0
    property int cells: 20
    property bool interactive: false
    property color on: t.fg
    signal moved(real v)
    implicitHeight: 10
    readonly property real cw: (width - (cells - 1) * 2) / cells

    Row {
        anchors.fill: parent
        spacing: 2
        Repeater {
            model: m.cells
            Rectangle {
                required property int index
                width: m.cw; height: m.height
                color: (index + 0.5) / m.cells <= m.value ? m.on : m.t.faint
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        enabled: m.interactive
        cursorShape: Qt.PointingHandCursor
        function set(x) { m.moved(Math.max(0, Math.min(1, x / width))) }
        onPressed: e => set(e.x)
        onPositionChanged: e => { if (pressed) set(e.x) }
    }
}
