pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: w
    readonly property string home: Quickshell.env("HOME")
    readonly property string stateFile: home + "/.config/quickshell/shared/wallpaper.txt"
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, ""))
    property var dirs: [
        home + "/Pictures/Wallpapers",
        home + "/Pictures",
        home + "/Wallpapers",
        home + "/wallpapers",
        home + "/Videos",
        home + "/.config/hypr/dotfiles/wallpaper"
    ]

    property string current: ""
    property var list: []
    property var colors: ({})
    property var history: []
    readonly property var colorNames: ["red", "orange", "yellow", "green", "blue", "violet", "pink", "gray"]
    readonly property var colorHex: ({ red: "#e5533d", orange: "#f0a030", yellow: "#f2d23c", green: "#4cc15a",
                                       blue: "#3d8ef0", violet: "#8b4fe0", pink: "#e66fb4", gray: "#b8b8b8" })
    readonly property string historyFile: home + "/.cache/quickshell/wallhistory"
    readonly property bool isVideo: /\.(mp4|webm|mkv|mov|avi)$/i.test(current)

    function isAnim(p) { return /\.(mp4|webm|mkv|mov|avi|gif)$/i.test(p) }
    function set(p) {
        current = p
        const h = [p].concat(history.filter(x => x !== p)).slice(0, 30)
        history = h
        Quickshell.execDetached(["bash", "-c", "mkdir -p \"${2%/*}\" && printf '%s\\n' \"$1\" > \"$2\"", "_", h.join("\n"), historyFile])
        Quickshell.execDetached(["bash", "-c", "printf '%s' \"$1\" > \"$2\"", "_", p, stateFile])
        recolor.restart()
    }
    function refresh() { if (!lister.running) lister.running = true }
    function random() {
        const pool = list.filter(x => x.path !== current)
        if (pool.length > 0) set(pool[Math.floor(Math.random() * pool.length)].path)
    }
    function colorOf(p) { return colors[p] || "" }

    FileView {
        path: w.historyFile
        printErrors: false
        onLoaded: w.history = text().split("\n").filter(l => l !== "")
    }
    Process {
        id: colorer
        stdout: StdioCollector {
            onStreamFinished: {
                const m = {}
                text.split("\n").forEach(l => { const p = l.split("\t"); if (p.length === 2) m[p[0]] = p[1] })
                w.colors = m
            }
        }
    }

    FileView {
        path: w.stateFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: w.current = text().trim()
    }
    Timer {
        id: recolor
        interval: 600
        onTriggered: Quickshell.execDetached(["bash", w.home + "/.config/hypr/scripts/rice.sh", "colors"])
    }
    Process {
        id: lister
        command: ["bash", w.dir + "/scan.sh"].concat(w.dirs)
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {}, out = []
                text.split("\n").forEach(l => {
                    if (l === "") return
                    const p = l.split("\t")
                    if (seen[p[0]]) return
                    seen[p[0]] = true
                    if (/\/(Screenshots|quickshell-presets)\//.test(p[0])) return
                    out.push({ path: p[0], thumb: p[1] || "", anim: w.isAnim(p[0]), name: p[0].split("/").pop() })
                })
                w.list = out
                if (!colorer.running) {
                    colorer.command = ["bash", w.dir + "/wallcolor.sh"].concat(out.map(x => x.path + "|" + (x.thumb !== "" ? x.thumb : x.path)))
                    colorer.running = true
                }
            }
        }
    }
}
