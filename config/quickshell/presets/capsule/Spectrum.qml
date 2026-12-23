import QtQuick
import qs.core.services

Item {
    id: sp
    property string look: "blocks"
    property bool on: true
    property real s: 1
    readonly property bool live: on && look !== "off" && Media.playing
    readonly property int count: 40
    function v(i) { return Media.bars.length > i ? Math.pow(Media.bars[i], 0.65) : 0 }

    property bool held: false
    onLiveChanged: hold()
    Component.onCompleted: hold()
    Component.onDestruction: if (held) Media.barUsers--
    function hold() { if (live !== held) { held = live; Media.barUsers += live ? 1 : -1 } }

    width: 720 * s; height: 112 * s
    opacity: live && Media.bars.length > 0 ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }

    // same squares as the clock, lit from the bottom
    Loader {
        anchors.fill: parent
        active: sp.look === "blocks" && sp.visible
        sourceComponent: Row {
            id: grid
            readonly property int rows: 7
            readonly property real gap: 4 * sp.s
            readonly property real cell: (sp.width - (sp.count - 1) * gap) / sp.count * 0.72
            spacing: (sp.width - sp.count * cell) / (sp.count - 1)
            anchors.fill: parent
            Repeater {
                model: sp.count
                Item {
                    id: col
                    required property int index
                    readonly property int lit: Math.round(sp.v(index) * grid.rows)
                    property real peak: 0
                    onLitChanged: if (lit >= peak) { fall.stop(); peak = lit; fall.start() }
                    SequentialAnimation {
                        id: fall
                        PauseAnimation { duration: 260 }
                        NumberAnimation { target: col; property: "peak"; to: 0; duration: 900; easing.type: Easing.InQuad }
                    }
                    width: grid.cell; height: sp.height
                    Repeater {
                        model: grid.rows
                        Rectangle {
                            required property int index
                            readonly property bool lit: index < col.lit
                            y: col.height - (index + 1) * (grid.cell + grid.gap) + grid.gap
                            width: grid.cell; height: grid.cell; radius: 3 * sp.s
                            color: "white"
                            opacity: lit ? 0.95 - index * 0.05 : Math.ceil(col.peak) - 1 === index ? 0.4 : 0.025
                            Behavior on opacity { enabled: !lit; NumberAnimation { duration: 160 } }
                        }
                    }
                }
            }
        }
    }

    // thin lines, mirrored around the middle
    Loader {
        anchors.fill: parent
        active: sp.look === "bars" && sp.visible
        sourceComponent: Item {
            Repeater {
                model: sp.count
                Rectangle {
                    required property int index
                    width: 4 * sp.s; radius: width / 2
                    x: index * (sp.width - width) / (sp.count - 1)
                    height: Math.max(width, sp.v(index) * sp.height)
                    anchors.verticalCenter: parent.verticalCenter
                    color: "white"; opacity: 0.45 + 0.5 * sp.v(index)
                    Behavior on height { NumberAnimation { duration: 70 } }
                }
            }
        }
    }

    // one soft line
    Loader {
        anchors.fill: parent
        active: sp.look === "wave" && sp.visible
        sourceComponent: Canvas {
            id: cv
            Connections { target: Media; function onBarsChanged() { cv.requestPaint() } }
            onPaint: {
                const c = getContext("2d"), n = sp.count, w = width, h = height - 4, st = w / (n - 1)
                c.reset()
                const y = i => h - sp.v(i) * h * Math.sin(Math.PI * (i + 0.5) / n) + 2
                const line = () => {
                    c.moveTo(0, y(0))
                    for (let i = 0; i < n - 1; i++) c.quadraticCurveTo(i * st, y(i), (i + 0.5) * st, (y(i) + y(i + 1)) / 2)
                    c.lineTo(w, y(n - 1))
                }
                const g = c.createLinearGradient(0, 0, 0, h)
                g.addColorStop(0, "rgba(255,255,255,0.35)"); g.addColorStop(1, "rgba(255,255,255,0)")
                c.beginPath(); line(); c.lineTo(w, height); c.lineTo(0, height); c.closePath(); c.fillStyle = g; c.fill()
                c.beginPath(); line(); c.lineWidth = 2; c.strokeStyle = "rgba(255,255,255,0.9)"; c.stroke()
            }
        }
    }
}
