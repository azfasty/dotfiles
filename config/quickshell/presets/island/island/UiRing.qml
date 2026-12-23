import QtQuick

Canvas {
    id: rg
    property var bars: []
    property bool hasData: false
    property bool live: false
    property color accent: "#c4b5fd"
    property real inner: 96
    property real maxLen: 22
    property int count: 64
    property var disp: []
    property real t: 0

    FrameAnimation {
        running: rg.visible && rg.opacity > 0.01
        onTriggered: { rg.t += frameTime; rg.requestPaint() }
    }

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        var cx = width / 2, cy = height / 2
        var half = count / 2
        if (disp.length !== half) { disp = new Array(half).fill(0) }
        ctx.lineWidth = 3
        ctx.lineCap = "round"
        ctx.strokeStyle = Qt.rgba(accent.r, accent.g, accent.b, 0.95)
        for (var i = 0; i < count; i++) {
            var j = i < half ? i : count - 1 - i
            if (i < half) {
                var target = 0
                if (live) {
                    if (hasData && bars.length > 0)
                        target = bars[Math.min(bars.length - 1, Math.floor(j * bars.length / half))]
                    else
                        target = 0.28 + 0.22 * Math.sin(t * 2.7 + j * 0.55) + 0.14 * Math.sin(t * 4.1 + j * 1.3)
                }
                disp[j] += (target - disp[j]) * 0.3
            }
            var len = 3 + Math.max(0, disp[j]) * maxLen
            var a = i / count * Math.PI * 2 - Math.PI / 2
            var ca = Math.cos(a), sa = Math.sin(a)
            ctx.beginPath()
            ctx.moveTo(cx + ca * inner, cy + sa * inner)
            ctx.lineTo(cx + ca * (inner + len), cy + sa * (inner + len))
            ctx.stroke()
        }
    }
}
