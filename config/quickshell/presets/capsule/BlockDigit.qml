import QtQuick

Grid {
    id: d
    property string value: "0"
    property real block: 34
    property real gap: 6
    property color color: "#f2f2f2"
    property color off: "#0dffffff"
    readonly property var font: ({
        "0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001111001111",
        "4": "101101111001001", "5": "111100111001111", "6": "111100111101111", "7": "111001001001001",
        "8": "111101111101111", "9": "111101111001111", ":": "000010000010000"
    })
    readonly property string bits: font[value] || font["0"]
    columns: 3
    spacing: gap
    Repeater {
        model: 15
        Rectangle {
            required property int index
            width: d.block; height: d.block; radius: d.block * 0.12
            readonly property bool lit: d.bits[index] === "1"
            color: lit ? d.color : d.off
            scale: lit ? 1 : 0.82
            Behavior on color { ColorAnimation { duration: 450; easing.type: Easing.InOutQuad } }
            Behavior on scale { NumberAnimation { duration: 520; easing.type: Easing.OutBack; easing.overshoot: 2 } }
        }
    }
}
