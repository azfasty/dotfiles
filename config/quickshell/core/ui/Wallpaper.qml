import QtQuick
import Quickshell
import Quickshell.Io
import qs.core.services

Item {
    id: root
    property string fallback: ""
    property real dim: 0
    property bool drift: false
    property int span: 1500
    readonly property string path: Walls.current !== "" ? Walls.current : fallback

    property Item cur: a
    readonly property Item other: cur === a ? b : a
    property bool melting: false
    property vector2d origin: Qt.vector2d(0.5, 0.5)

    onPathChanged: change()
    Component.onCompleted: change()
    function change() {
        if (path === "") return
        if (melting) { melt.stop(); settle() }
        if (cur.path === "") { cur.path = path; return }
        late.stop()
        if (cur.path === path) { other.path = ""; return }
        other.path = path
        late.restart()
        mouse.running = true
    }
    function arrive() {
        if (melting || other.path === "" || other.path !== path) return
        late.stop()
        if (width < 1) { settle(); return }
        melting = true
        melt.restart()
    }
    function settle() { cur = other; other.path = ""; melting = false }
    Timer { id: late; interval: 3000; onTriggered: root.arrive() }
    Process {
        id: mouse
        command: ["hyprctl", "cursorpos"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split(",").map(Number)
                const x = (p[0] - Screen.virtualX) / root.width, y = (p[1] - Screen.virtualY) / root.height
                root.origin = x >= 0 && x <= 1 && y >= 0 && y <= 1 ? Qt.vector2d(x, y) : Qt.vector2d(0.5, 0.5)
            }
        }
    }
    NumberAnimation { id: melt; target: drop; property: "progress"; from: 0; to: 1; duration: root.span; easing.type: Easing.InOutSine; onFinished: root.settle() }

    Rectangle { anchors.fill: parent; color: "#000000" }
    Item {
        id: scene
        anchors.fill: parent
        readonly property bool bent: root.drift && Drift.zoom > 1
        WallSlot { id: a; anchors.fill: parent; visible: root.cur === a || root.melting; onReadyChanged: if (ready && root.other === a) root.arrive() }
        WallSlot { id: b; anchors.fill: parent; visible: root.cur === b || root.melting; onReadyChanged: if (ready && root.other === b) root.arrive() }
        ShaderEffect {
            id: drop
            anchors.fill: parent
            visible: root.melting
            property var before: ShaderEffectSource { sourceItem: root.melting ? root.cur : null; hideSource: true }
            property var after: ShaderEffectSource { sourceItem: root.melting ? root.other : null; hideSource: true }
            property real progress: 0
            property real aspect: width / Math.max(1, height)
            property vector2d origin: root.origin
            fragmentShader: Qt.resolvedUrl("../shaders/drop.frag.qsb")
        }
    }
    DriftView { anchors.fill: parent; visible: scene.bent; source: ShaderEffectSource { sourceItem: scene.bent ? scene : null; hideSource: true } }
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: root.dim }
}
