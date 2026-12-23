import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services

PanelWindow {
    id: bar
    property var t

    anchors { top: true; left: true; right: true }
    implicitHeight: t.barH
    exclusiveZone: t.barVisible ? t.barH : 0
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    visible: t.barVisible
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "mono-bar"

    SystemClock { id: clock; precision: SystemClock.Seconds }
    Component.onCompleted: { Sys.users++; Net.users++; Media.barUsers++ }
    Component.onDestruction: { Sys.users--; Net.users--; Media.barUsers-- }

    readonly property string blocks: " ▁▂▃▄▅▆▇█"
    function spectrum(vals, n) {
        let s = ""
        for (let i = 0; i < n; i++) {
            const v = vals.length > 0 ? vals[Math.floor(i * vals.length / n)] : 0
            s += blocks[Math.max(0, Math.min(8, Math.round(v * 8)))]
        }
        return s
    }

    Rectangle {
        id: content
        anchors.fill: parent
        color: bar.t.bgSolid
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: bar.t.faint }

        Row {
            id: left
            anchors.left: parent.left; anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Seg { t: bar.t; text: "λ"; size: 13; active: true; onClicked: Quickshell.execDetached(["qs", "ipc", "call", "launcher", "toggle"]) }
            Item { width: 6; height: 1 }
            Repeater {
                model: Hypr.shown(5)
                Seg {
                    required property var modelData
                    t: bar.t
                    text: modelData.id
                    padX: 7
                    active: modelData.id === Hypr.active
                    ink: modelData.windows > 0 ? bar.t.fg : bar.t.dim
                    onClicked: Hypr.focus(modelData.id)
                    onWheel: d => Hypr.step(-d)
                }
            }
            Text { text: "  │  "; color: bar.t.faint; font.family: bar.t.mono; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, 420); elide: Text.ElideRight
                text: Hypr.title !== "" ? Hypr.title : "~"
                color: bar.t.dim; font.family: bar.t.mono; font.pixelSize: 12
            }
        }

        Seg {
            anchors.centerIn: parent
            visible: Media.has
            t: bar.t
            active: bar.t.panel === "dash" && bar.t.focus === "media"
            text: (Media.playing ? "▶ " : "⏸ ") + (Media.title.length > 34 ? Media.title.slice(0, 33) + "…" : Media.title)
                  + (Media.playing && Media.bars.length > 0 ? "  " + bar.spectrum(Media.bars, 12) : "")
            onClicked: bar.t.dash("media")
            onRightClicked: Media.toggle()
            onWheel: d => d > 0 ? Media.prev() : Media.next()
        }

        Row {
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            component Sep: Text { text: " │ "; color: bar.t.faint; font.family: bar.t.mono; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }

            Seg { t: bar.t; text: "cpu " + ("  " + Math.round(Sys.cpu * 100)).slice(-3) + "%"; onClicked: bar.t.dash("") }
            Sep {}
            Seg { t: bar.t; text: "mem " + Sys.memUsed.toFixed(1) + "G"; onClicked: bar.t.dash("") }
            Sep {}
            Seg {
                t: bar.t
                text: (Audio.muted ? "vol muted" : "vol " + Math.round(Audio.volume * 100) + "%") + (Audio.micMuted ? " ·mic off" : "")
                ink: Audio.muted ? bar.t.dim : bar.t.fg
                onClicked: Audio.toggleMute()
                onRightClicked: bar.t.dash("media")
                onWheel: d => Audio.nudge(d * 0.05)
            }
            Sep {}
            Seg {
                t: bar.t
                text: Net.type === "wifi" ? "wifi " + (Net.name.length > 14 ? Net.name.slice(0, 13) + "…" : Net.name) : Net.type === "ethernet" ? "eth up" : "net down"
                ink: Net.online ? bar.t.fg : bar.t.red
                onClicked: bar.t.openSettings(0)
            }
            Sep {}
            Seg {
                t: bar.t
                text: Notifs.dnd ? "notif dnd" : "notif " + Notifs.unread
                active: bar.t.panel === "dash" && bar.t.focus === "notifs"
                ink: Notifs.unread > 0 ? bar.t.fg : bar.t.dim
                onClicked: bar.t.dash("notifs")
                onRightClicked: Notifs.setDnd(!Notifs.dnd)
            }
            Sep {}
            Seg {
                t: bar.t
                text: Qt.locale("en_US").toString(clock.date, "ddd dd/MM ") + Qt.formatDateTime(clock.date, "HH:mm:ss")
                active: bar.t.panel === "dash" && bar.t.focus === ""
                onClicked: bar.t.dash("")
            }
            Sep {}
            Seg { t: bar.t; text: "⏻"; danger: true; ink: bar.t.red; onClicked: bar.t.dash("power") }
        }
    }
}
