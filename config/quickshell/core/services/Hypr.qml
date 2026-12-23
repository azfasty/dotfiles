pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: h
    property var workspaces: []
    property int active: 1
    property string title: ""
    property string appClass: ""
    property int activeWindows: 0
    property var minimized: []

    function focus(n) { Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + n + " })"]) }
    function step(d) { Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = 'e" + (d > 0 ? "+1" : "-1") + "' })"]) }
    function shown(min) {
        const ids = {}
        for (let i = 1; i <= (min || 5); i++) ids[i] = 0
        for (const w of workspaces) ids[w.id] = w.windows
        ids[active] = ids[active] || 0
        return Object.keys(ids).map(Number).sort((a, b) => a - b).map(i => ({ id: i, windows: ids[i] }))
    }

    property bool again: false
    Process {
        id: proc
        command: ["bash", "-c", "jq -cn --argjson w \"$(hyprctl workspaces -j)\" --argjson a \"$(hyprctl activeworkspace -j)\" --argjson c \"$(hyprctl activewindow -j 2>/dev/null || echo '{}')\" --argjson l \"$(hyprctl clients -j)\" '{w:$w,a:$a,c:$c,m:[$l[]|select(.workspace.name==\"special:minimized\")|.class]}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text)
                    h.workspaces = d.w.filter(w => w.id > 0).map(w => ({ id: w.id, windows: w.windows })).sort((a, b) => a.id - b.id)
                    h.active = d.a.id
                    h.activeWindows = d.a.windows || 0
                    h.title = (d.c && d.c.title) || ""
                    h.appClass = (d.c && d.c.class) || ""
                    h.minimized = d.m || []
                } catch (e) {}
            }
        }
        onExited: if (h.again) { h.again = false; proc.running = true }
    }
    function refresh() { if (proc.running) again = true; else proc.running = true }
    Timer { id: deb; interval: 60; onTriggered: h.refresh() }
    Component.onCompleted: refresh()
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            const n = e.name
            if (n === "workspacev2" || n === "openwindow" || n === "closewindow" || n === "movewindowv2"
                || n === "activewindowv2" || n === "windowtitlev2" || n === "createworkspacev2"
                || n === "destroyworkspacev2" || n === "focusedmonv2")
                deb.restart()
        }
    }
}
