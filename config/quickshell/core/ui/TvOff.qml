import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: tv
    property bool on: false
    property int span: 1150
    signal finished()
    function start() { on = true }
    function cancel() { on = false }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            visible: tv.on || black.opacity > 0.01
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "tv-off"

            property bool folding: false
            readonly property bool first: modelData === Quickshell.screens[0]
            Connections {
                target: tv
                function onOnChanged() { if (tv.on) { fold.t = 0; wait.restart(); late.restart() } else { play.stop(); win.folding = false; wait.stop(); late.stop() } }
            }

            Timer { id: wait; interval: 300; onTriggered: shot.captureSource = win.modelData }

            Timer { id: late; interval: 1200; onTriggered: win.fold_() }
            function fold_() { if (folding || !tv.on) return; folding = true; late.stop(); play.restart() }

            ScreencopyView {
                id: shot
                anchors.fill: parent
                live: false
                paintCursor: false
                onHasContentChanged: if (hasContent) win.fold_()
            }
            Rectangle {
                id: black
                anchors.fill: parent; color: "black"
                opacity: win.folding ? 1 : 0
                Behavior on opacity { enabled: !win.folding; NumberAnimation { duration: 400 } }
            }
            ShaderEffect {
                id: fold
                anchors.fill: parent
                visible: win.folding
                property var source: ShaderEffectSource { sourceItem: shot; hideSource: true }
                property real t: 0
                property real aspect: width / Math.max(1, height)
                fragmentShader: Qt.resolvedUrl("../shaders/tvoff.frag.qsb")
                NumberAnimation on t { id: play; running: false; from: 0; to: 1; duration: tv.span; onFinished: { shot.captureSource = null; if (win.first) tv.finished() } }
            }
            MouseArea { anchors.fill: parent; enabled: tv.on; cursorShape: tv.on ? Qt.BlankCursor : Qt.ArrowCursor }
        }
    }
}
