import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core.services
import qs.core.ui
import qs.core.overview

Scope {
    id: preset

    readonly property color fg: "#f2f2f2"
    readonly property color dim: "#8c8c8c"
    readonly property color line: "#59ffffff"
    readonly property color panelBg: "#f20e0e10"
    readonly property color tileBg: "#14ffffff"
    readonly property color tileOn: "#e8e8e8"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property string sans: "Inter"
    readonly property int barH: 46

    property string panel: ""
    property int settingsTab: 0
    property bool dockHidden: false
    property bool hidden: false
    property bool forceShown: false
    readonly property bool barVisible: Sys.fullscreen ? forceShown : !hidden
    onBarVisibleChanged: if (!barVisible) panel = ""
    Connections { target: Sys; function onFullscreenChanged() { preset.forceShown = false } }

    readonly property string avatarPath: Quickshell.shellPath("presets/capsule/avatar.png")
    signal leaveRequested(string id)
    function leave(id) { leaveRequested(id) }
    function toggle(p) { panel = panel === p ? "" : p }
    function openSettings(tab) { settingsTab = tab; panel = "settings" }

    property bool wallsOpen: false

    property bool curveOn: true
    FileView {
        path: Quickshell.shellPath("presets/capsule/state/curve-off")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: preset.curveOn = false
        onLoadFailed: preset.curveOn = true
    }
    function setCurve(on) {
        curveOn = on

        Quickshell.execDetached(["bash", Quickshell.env("HOME") + "/.config/hypr/scripts/curve.sh", on ? "on" : "off"])
    }
    function openWalls() { panel = ""; wallsOpen = true }
    onPanelChanged: if (panel !== "") wallsOpen = false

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
        function toggle(): void { preset.toggle("control") }
        function media(): void { preset.panel = Media.has ? "media" : "" }
        function multimedia(): void { preset.panel = "media" }
        function close(): void { preset.panel = "" }
        function settings(): void { preset.openSettings(0) }
        function center(): void { preset.toggle("calendar") }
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

    readonly property var vizLooks: ["blocks", "bars", "wave", "off"]
    property string viz: "blocks"
    FileView {
        id: vizFile
        path: Quickshell.shellPath("presets/capsule/state/viz")
        printErrors: false
        onLoaded: { const t = text().trim(); if (preset.vizLooks.indexOf(t) >= 0) preset.viz = t }
    }
    function setViz(l) { if (vizLooks.indexOf(l) < 0) return; viz = l; vizFile.setText(l + "\n") }
    IpcHandler {
        target: "viz"
        function set(look: string): void { preset.setViz(look) }
        function next(): void { preset.setViz(preset.vizLooks[(preset.vizLooks.indexOf(preset.viz) + 1) % preset.vizLooks.length]) }
    }
    IpcHandler {
        target: "desk"
        function set(on: bool): void { preset.deskOn = on }
        function enabled(): bool { return preset.deskOn }
    }

    property bool lyricsOn: true
    property bool driftOn: true
    property bool concert: false
    Binding { target: Drift; property: "on"; value: preset.driftOn }
    FileView { id: lyricsFile; path: Quickshell.shellPath("presets/capsule/state/lyrics"); printErrors: false; onLoaded: preset.lyricsOn = text().trim() !== "off" }
    FileView { id: driftFile; path: Quickshell.shellPath("presets/capsule/state/drift"); printErrors: false; onLoaded: preset.driftOn = text().trim() !== "off" }
    function setDrift(on) { driftOn = on; driftFile.setText(on ? "on\n" : "off\n") }
    function setLyrics(on) { lyricsOn = on; lyricsFile.setText(on ? "on\n" : "off\n") }
    IpcHandler { target: "lyrics"; function toggle(): void { preset.setLyrics(!preset.lyricsOn) } }
    IpcHandler { target: "drift"; function toggle(): void { preset.setDrift(!preset.driftOn) } }
    IpcHandler {
        target: "concert"
        function toggle(): void { preset.panel = ""; preset.concert = !preset.concert }
        function close(): void { preset.concert = false }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "capsule-wall"
            color: "black"
            Wallpaper { anchors.fill: parent; dim: 0.08; drift: true; fallback: Quickshell.env("HOME") + "/Pictures/Wallpapers/wallhaven-xe9y23.png" }
            HoverHandler {
                enabled: preset.driftOn
                onPointChanged: { Drift.x = point.position.x / parent.width * 2 - 1; Drift.y = point.position.y / parent.height * 2 - 1 }
                onHoveredChanged: if (!hovered) Drift.rest()
            }
        }
    }

    Bar { cap: preset }
    Panels { cap: preset }
    Toasts { cap: preset }
    Osd { cap: preset }
    Launcher { cap: preset }
    WallPicker { cap: preset }
    Dock { cap: preset }
    Overview {}
    Concert { cap: preset }
    ShelfPanel { cap: preset }
    LazyLoader {
        active: preset.lyricsOn
        DeskLyrics { cap: preset }
    }
    LazyLoader {
        active: preset.deskOn
        Desk { cap: preset }
    }
}
