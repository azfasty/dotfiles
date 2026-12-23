import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core.services
import qs.core.ui
import qs.core.overview

Scope {
    id: preset

    readonly property color fg: "#e6e6e6"
    readonly property color dim: "#7c7c7c"
    readonly property color faint: "#2a2a2a"
    readonly property color line: "#8a8a8a"
    readonly property color bg: "#f2050505"
    readonly property color bgSolid: "#050505"
    readonly property color red: "#ff5f5f"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property int barH: 28

    property string panel: ""
    property string focus: ""
    property int settingsTab: 0
    property bool hidden: false
    property bool forceShown: false
    readonly property bool barVisible: Sys.fullscreen ? forceShown : !hidden
    onBarVisibleChanged: if (!barVisible) panel = ""
    Connections { target: Sys; function onFullscreenChanged() { preset.forceShown = false } }

    signal leaveRequested(string id)
    function leave(id) { leaveRequested(id) }
    function dash(f) { if (panel === "dash" && focus === f) panel = ""; else { focus = f; panel = "dash" } }
    function openSettings(tab) { settingsTab = tab; panel = "settings" }
    property bool wallsOpen: false
    function openWalls() { panel = ""; wallsOpen = true }
    onPanelChanged: if (panel !== "") wallsOpen = false
    function week(d) {
        const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()))
        const day = t.getUTCDay() || 7
        t.setUTCDate(t.getUTCDate() + 4 - day)
        const y0 = new Date(Date.UTC(t.getUTCFullYear(), 0, 1))
        return Math.ceil(((t - y0) / 86400000 + 1) / 7)
    }

    property bool deskOn: false
    FileView {
        path: Quickshell.shellPath("shared/rice.conf")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: preset.deskOn = /^widgets=1$/m.test(text())
        onLoadFailed: preset.deskOn = false
    }

    IpcHandler {
        target: "island"
        function toggle(): void { preset.dash("") }
        function media(): void { preset.dash("media") }
        function multimedia(): void { preset.dash("media") }
        function close(): void { preset.panel = "" }
        function settings(): void { preset.openSettings(0) }
        function center(): void { preset.dash("notifs") }
        function dnd(): void { Notifs.setDnd(!Notifs.dnd) }
        function appearance(): void { preset.openSettings(2) }
        function clipboard(): void { preset.openSettings(3) }
        function toggleVisible(): void { if (Sys.fullscreen) preset.forceShown = !preset.forceShown; else preset.hidden = !preset.hidden }
    }
    IpcHandler {
        target: "walls"
        function toggle(): void { if (preset.wallsOpen) preset.wallsOpen = false; else preset.openWalls() }
        function open(): void { preset.openWalls() }
        function close(): void { preset.wallsOpen = false }
        function random(): void { Walls.refresh(); Walls.random() }
    }
    IpcHandler {
        target: "desk"
        function set(on: bool): void { preset.deskOn = on }
        function enabled(): bool { return preset.deskOn }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "mono-wall"
            color: "black"
            Wallpaper { anchors.fill: parent; dim: 0.3; fallback: Quickshell.env("HOME") + "/Pictures/Wallpapers/rice/wallhaven-5yp939.png" }
        }
    }

    Bar { t: preset }
    Dash { t: preset }
    Toasts { t: preset }
    Osd { t: preset }
    Launcher { t: preset }
    WallPicker { t: preset }
    Overview {}
    LazyLoader {
        active: preset.deskOn
        Desk { t: preset }
    }
}
