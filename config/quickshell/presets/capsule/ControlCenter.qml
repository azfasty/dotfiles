import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.core.services
import qs.core.ui

Card {
    id: cc
    width: 380
    height: col.implicitHeight + 2 * pad
    readonly property string riceSh: Quickshell.env("HOME") + "/.config/hypr/scripts/rice.sh"

    onTChanged: if (t === 1) Walls.refresh()
    Component.onCompleted: {
        stagger([who, sound, player], 0, 1)
        stagger(tiles.children, 3, 0.5)
        stagger(keysGrid.children, 5, 0.35)
        stagger([walls], 8.5, 1)
    }

    Column {
        id: col
        width: parent.width
        spacing: 14

        Item {
            id: who
            width: parent.width; height: 48
            ClippingRectangle {
                id: av
                width: 44; height: 44; radius: 22
                anchors.verticalCenter: parent.verticalCenter
                color: "#22ffffff"
                Image { anchors.fill: parent; source: "file://" + cc.cap.avatarPath; sourceSize: Qt.size(96, 96); fillMode: Image.PreserveAspectCrop }
            }
            Column {
                anchors.left: av.right; anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text { text: "Hey " + Sys.user.charAt(0).toUpperCase() + Sys.user.slice(1); color: cc.cap.fg; font.family: cc.cap.sans; font.pixelSize: 15; font.weight: Font.DemiBold }
                Text { text: "up " + Sys.fmtUptime(Sys.uptime); color: cc.cap.dim; font.family: cc.cap.sans; font.pixelSize: 12 }
            }
            Row {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Repeater {
                    model: [{ i: "lock", a: () => Power.lock() }, { i: "power", a: () => cc.cap.toggle("power") }]
                    Rectangle {
                        required property var modelData
                        width: 34; height: 34; radius: 17
                        color: hb.containsMouse ? "#2affffff" : "#16ffffff"
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Icon { anchors.centerIn: parent; name: parent.modelData.i; size: 16; color: cc.cap.fg }
                        MouseArea { id: hb; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { cc.cap.panel = ""; parent.modelData.a() } }
                    }
                }
            }
        }

        Column {
            id: sound
            width: parent.width; spacing: 6
            Repeater {
                model: [
                    { icon: () => Audio.icon(), val: () => Audio.volume, set: v => Audio.setVolume(v), tog: () => Audio.toggleMute(), label: () => Audio.muted ? "muted" : Math.round(Audio.volume * 100) + "%" },
                    { icon: () => Audio.micMuted ? "mic_off" : "mic", val: () => Audio.micVolume, set: v => Audio.setMic(v), tog: () => Audio.toggleMic(), label: () => Audio.micMuted ? "muted" : Math.round(Audio.micVolume * 100) + "%" }
                ]
                Item {
                    required property var modelData
                    width: parent.width; height: 28
                    Rectangle {
                        id: ib
                        width: 28; height: 28; radius: 14
                        color: ibm.containsMouse ? "#26ffffff" : "#00ffffff"
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Icon { anchors.centerIn: parent; name: parent.parent.modelData.icon(); size: 17; color: cc.cap.fg }
                        MouseArea { id: ibm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.parent.modelData.tog() }
                    }
                    Slider {
                        anchors.left: ib.right; anchors.leftMargin: 10
                        anchors.right: lbl.left; anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        value: parent.modelData.val()
                        onMoved: v => parent.modelData.set(v)
                        onCommitted: v => parent.modelData.set(v)
                    }
                    Text { id: lbl; width: 44; horizontalAlignment: Text.AlignRight; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.label(); color: cc.cap.dim; font.family: cc.cap.mono; font.pixelSize: 11 }
                }
            }
        }

        Rectangle {
            id: player
            visible: Media.has
            width: parent.width; height: 74; radius: 16
            color: cc.cap.tileBg
            clip: true
            Image {
                anchors.fill: parent; source: Media.art; fillMode: Image.PreserveAspectCrop
                sourceSize.width: 400; opacity: 0.22; asynchronous: true
            }
            ClippingRectangle {
                id: cover
                x: 12; anchors.verticalCenter: parent.verticalCenter
                width: 50; height: 50; radius: 10; color: "#22ffffff"
                Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(120, 120); fillMode: Image.PreserveAspectCrop; asynchronous: true }
            }
            Column {
                anchors.left: cover.right; anchors.leftMargin: 12
                anchors.right: ctl.left; anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text { width: parent.width; text: Media.title; elide: Text.ElideRight; color: cc.cap.fg; font.family: cc.cap.sans; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { width: parent.width; text: Media.artist; elide: Text.ElideRight; color: cc.cap.dim; font.family: cc.cap.sans; font.pixelSize: 12 }
            }
            Row {
                id: ctl
                anchors.right: parent.right; anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                Repeater {
                    model: [{ i: "prev", a: () => Media.prev() }, { i: Media.playing ? "pause" : "play", a: () => Media.toggle() }, { i: "next", a: () => Media.next() }]
                    Rectangle {
                        required property var modelData
                        width: 30; height: 30; radius: 15
                        color: mb.containsMouse ? "#26ffffff" : "#00ffffff"
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Icon { anchors.centerIn: parent; name: parent.modelData.i; size: 18; color: cc.cap.fg }
                        MouseArea { id: mb; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.modelData.a() }
                    }
                }
            }
            MouseArea { anchors.fill: cover; cursorShape: Qt.PointingHandCursor; onClicked: cc.cap.panel = "media" }
        }

        Grid {
            id: tiles
            width: parent.width; columns: 2; spacing: 8
            readonly property real tw: (width - spacing) / 2
            Tile { cap: cc.cap; width: parent.tw; height: 58; icon: "memory"; title: "Processor"; sub: Math.round(Sys.cpu * 100) + " %"; on: Sys.cpu > 0.6 }
            Tile { cap: cc.cap; width: parent.tw; height: 58; icon: "widgets"; title: "Memory"; sub: Sys.memUsed.toFixed(1) + " / " + Sys.memTotal.toFixed(1) + " GiB" }
            Tile { cap: cc.cap; width: parent.tw; height: 58; icon: Net.type === "ethernet" ? "lan" : "wifi"; title: "Network"; sub: Net.online ? Net.name : "offline"; on: Net.online; onClicked: cc.cap.openSettings(0) }
            Tile { cap: cc.cap; width: parent.tw; height: 58; icon: "bluetooth"; title: "Bluetooth"; sub: Net.btOn ? (Net.btConnected > 0 ? Net.btConnected + " connected" : "on") : "off"; on: Net.btOn; onClicked: cc.cap.openSettings(1) }
        }

        Grid {
            id: keysGrid
            width: parent.width; columns: 4; spacing: 8
            readonly property real tw: (width - 3 * spacing) / 4
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: Notifs.dnd ? "bell_off" : "bell"; title: "Silence"; on: Notifs.dnd; onClicked: Notifs.setDnd(!Notifs.dnd) }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "widgets"; title: "Widgets"; on: cc.cap.deskOn; onClicked: Quickshell.execDetached(["bash", cc.riceSh, "set", "widgets", cc.cap.deskOn ? "0" : "1"]) }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "camera"; title: "Capture"; onClicked: { cc.cap.panel = ""; Quickshell.execDetached(["bash", "-c", "sleep 0.4; exec \"$HOME/.config/hypr/scripts/screenshot.sh\""]) } }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "picker"; title: "Color picker"; onClicked: { cc.cap.panel = ""; Quickshell.execDetached(["bash", cc.riceSh, "pick"]) } }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "clipboard"; title: "Clipboard"; onClicked: cc.cap.openSettings(3) }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "tune"; title: "Appearance"; onClicked: cc.cap.openSettings(2) }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "palette"; title: "Presets"; onClicked: { cc.cap.panel = ""; Quickshell.execDetached(["qs", "ipc", "call", "presets", "open"]) } }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "dock"; title: "Dock"; on: !cc.cap.dockHidden; onClicked: cc.cap.dockHidden = !cc.cap.dockHidden }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "music"; title: "Lyrics"; on: cc.cap.lyricsOn; onClicked: cc.cap.setLyrics(!cc.cap.lyricsOn) }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "monitor"; title: "Curved"; on: cc.cap.curveOn; onClicked: cc.cap.setCurve(!cc.cap.curveOn) }
            Tile { cap: cc.cap; compact: true; width: parent.tw; height: 70; icon: "apps"; title: "Apps"; onClicked: { cc.cap.panel = ""; Quickshell.execDetached(["qs", "ipc", "call", "launcher", "open"]) } }
        }

        Column {
            id: walls
            width: parent.width; spacing: 8
            Item {
                width: parent.width; height: wt.implicitHeight
                Text { id: wt; text: "Wallpaper"; color: cc.cap.dim; font.family: cc.cap.sans; font.pixelSize: 12; font.weight: Font.DemiBold }
                Text {
                    anchors.right: parent.right
                    text: "See all  ›"
                    color: wa.containsMouse ? cc.cap.fg : cc.cap.dim
                    font.family: cc.cap.sans; font.pixelSize: 12; font.weight: Font.DemiBold
                    MouseArea { id: wa; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cc.cap.openWalls() }
                }
            }
            ListView {
                width: parent.width; height: 64
                orientation: ListView.Horizontal
                spacing: 8; clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: Walls.list
                delegate: ClippingRectangle {
                    id: wd
                    required property var modelData
                    width: 104; height: 64; radius: 10
                    color: "#22ffffff"
                    border.width: 2
                    border.color: modelData.path === Walls.current ? cc.cap.fg : "#00f2f2f2"
                    Behavior on border.color { ColorAnimation { duration: 220 } }
                    Image {
                        anchors.fill: parent
                        source: wd.modelData.thumb !== "" ? "file://" + wd.modelData.thumb : (wd.modelData.anim ? "" : "file://" + wd.modelData.path)
                        sourceSize: Qt.size(208, 128); fillMode: Image.PreserveAspectCrop; asynchronous: true
                    }
                    Icon { visible: wd.modelData.anim; name: "play"; size: 14; color: "white"; anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 5 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Walls.set(wd.modelData.path) }
                }
            }
        }
    }
}
