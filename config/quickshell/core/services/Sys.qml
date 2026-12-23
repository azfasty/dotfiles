pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: s

    property bool fullscreen: false
    property bool fsAgain: false
    Process {
        id: fsProc
        command: ["hyprctl", "activeworkspace", "-j"]
        stdout: StdioCollector {
            onStreamFinished: { try { s.fullscreen = JSON.parse(text).hasfullscreen === true } catch (e) {} }
        }
        onExited: if (s.fsAgain) { s.fsAgain = false; fsProc.running = true }
    }
    Timer { id: fsDebounce; interval: 80; onTriggered: { if (fsProc.running) s.fsAgain = true; else fsProc.running = true } }
    Timer { running: true; interval: 600; onTriggered: fsProc.running = true }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            const n = event.name
            if (n === "fullscreen" || n === "workspacev2" || n === "activewindowv2" || n === "closewindow" || n === "focusedmonv2")
                fsDebounce.restart()
        }
    }

    readonly property string user: Quickshell.env("USER") || "user"
    property string host: ""
    property string kernel: ""
    property string distro: "Linux"
    property string cpuModel: ""
    property string gpuModel: ""
    property int packages: 0
    Process {
        running: true
        command: ["bash", "-c", `
printf 'host\\t%s\\n' "$(cat /etc/hostname 2>/dev/null || hostname)"
printf 'kernel\\t%s\\n' "$(uname -r)"
. /etc/os-release 2>/dev/null; printf 'distro\\t%s\\n' "\${NAME:-Linux}"
printf 'cpu\\t%s\\n' "$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ *//; s/ *[0-9]*-Core Processor//; s/(R)//g; s/(TM)//g')"
printf 'gpu\\t%s\\n' "$(lspci 2>/dev/null | grep -m1 -iE 'vga|3d' | sed -E 's/.*\\[([^]]*)\\].*/\\1/')"
printf 'pkgs\\t%s\\n' "$(pacman -Qq 2>/dev/null | wc -l)"
`]
        stdout: StdioCollector {
            onStreamFinished: text.split("\n").forEach(l => {
                const p = l.split("\t")
                if (p[0] === "host") s.host = p[1]
                else if (p[0] === "kernel") s.kernel = p[1]
                else if (p[0] === "distro") s.distro = p[1]
                else if (p[0] === "cpu") s.cpuModel = p[1]
                else if (p[0] === "gpu") s.gpuModel = p[1]
                else if (p[0] === "pkgs") s.packages = parseInt(p[1]) || 0
            })
        }
    }

    property int users: 0
    property real cpu: 0
    property real memUsed: 0
    property real memTotal: 0
    property real diskUsed: 0
    property real diskTotal: 0
    property real uptime: 0
    property var cpuHist: []
    property var _prev: null

    Process {
        id: statProc
        command: ["bash", "-c", "head -1 /proc/stat; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo; cut -d' ' -f1 /proc/uptime; df -B1 --output=used,size / | tail -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.trim().split("\n")
                if (l.length < 5) return
                const c = l[0].split(/\s+/).slice(1).map(Number)
                const idle = c[3] + c[4], total = c.reduce((x, y) => x + y, 0)
                if (s._prev) {
                    const dt = total - s._prev.total, di = idle - s._prev.idle
                    s.cpu = dt > 0 ? Math.max(0, Math.min(1, 1 - di / dt)) : 0
                    const h = s.cpuHist.slice(-39); h.push(s.cpu); s.cpuHist = h
                }
                s._prev = { total: total, idle: idle }
                const mt = parseInt(l[1].split(/\s+/)[1]), ma = parseInt(l[2].split(/\s+/)[1])
                s.memTotal = mt / 1048576
                s.memUsed = (mt - ma) / 1048576
                s.uptime = parseFloat(l[3]) || 0
                const d = l[4].trim().split(/\s+/).map(Number)
                s.diskUsed = d[0] / 1073741824; s.diskTotal = d[1] / 1073741824
            }
        }
    }
    Timer {
        interval: 2500; repeat: true; triggeredOnStart: true
        running: s.users > 0
        onTriggered: statProc.running = true
    }

    function fmtUptime(sec) {
        const m = Math.floor(sec / 60), h = Math.floor(m / 60), d = Math.floor(h / 24)
        return d > 0 ? d + " d " + (h % 24) + " h" : h > 0 ? h + " h " + (m % 60) + " min" : m + " min"
    }
}
