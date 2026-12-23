import QtQuick

Item {
    id: g
    property var t
    property var values: []
    property int slots: 40
    readonly property real bw: width / slots

    Repeater {
        model: 3
        Row {
            required property int index
            y: g.height * (index + 1) / 4
            spacing: 4
            Repeater { model: Math.floor(g.width / 8); Rectangle { width: 4; height: 1; color: g.t.faint } }
        }
    }
    Repeater {
        model: g.slots
        Rectangle {
            required property int index
            readonly property int k: g.values.length - g.slots + index
            readonly property real v: k >= 0 ? Math.max(0, Math.min(1, g.values[k])) : 0
            x: index * g.bw + 1
            width: Math.max(1, g.bw - 2)
            height: Math.max(v > 0 ? 1 : 0, v * g.height)
            y: g.height - height
            color: g.t.fg
            opacity: 0.35 + 0.65 * v
            Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.Linear } }
        }
    }
}
