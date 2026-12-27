import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.core.services

Scope {
    id: dl
    property var cap
    readonly property bool live: Hypr.activeWindows === 0 && !Sys.fullscreen && Media.playing && !cap.concert
    property bool held: false
    function hold(v) { if (v !== held) { held = v; Media.lyricsUsers += v ? 1 : -1 } }
    onLiveChanged: hold(live)
    Component.onCompleted: hold(live)
    Component.onDestruction: hold(false)

    PanelWindow {
        id: win
        screen: Quickshell.screens[0]
        anchors.bottom: true
        margins.bottom: 206 * s
        readonly property real s: Math.max(0.6, Math.min(screen.width / 1920, screen.height / 1080))
        implicitWidth: 1040 * s; implicitHeight: 200 * s
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "capsule-lyrics"
        mask: Region {}
        readonly property bool ready: dl.live && Media.synced && Media.lyricsState === "ok"
        visible: ready || words.opacity > 0.01

        LiveLyrics {
            id: words
            anchors.fill: parent
            cap: dl.cap
            shown: win.visible
            solo: true
            size: 38 * win.s; gap: 12 * win.s
            opacity: win.ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
            layer.enabled: true
            layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#000000"; shadowOpacity: 1; shadowBlur: 0.55; shadowScale: 1.01; blurMax: 32; autoPaddingEnabled: false }
        }
    }
}
