pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: s
    property var items: []
    property bool open: false
    property bool dragging: false
    property int over: 0
    property bool pointer: false
    readonly property bool busy: over > 0 || pointer || dragging
    readonly property int count: items.length
    readonly property string file: Quickshell.env("HOME") + "/.cache/quickshell/shelf"

    onOverChanged: if (over > 0) open = true
    onBusyChanged: if (busy) away.stop(); else if (open) { away.interval = 1100; away.restart() }
    onOpenChanged: if (open) { check(); if (!busy) { away.interval = 5000; away.restart() } } else away.stop()
    Timer { id: away; onTriggered: s.open = false }
    function toggle() { open = !open }

    function key(u) { return u.replace(/^file:\/\/localhost\//, "file:///") }
    function add(urls) {
        const cur = proc.running ? (next || asked) : items.map(i => i.uri)
        const more = []
        for (const x of urls) { const u = key(x.toString()); if (/^(file|https?):\/\//.test(u) && cur.indexOf(u) < 0 && more.indexOf(u) < 0) more.push(u) }
        if (more.length > 0) read(cur.concat(more))
    }
    function drop(uris) { items = items.filter(i => uris.indexOf(i.uri) < 0); save() }
    function clear() { items = []; save() }
    function save() { store.setText(items.map(i => i.uri).join("\n") + (items.length > 0 ? "\n" : "")) }
    function check() { if (items.length > 0) read(items.map(i => i.uri)) }

    function settle() { gone.restart() }
    Timer { id: gone; interval: 700; onTriggered: s.check() }
    function show(uri) { Quickshell.execDetached(["xdg-open", uri]); open = false }
    function copy() { Quickshell.execDetached(["bash", "-c", "printf '%s\\r\\n' \"$@\" | wl-copy -t text/uri-list", "_"].concat(items.map(i => i.uri))) }

    property var next: null
    property var asked: []
    function read(uris) {
        if (proc.running) { next = uris; return }
        asked = uris
        proc.command = ["bash", "-c", "printf '%s\\n' \"${@:2}\" | bash \"$1\"", "_", Quickshell.shellPath("core/services/shelf-info.sh")].concat(uris)
        proc.running = true
    }
    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: {
                s.items = text.split("\n").filter(l => l !== "").map(l => { const p = l.split("\t"); return { uri: p[0], name: p[1], icon: p[2], size: p[3], image: p[4] === "1" } })
                s.save()
            }
        }
        onExited: if (s.next) { const n = s.next; s.next = null; s.read(n) }
    }
    FileView {
        id: store
        path: s.file
        printErrors: false
        onLoaded: if (s.items.length === 0) { const u = text().split("\n").filter(l => l !== ""); if (u.length > 0) s.read(u) }
    }
    IpcHandler {
        target: "shelf"
        function toggle(): void { s.toggle() }
        function open(): void { s.open = true }
        function add(path: string): void { s.add([path.startsWith("/") ? "file://" + encodeURI(path) : path]) }
        function clear(): void { s.clear() }
    }
}
