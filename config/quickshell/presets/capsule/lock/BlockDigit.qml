import QtQuick

Grid {
    id: d
    property string value: "0"
    property real block: 34
    property real gap: 6
    property color color: "#f2f2f2"
    property color off: "#0dffffff"
    property real burst: 0
    property real fall: 1
    property int seed: 0
    readonly property var font: ({
        "0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001111001111",
        "4": "101101111001001", "5": "111100111001111", "6": "111100111101111", "7": "111001001001001",
        "8": "111101111101111", "9": "111101111001111", ":": "000010000010000"
    })
    readonly property string bits: font[value] || font["0"]
    function rnd(n) { const v = Math.sin((seed * 15 + n) * 12.9898 + 4.1) * 43758.5453; return v - Math.floor(v) }
    columns: 3
    spacing: gap
    Repeater {
        model: 15
        Rectangle {
            id: b
            required property int index
            readonly property bool lit: d.bits[index] === "1"
            readonly property real ang: d.rnd(index) * 6.2832
            readonly property real far: d.block * (8 + 20 * d.rnd(index + 40))
            readonly property real k: Math.max(0, Math.min(1, d.burst * 1.45 - d.rnd(index + 80) * 0.45))
            width: d.block; height: d.block; radius: d.block * 0.12
            color: lit ? d.color : d.off
            opacity: lit ? 1 - k * k : Math.max(0, 1 - d.burst * 3)
            scale: (lit ? 1 : 0.82) * (1 + k * (d.rnd(index + 120) - 0.35))
            rotation: k * (d.rnd(index + 160) - 0.5) * 420
            transform: Translate { x: Math.cos(b.ang) * b.far * b.k; y: Math.sin(b.ang) * b.far * b.k + d.block * 9 * b.k * b.k * d.fall }
            Behavior on color { ColorAnimation { duration: 450; easing.type: Easing.InOutQuad } }
        }
    }
}
