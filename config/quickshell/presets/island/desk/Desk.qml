import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
    id: root
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, ""))

    readonly property string home: Quickshell.env("HOME")
    readonly property string font: "JetBrainsMono Nerd Font"

    property color accent: "#c4b5fd"
    property color accent2: "#89b4fa"
    Behavior on accent { ColorAnimation { duration: 900 } }
    Behavior on accent2 { ColorAnimation { duration: 900 } }
    FileView {
        path: root.home + "/.cache/rice/palette"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            var l = text().trim().split(/\s+/)
            if (/^[0-9a-f]{6}$/i.test(l[0] || "")) root.accent = "#" + l[0]
            if (/^[0-9a-f]{6}$/i.test(l[1] || "")) root.accent2 = "#" + l[1]
        }
    }

    property var sys: ({})
    function gib(b) { return (b / 1073741824).toFixed(1) }
    function upt(ms) {
        var m = Math.floor(ms / 60000), h = Math.floor(m / 60), d = Math.floor(h / 24)
        return d > 0 ? d + " d " + (h % 24) + " h" : h > 0 ? h + " h " + (m % 60) + " min" : m + " min"
    }
    Process {
        id: ff
        command: ["fastfetch", "--format", "json", "-s", "os:kernel:uptime:packages:wm:cpu:gpu:memory:disk"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var s = {}
                    JSON.parse(text).forEach(m => {
                        var r = m.result
                        if (!r) return
                        switch (m.type) {
                        case "OS": s.os = r.prettyName; break
                        case "Kernel": s.kernel = r.release; break
                        case "Uptime": s.uptime = root.upt(r.uptime); break
                        case "Packages": s.pkgs = r.all + " packages"; break
                        case "WM": s.wm = r.prettyName + " " + r.version; break
                        case "CPU": s.cpu = r.cpu + " · " + r.cores.logical + " threads"; break
                        case "GPU": s.gpu = (r[0] || {}).name || ""; break
                        case "Memory": s.mem = r.used / r.total; s.memTxt = root.gib(r.used) + " / " + root.gib(r.total) + " GiB"; break
                        case "Disk":
                            var d = r.find(x => x.mountpoint === "/") || r[0]
                            if (d) {
                                var used = d.bytes.total - d.bytes.free
                                s.disk = used / d.bytes.total
                                s.diskTxt = root.gib(used) + " / " + root.gib(d.bytes.total) + " GiB"
                            }
                            break
                        }
                    })
                    root.sys = s
                } catch (e) {}
            }
        }
    }
    Timer { interval: 30000; running: true; repeat: true; onTriggered: ff.running = true }

    property var bars: []
    property bool loud: false
    Process {
        id: cava
        command: ["cava", "-p", root.dir + "/cava.conf"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                var p = data.split(";"), out = [], peak = 0
                for (var i = 0; i < p.length; i++) {
                    if (p[i] === "") continue
                    var v = Math.min(1, (parseInt(p[i]) || 0) / 1000)
                    out.push(v)
                    if (v > peak) peak = v
                }
                if (out.length > 0) { root.bars = out; root.loud = peak > 0.02 }
            }
        }
        onExited: restartCava.start()
    }
    Timer { id: restartCava; interval: 3000; onTriggered: cava.running = true }

    SystemClock { id: clock; precision: SystemClock.Seconds }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "desk-widgets"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            color: "transparent"
            mask: Region {}

            Item {
                id: stage
                anchors.fill: parent
                opacity: 0
                Component.onCompleted: opacity = 1
                Behavior on opacity { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }

                Column {
                    anchors.right: parent.right; anchors.rightMargin: 64
                    y: 86
                    spacing: 2
                    Row {
                        anchors.right: parent.right
                        Text {
                            text: Qt.formatDateTime(clock.date, "HH")
                            color: root.accent
                            font.family: root.font; font.pixelSize: 96; font.weight: Font.Bold
                        }
                        Text {
                            text: ":"
                            color: "#bfffffff"
                            opacity: clock.date.getSeconds() % 2 === 0 ? 1 : 0.35
                            Behavior on opacity { NumberAnimation { duration: 400 } }
                            font.family: root.font; font.pixelSize: 96; font.weight: Font.Light
                        }
                        Text {
                            text: Qt.formatDateTime(clock.date, "mm")
                            color: "#f2ffffff"
                            font.family: root.font; font.pixelSize: 96; font.weight: Font.Light
                        }
                    }
                    Text {
                        anchors.right: parent.right; anchors.rightMargin: 6
                        text: {
                            var s = clock.date.toLocaleDateString(Qt.locale("en_US"), "dddd d MMMM")
                            return s.charAt(0).toUpperCase() + s.slice(1)
                        }
                        color: "#b3ffffff"
                        font.family: root.font; font.pixelSize: 20; font.letterSpacing: 1
                    }
                }

                Rectangle {
                    id: card
                    x: 56; y: 96
                    width: 400; height: info.height + 44
                    radius: 26
                    color: "#59000000"
                    border.width: 1; border.color: "#1affffff"
                    opacity: root.sys.os ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 600 } }

                    Column {
                        id: info
                        x: 26; y: 22
                        width: parent.width - 52
                        spacing: 13

                        Row {
                            spacing: 14
                            Rectangle {
                                width: 44; height: 44; radius: 14
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0; color: root.accent }
                                    GradientStop { position: 1; color: root.accent2 }
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: ""
                                    color: "#141418"
                                    font.family: root.font; font.pixelSize: 24
                                }
                            }
                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                Text {
                                    text: Quickshell.env("USER") + "@" + (root.sys.os || "")
                                    color: "white"
                                    font.family: root.font; font.pixelSize: 16; font.weight: Font.DemiBold
                                }
                                Text {
                                    text: "up " + (root.sys.uptime || "…")
                                    color: "#99ffffff"
                                    font.family: root.font; font.pixelSize: 12
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: "#14ffffff" }

                        Repeater {
                            model: [
                                { i: "", k: "Kernel",  v: root.sys.kernel || "" },
                                { i: "", k: "WM",     v: root.sys.wm || "" },
                                { i: "", k: "Packages", v: root.sys.pkgs || "" },
                                { i: "", k: "CPU",    v: root.sys.cpu || "" },
                                { i: "󰢮", k: "GPU", v: root.sys.gpu || "" }
                            ]
                            delegate: Row {
                                required property var modelData
                                spacing: 12
                                Text {
                                    width: 20
                                    text: modelData.i
                                    color: root.accent
                                    font.family: root.font; font.pixelSize: 15
                                }
                                Text {
                                    width: 72
                                    text: modelData.k
                                    color: "#80ffffff"
                                    font.family: root.font; font.pixelSize: 13
                                }
                                Text {
                                    width: info.width - 104
                                    elide: Text.ElideRight
                                    text: modelData.v
                                    color: "#e6ffffff"
                                    font.family: root.font; font.pixelSize: 13
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: "#14ffffff" }

                        Repeater {
                            model: [
                                { k: "Memory", f: root.sys.mem || 0,  v: root.sys.memTxt || "" },
                                { k: "Disk /", f: root.sys.disk || 0, v: root.sys.diskTxt || "" }
                            ]
                            delegate: Column {
                                required property var modelData
                                width: info.width
                                spacing: 6
                                Item {
                                    width: parent.width; height: 16
                                    Text {
                                        text: modelData.k
                                        color: "#80ffffff"
                                        font.family: root.font; font.pixelSize: 13
                                    }
                                    Text {
                                        anchors.right: parent.right
                                        text: modelData.v
                                        color: "#e6ffffff"
                                        font.family: root.font; font.pixelSize: 13
                                    }
                                }
                                Rectangle {
                                    width: parent.width; height: 6; radius: 3
                                    color: "#1affffff"
                                    Rectangle {
                                        height: parent.height; radius: 3
                                        width: Math.max(6, parent.width * modelData.f)
                                        Behavior on width { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
                                        gradient: Gradient {
                                            orientation: Gradient.Horizontal
                                            GradientStop { position: 0; color: root.accent }
                                            GradientStop { position: 1; color: root.accent2 }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    id: viz
                    width: 900; height: 170
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 26
                    opacity: root.loud ? 1 : 0.25
                    Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }

                    Row {
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 6
                        Repeater {
                            model: root.bars.length || 56
                            delegate: Rectangle {
                                required property int index
                                readonly property real v: root.bars[index] || 0
                                anchors.bottom: parent.bottom
                                width: (viz.width - 55 * 6) / 56
                                height: Math.max(width, v * viz.height)
                                radius: width / 2
                                gradient: Gradient {
                                    GradientStop { position: 0; color: root.accent }
                                    GradientStop { position: 1; color: Qt.rgba(root.accent2.r, root.accent2.g, root.accent2.b, 0.35) }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
