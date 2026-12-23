import QtQuick

Item {
    id: c
    property var cap
    property bool shown: false
    default property alias body: inner.data
    property real pad: 16
    property real side: 1

    property int glideMs: 480

    readonly property int span: 700
    property real t: 0
    onShownChanged: { run.stop(); run.to = shown ? 1 : 0; run.duration = shown ? span : 210; run.start() }
    NumberAnimation { id: run; target: c; property: "t" }
    function k(i) {
        const v = Math.max(0, Math.min(1, (t * span - 40 - i * 25) / 340))
        return 1 - Math.pow(1 - v, 4)
    }
    Component { id: lift; Translate { property real k: 1; y: (1 - k) * 18 } }
    function stagger(items, from, step) {
        items.forEach((it, n) => {
            const i = from + n * step, tr = lift.createObject(it)
            it.opacity = Qt.binding(() => c.k(i))
            tr.k = Qt.binding(() => c.k(i))
            it.transform = [tr]
        })
    }

    visible: t > 0.001
    enabled: shown
    Item {
        id: inner
        anchors.fill: parent; anchors.margins: c.pad
        opacity: c.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 170; easing.type: Easing.InOutQuad } }
    }
}
