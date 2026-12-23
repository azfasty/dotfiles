import QtQuick

Item {
    id: mx
    property var t
    property bool running: true
    readonly property int cw: 13
    readonly property int lh: 15
    readonly property string chars: "0123456789abcdef<>{}[]=+*/\\|:;.#$%&"
    clip: true

    function rnd(n) {
        let s = ""
        for (let i = 0; i < n; i++) s += chars[Math.floor(Math.random() * chars.length)] + (i < n - 1 ? "\n" : "")
        return s
    }

    Repeater {
        model: Math.max(0, Math.floor(mx.width / mx.cw))
        Item {
            id: c
            required property int index
            readonly property int len: 6 + Math.floor(Math.random() * 14)
            x: index * mx.cw
            width: mx.cw
            height: len * mx.lh
            Text {
                id: trail
                width: parent.width
                text: mx.rnd(c.len - 1)
                color: mx.t.fg
                opacity: 0.28
                lineHeightMode: Text.FixedHeight; lineHeight: mx.lh
                horizontalAlignment: Text.AlignHCenter
                font.family: mx.t.mono; font.pixelSize: 12
            }
            Text {
                y: (c.len - 1) * mx.lh
                width: parent.width
                text: mx.chars[Math.floor(Math.random() * mx.chars.length)]
                color: "#ffffff"
                horizontalAlignment: Text.AlignHCenter
                font.family: mx.t.mono; font.pixelSize: 12; font.bold: true
            }
            NumberAnimation on y {
                from: -c.height - Math.random() * mx.height
                to: mx.height
                duration: 4000 + Math.random() * 7000
                loops: Animation.Infinite
                running: mx.running
            }
            Timer {
                interval: 500 + Math.floor(Math.random() * 900)
                repeat: true
                running: mx.running
                onTriggered: trail.text = mx.rnd(c.len - 1)
            }
        }
    }
}
