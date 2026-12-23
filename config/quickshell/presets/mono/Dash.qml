import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.settings

Scope {
    id: ds
    property var t
    readonly property string riceSh: Quickshell.env("HOME") + "/.config/hypr/scripts/rice.sh"

    PanelWindow {
        id: win
        screen: Quickshell.screens[0]
        visible: ds.t.panel !== "" || hold.running
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "mono-dash"
        WlrLayershell.keyboardFocus: ds.t.panel !== "" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        mask: Region { item: below }
        Item { id: below; y: ds.t.barH; width: parent.width; height: parent.height - ds.t.barH }

        Timer { id: hold; interval: 1 }
        readonly property bool dashOn: ds.t.panel === "dash"
        onDashOnChanged: {
            Notifs.centerOpen = dashOn
            if (dashOn) { Media.watchers++; Media.barUsers++; Sys.users++; Net.users++ } else if (wasOn) { Media.watchers--; Media.barUsers--; Sys.users--; Net.users-- }
            wasOn = dashOn
        }
        property bool wasOn: false
        Connections { target: ds.t; function onPanelChanged() { if (ds.t.panel === "") hold.restart(); else keys.forceActiveFocus() } }

        SystemClock { id: clock; precision: SystemClock.Seconds; enabled: win.dashOn }

        Item {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: ds.t.panel = ""
            MouseArea { anchors.fill: parent; onClicked: ds.t.panel = "" }
            Rectangle {
                y: ds.t.barH; width: parent.width; height: parent.height - ds.t.barH
                color: "black"
                visible: ds.t.panel !== ""
                opacity: 0.6
            }

            Item {
                id: grid
                width: 1120; height: 230 + 250 + 92 + 32
                anchors.horizontalCenter: parent.horizontalCenter
                y: ds.t.barH + 14
                visible: win.dashOn
                onVisibleChanged: if (visible) {
                    let k = 0
                    for (const c of children) if (c.boot) { c.delay = k * 40; c.boot(); k++ }
                }
                MouseArea { anchors.fill: parent }

                Box {
                    id: timeBox
                    t: ds.t; title: "¹time"; tag: "s" + ds.t.week(clock.date)
                    x: 0; y: 0; width: 300; height: 230
                    Column {
                        anchors.fill: parent
                        spacing: 6
                        Text { text: Qt.formatDateTime(clock.date, "HH:mm:ss"); color: ds.t.fg; font.family: ds.t.mono; font.pixelSize: 34; font.bold: true }
                        Text { text: Qt.locale("en_US").toString(clock.date, "dddd d MMMM yyyy").toLowerCase(); color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11 }
                        Text {
                            textFormat: Text.RichText
                            text: cal.render(clock.date)
                            color: ds.t.fg; font.family: ds.t.mono; font.pixelSize: 11; lineHeight: 1.1
                        }
                    }
                    QtObject {
                        id: cal
                        function pad(n) { return (n < 10 ? "&nbsp;" : "") + n }
                        function render(now) {
                            const y = now.getFullYear(), m = now.getMonth(), today = now.getDate()
                            const first = (new Date(y, m, 1).getDay() + 6) % 7
                            const days = new Date(y, m + 1, 0).getDate()
                            const dim = String(ds.t.dim), fg = String(ds.t.fg)
                            let s = "<span style='color:" + dim + "'>mo&nbsp;tu&nbsp;we&nbsp;th&nbsp;fr&nbsp;sa&nbsp;su</span><br>"
                            let col = 0
                            for (let i = 0; i < first; i++) { s += "&nbsp;&nbsp;&nbsp;"; col++ }
                            for (let d = 1; d <= days; d++) {
                                let cell = pad(d)
                                if (d === today) cell = "<span style='background-color:" + fg + ";color:#000000'>" + cell + "</span>"
                                else if (col >= 5) cell = "<span style='color:" + dim + "'>" + cell + "</span>"
                                s += cell
                                col++
                                if (col === 7) { s += "<br>"; col = 0 } else s += "&nbsp;"
                            }
                            return s
                        }
                    }
                }

                Box {
                    t: ds.t; title: "²cpu"; tag: Math.round(Sys.cpu * 100) + "%"
                    x: 316; y: 0; width: 520; height: 230
                    Text {
                        id: cpuName
                        width: parent.width; elide: Text.ElideRight
                        text: Sys.cpuModel !== "" ? Sys.cpuModel : "processor"
                        color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11
                    }
                    Graph {
                        t: ds.t
                        anchors.top: cpuName.bottom; anchors.topMargin: 8
                        anchors.bottom: cpuFoot.top; anchors.bottomMargin: 8
                        width: parent.width
                        values: Sys.cpuHist
                        slots: 52
                    }
                    Text {
                        id: cpuFoot
                        anchors.bottom: parent.bottom
                        text: "up " + Sys.fmtUptime(Sys.uptime) + "   ·   " + Sys.host
                        color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11
                    }
                }

                Box {
                    t: ds.t; title: "³mem"
                    x: 852; y: 0; width: 268; height: 230
                    Column {
                        anchors.fill: parent
                        spacing: 10
                        Repeater {
                            model: [
                                { k: "ram", v: Sys.memTotal > 0 ? Sys.memUsed / Sys.memTotal : 0, txt: Sys.memUsed.toFixed(1) + " / " + Sys.memTotal.toFixed(1) + " GiB" },
                                { k: "disk", v: Sys.diskTotal > 0 ? Sys.diskUsed / Sys.diskTotal : 0, txt: Sys.diskUsed.toFixed(1) + " / " + Sys.diskTotal.toFixed(1) + " GiB" },
                                { k: "cpu", v: Sys.cpu, txt: Math.round(Sys.cpu * 100) + " %" }
                            ]
                            Column {
                                required property var modelData
                                width: parent.width; spacing: 4
                                Item {
                                    width: parent.width; height: 14
                                    Text { text: parent.parent.modelData.k; color: ds.t.fg; font.family: ds.t.mono; font.pixelSize: 11; font.bold: true }
                                    Text { anchors.right: parent.right; text: parent.parent.modelData.txt; color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11 }
                                }
                                Meter { t: ds.t; width: parent.width; height: 9; cells: 24; value: parent.modelData.v }
                            }
                        }
                        Text { text: Sys.packages + " packages · " + Sys.kernel; width: parent.width; elide: Text.ElideRight; color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 10 }
                    }
                }

                Box {
                    t: ds.t; title: "⁴audio"; tag: Media.has ? Media.appName.toLowerCase() : ""
                    hot: ds.t.focus === "media"
                    x: 0; y: 246; width: 420; height: 250
                    onTagClicked: Media.cycle()
                    Column {
                        anchors.fill: parent
                        spacing: 8
                        Repeater {
                            model: [
                                { k: "vol", mic: false },
                                { k: "mic", mic: true }
                            ]
                            Row {
                                required property var modelData
                                spacing: 8
                                readonly property bool mic: modelData.mic
                                readonly property bool off: mic ? Audio.micMuted : Audio.muted
                                Seg { t: ds.t; width: 40; text: parent.modelData.k; active: parent.off; onClicked: parent.mic ? Audio.toggleMic() : Audio.toggleMute() }
                                Meter {
                                    t: ds.t; width: 270; height: 12; cells: 30; interactive: true
                                    anchors.verticalCenter: parent.verticalCenter
                                    on: parent.off ? ds.t.dim : ds.t.fg
                                    value: parent.mic ? Audio.micVolume : Math.min(1, Audio.volume)
                                    onMoved: v => parent.mic ? Audio.setMic(v) : Audio.setVolume(v)
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: parent.off ? "off" : Math.round((parent.mic ? Audio.micVolume : Audio.volume) * 100) + "%"
                                    color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11
                                }
                            }
                        }
                        Text { text: Audio.sinkName; width: parent.width; elide: Text.ElideRight; color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 10 }
                        Rectangle { width: parent.width; height: 1; color: ds.t.faint }
                        Text {
                            visible: !Media.has
                            text: "nothing playing"
                            color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 12
                        }
                        Column {
                            visible: Media.has
                            width: parent.width; spacing: 6
                            Text { width: parent.width; elide: Text.ElideRight; text: Media.title; color: ds.t.fg; font.family: ds.t.mono; font.pixelSize: 13; font.bold: true }
                            Text { width: parent.width; elide: Text.ElideRight; text: Media.artist + (Media.album !== "" ? " — " + Media.album : ""); color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11 }
                            Row {
                                spacing: 8
                                Meter {
                                    t: ds.t; width: 300; height: 6; cells: 50; interactive: true
                                    anchors.verticalCenter: parent.verticalCenter
                                    value: Media.length > 0 ? Media.position / Media.length : 0
                                    onMoved: v => Media.seek(v)
                                }
                                Text { text: Media.fmt(Media.position) + "/" + Media.fmt(Media.length); color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 10 }
                            }
                            Graph {
                                t: ds.t
                                width: parent.width; height: 34
                                values: Media.bars
                                slots: 48
                            }
                            Row {
                                spacing: 6
                                Seg { t: ds.t; text: "[ ⏮ ]"; onClicked: Media.prev() }
                                Seg { t: ds.t; text: Media.playing ? "[ ⏸ ]" : "[ ▶ ]"; onClicked: Media.toggle() }
                                Seg { t: ds.t; text: "[ ⏭ ]"; onClicked: Media.next() }
                            }
                        }
                    }
                }

                Box {
                    t: ds.t; title: "⁵net"
                    x: 436; y: 246; width: 260; height: 250
                    Column {
                        anchors.fill: parent
                        spacing: 8
                        component KV: Item {
                            property string k
                            property string v
                            property color vc: ds.t.fg
                            width: parent.width; height: 16
                            Text { text: parent.k; color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11 }
                            Text { x: 64; width: parent.width - 64; elide: Text.ElideRight; text: parent.v; color: parent.vc; font.family: ds.t.mono; font.pixelSize: 11 }
                        }
                        KV { k: "type"; v: Net.type !== "" ? Net.type : "none"; vc: Net.online ? ds.t.fg : ds.t.red }
                        KV { k: "name"; v: Net.online ? Net.name : "offline" }
                        Item {
                            width: parent.width; height: 16
                            visible: Net.type === "wifi"
                            Text { text: "signal"; color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11 }
                            Meter { x: 64; width: parent.width - 64; height: 9; cells: 14; value: Net.signal / 100; anchors.verticalCenter: parent.verticalCenter; t: ds.t }
                        }
                        KV { k: "bt"; v: Net.btOn ? (Net.btConnected > 0 ? Net.btConnected + " connected" : "on") : "off"; vc: Net.btOn ? ds.t.fg : ds.t.dim }
                        Item { width: 1; height: 6 }
                        Seg { t: ds.t; text: "[ wi-fi… ]"; onClicked: ds.t.openSettings(0) }
                        Seg { t: ds.t; text: "[ bluetooth… ]"; onClicked: ds.t.openSettings(1) }
                        Seg { t: ds.t; text: "[ appearance… ]"; onClicked: ds.t.openSettings(2) }
                    }
                }

                Box {
                    t: ds.t; title: "⁶notifs" + (Notifs.history.count > 0 ? " " + Notifs.history.count : "")
                    tag: Notifs.history.count > 0 ? "clear" : ""
                    hot: ds.t.focus === "notifs"
                    x: 712; y: 246; width: 408; height: 250
                    onTagClicked: Notifs.clear()
                    Text {
                        anchors.centerIn: nl
                        visible: Notifs.history.count === 0
                        text: "— no notifications —"
                        color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 11
                    }
                    ListView {
                        id: nl
                        width: parent.width
                        anchors.top: parent.top; anchors.bottom: dndRow.top; anchors.bottomMargin: 6
                        clip: true
                        spacing: 2
                        boundsBehavior: Flickable.StopAtBounds
                        model: Notifs.history
                        delegate: Rectangle {
                            id: nr
                            required property var model
                            width: nl.width; height: 34
                            color: nm.containsMouse ? "#14ffffff" : "transparent"
                            Rectangle { width: 2; height: parent.height; color: nr.model.critical ? ds.t.red : ds.t.line }
                            Column {
                                x: 8; width: parent.width - 8
                                anchors.verticalCenter: parent.verticalCenter
                                Row {
                                    spacing: 6
                                    Text { text: nr.model.app !== "" ? nr.model.app.toLowerCase() : "notif"; color: ds.t.fg; font.family: ds.t.mono; font.pixelSize: 11; font.bold: true }
                                    Text { text: Notifs.ago(nr.model.time, clock.date.getTime()); color: ds.t.dim; font.family: ds.t.mono; font.pixelSize: 10 }
                                }
                                Text {
                                    width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText
                                    text: nr.model.title + (nr.model.body !== "" ? " — " + nr.model.body.replace(/\s+/g, " ") : "")
                                    color: "#bdbdbd"; font.family: ds.t.mono; font.pixelSize: 11
                                }
                            }
                            MouseArea {
                                id: nm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: e => { if (e.button === Qt.RightButton) Notifs.dismiss(nr.model.nid); else { ds.t.panel = ""; Notifs.open(nr.model.nid) } }
                            }
                        }
                    }
                    Row {
                        id: dndRow
                        anchors.bottom: parent.bottom
                        spacing: 8
                        Seg { t: ds.t; text: Notifs.dnd ? "[x] do not disturb" : "[ ] do not disturb"; onClicked: Notifs.setDnd(!Notifs.dnd) }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: "right click = remove"; color: ds.t.faint; font.family: ds.t.mono; font.pixelSize: 10 }
                    }
                }

                Box {
                    id: sess
                    t: ds.t; title: "⁷session"
                    hot: ds.t.focus === "power"
                    x: 0; y: 512; width: 540; height: 92
                    property string armed: ""
                    Timer { id: disarm; interval: 2500; onTriggered: sess.armed = "" }
                    Flow {
                        anchors.fill: parent
                        spacing: 6
                        Repeater {
                            model: Power.actions
                            Seg {
                                required property var modelData
                                t: ds.t
                                size: 12
                                danger: modelData.fade
                                active: sess.armed === modelData.id
                                text: sess.armed === modelData.id ? "[ confirm ? ]" : "[ " + modelData.label.toLowerCase() + " ]"
                                onClicked: {
                                    const a = modelData
                                    if (a.fade && sess.armed !== a.id) { sess.armed = a.id; disarm.restart(); return }
                                    ds.t.panel = ""
                                    if (a.fade) ds.t.leave(a.id); else Power.run(a.id)
                                }
                            }
                        }
                    }
                }

                Box {
                    t: ds.t; title: "⁸shortcuts"
                    x: 556; y: 512; width: 564; height: 92
                    Flow {
                        anchors.fill: parent
                        spacing: 6
                        Seg { t: ds.t; text: ds.t.deskOn ? "[x] widgets" : "[ ] widgets"; onClicked: Quickshell.execDetached(["bash", ds.riceSh, "set", "widgets", ds.t.deskOn ? "0" : "1"]) }
                        Seg { t: ds.t; text: "[ capture ]"; onClicked: { ds.t.panel = ""; Quickshell.execDetached(["bash", "-c", "sleep 0.4; exec \"$HOME/.config/hypr/scripts/screenshot.sh\""]) } }
                        Seg { t: ds.t; text: "[ picker ]"; onClicked: { ds.t.panel = ""; Quickshell.execDetached(["bash", ds.riceSh, "pick"]) } }
                        Seg { t: ds.t; text: "[ clipboard ]"; onClicked: ds.t.openSettings(3) }
                        Seg { t: ds.t; text: "[ next wallpaper ]"; onClicked: wallNext() }
                        Seg { t: ds.t; text: "[ wallpapers… ]"; onClicked: ds.t.openWalls() }
                        Seg { t: ds.t; text: "[ presets ]"; onClicked: { ds.t.panel = ""; Quickshell.execDetached(["qs", "ipc", "call", "presets", "open"]) } }
                        Seg { t: ds.t; text: "[ apps ]"; onClicked: { ds.t.panel = ""; Quickshell.execDetached(["qs", "ipc", "call", "launcher", "open"]) } }
                    }
                }
            }

            Box {
                id: setBox
                t: ds.t; title: "settings"; tag: "close"
                readonly property bool shown: ds.t.panel === "settings"
                pad: 0
                width: 602; height: 486
                anchors.horizontalCenter: parent.horizontalCenter
                y: ds.t.barH + 60
                visible: shown
                onShownChanged: if (shown) boot()
                onTagClicked: ds.t.panel = ""
                MouseArea { anchors.fill: parent }
                NetSettings {
                    id: net
                    x: 1; y: 1; width: 600; height: 480
                    shown: setBox.shown
                    onBack: ds.t.dash("")
                    onCloseIsland: ds.t.panel = ""
                }
                Connections {
                    target: ds.t
                    function onPanelChanged() { if (ds.t.panel === "settings") net.setTab(ds.t.settingsTab) }
                    function onSettingsTabChanged() { if (ds.t.panel === "settings") net.setTab(ds.t.settingsTab) }
                }
            }
        }
    }

    function wallNext() {
        Walls.refresh()
        const cur = Walls.current, d = cur.substring(0, cur.lastIndexOf("/"))
        const same = Walls.list.filter(w => w.path.substring(0, w.path.lastIndexOf("/")) === d)
        if (same.length < 2) return
        const i = same.findIndex(w => w.path === cur)
        Walls.set(same[(i + 1) % same.length].path)
    }

    property bool leaving: false
    property string leaveId: ""
    Connections { target: ds.t; function onLeaveRequested(id) { ds.leaveId = id; ds.leaving = true; leaveRun.restart(); leaveReset.restart() } }
    Timer { id: leaveRun; interval: 900; onTriggered: Power.run(ds.leaveId) }
    Timer { id: leaveReset; interval: 7000; onTriggered: ds.leaving = false }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: ds.leaving || veil.opacity > 0.01
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "mono-leave"
            Rectangle {
                id: veil
                anchors.fill: parent; color: "black"
                opacity: ds.leaving ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: ds.leaving ? 800 : 300; easing.type: Easing.InOutCubic } }
                Text {
                    anchors.centerIn: parent
                    text: "[  ok  ] reached target " + (ds.leaveId === "reboot" ? "reboot" : ds.leaveId === "poweroff" ? "power-off" : "exit")
                    color: ds.t.fg; font.family: ds.t.mono; font.pixelSize: 14
                }
                MouseArea { anchors.fill: parent; enabled: ds.leaving }
            }
        }
    }
}
