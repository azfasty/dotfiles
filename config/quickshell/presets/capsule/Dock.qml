import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core.services
import qs.core.ui

PanelWindow {
    id: dk
    property var cap

    readonly property string pinsFile: Quickshell.shellPath("presets/capsule/state/dock-pins.txt")
    readonly property var defaults: ["Alacritty", "thunar", "brave-browser", "discord", "com.microsoft.VSCode",
                                     "spotify-launcher", "org.telegram.desktop", "steam", "com.obsproject.Studio"]
    property var pins: defaults
    FileView {
        path: dk.pinsFile
        printErrors: false
        onLoaded: { const l = text().split("\n").map(s => s.trim()).filter(s => s !== ""); if (l.length > 0) dk.pins = l }
    }
    function savePins() {
        Quickshell.execDetached(["bash", "-c", "mkdir -p \"${2%/*}\" && printf '%s\\n' \"$1\" > \"$2\"", "_", pins.join("\n"), pinsFile])
    }
    function pin(id) { if (pins.indexOf(id) < 0) { pins = pins.concat([id]); savePins() } }
    function unpin(id) { pins = pins.filter(p => p !== id); savePins() }

    function keyOf(appId) {
        const e = DesktopEntries.heuristicLookup(appId || "")
        return e ? e.id : (appId || "?")
    }
    readonly property var items: {
        const groups = {}, order = []
        const loaded = DesktopEntries.applications.values.length
        const tl = ToplevelManager.toplevels.values
        for (let i = 0; i < tl.length; i++) {
            const k = keyOf(tl[i].appId)
            if (!groups[k]) { groups[k] = []; order.push({ k: k, appId: tl[i].appId }) }
            groups[k].push(tl[i])
        }
        const out = []
        pins.forEach(id => {
            const e = DesktopEntries.byId(id)
            if (e) out.push({ id: id, entry: e, icon: e.icon, name: e.name, wins: groups[id] || [], pinned: true })
        })
        const extra = order.filter(o => pins.indexOf(o.k) < 0)
        if (extra.length > 0) out.push({ sep: true })
        extra.forEach(o => {
            const e = DesktopEntries.byId(o.k)
            out.push({ id: o.k, entry: e, icon: e ? e.icon : o.appId, name: e ? e.name : o.appId, wins: groups[o.k], pinned: false })
        })
        return out
    }

    Process {
        id: clicker
        property var it: null
        onExited: code => {
            if (code !== 3 || !clicker.it) return
            if (clicker.it.wins.length > 0) clicker.it.wins[0].activate()
            else if (clicker.it.entry) clicker.it.entry.execute()
        }
    }
    function openItem(it, fresh) {
        if (!fresh && it.wins.length > 0) {
            if (clicker.running) return false
            const ids = []
            it.wins.forEach(w => { if (w.appId && ids.indexOf(w.appId) < 0) ids.push(w.appId) })
            clicker.it = it
            clicker.command = ["bash", Quickshell.shellPath("presets/capsule/dock-click.sh")].concat(ids)
            clicker.running = true
            return false
        }
        if (it.entry) { it.entry.execute(); Apps.bump(it.entry.id); return true }
        return false
    }

    readonly property bool shown: cap.barVisible && !cap.dockHidden
    readonly property int iconSize: 46
    readonly property int pad: 9
    readonly property int dockH: iconSize + 2 * pad
    readonly property int margin: 10
    readonly property real maxTurn: 38
    readonly property real maxTilt: 27
    readonly property real thickness: 5
    function turnOf(d, f) { return maxTurn * row.amount * f * d / (0.8 + Math.abs(d)) }
    function tiltOf(f) { return -maxTilt * row.amount * f * Math.max(-1, Math.min(1, row.leanY / 30)) }
    function restLeft(i) { let x = 0; for (let j = 0; j < i && j < items.length; j++) x += (items[j].sep ? 13 : iconSize) + 6; return x }
    readonly property real restTotal: restLeft(items.length) + 13 + 6 + iconSize

    IpcHandler {
        target: "dock"
        function toggle(): void { dk.cap.dockHidden = !dk.cap.dockHidden }
        function reveal(): void { dk.cap.dockHidden = false }
        function hide(): void { dk.cap.dockHidden = true }
    }

    screen: Quickshell.screens[0]
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 230
    exclusiveZone: shown ? dockH + margin + 4 : 0
    color: "transparent"
    visible: shown || slide.y < dockH + margin + 20
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "blur-capsule-dock"
    mask: Region { item: hit }
    Item {
        id: hit
        x: Math.min(plate.x, menu.open ? menu.x : plate.x) - 6
        width: Math.max(plate.x + plate.width, menu.open ? menu.x + menu.width : 0) - x + 6
        y: menu.open ? menu.y - 6 : plate.y - (hover.containsMouse ? 70 : 0)
        height: dk.height - y
    }

    Item {
        id: slide
        width: parent.width; height: parent.height
        y: dk.shown ? 0 : dk.dockH + dk.margin + 30
        Behavior on y { NumberAnimation { duration: dk.shown ? 520 : 260; easing.type: dk.shown ? Easing.OutBack : Easing.InCubic; easing.overshoot: 1.1 } }

        Rectangle {
            id: plate
            anchors.horizontalCenter: parent.horizontalCenter
            y: dk.height - height - dk.margin
            width: row.width + 2 * dk.pad + 4
            height: dk.dockH
            radius: 20
            color: "#a8141417"
            border.width: 1; border.color: "#2effffff"
            Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutQuint } }
            Rectangle {
                anchors.fill: parent; anchors.margins: 1; radius: parent.radius - 1
                gradient: Gradient {
                    GradientStop { position: 0; color: "#14ffffff" }
                    GradientStop { position: 0.5; color: "#00ffffff" }
                }
            }
        }

        Row {
            id: row
            anchors.horizontalCenter: plate.horizontalCenter
            anchors.bottom: plate.bottom; anchors.bottomMargin: dk.pad
            spacing: 6
            property real mouseX: -1000
            property real leanX: mouseX
            property real leanY: 0
            Behavior on leanX { enabled: row.amount > 0.05; SmoothedAnimation { velocity: -1; duration: 110 } }
            Behavior on leanY { enabled: row.amount > 0.05; SmoothedAnimation { velocity: -1; duration: 140 } }
            property real amount: hover.containsMouse && !menu.open ? 1 : 0
            Behavior on amount { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

            Repeater {
                model: dk.items
                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property bool sep: modelData.sep === true
                    readonly property bool running: !sep && modelData.wins.length > 0
                    readonly property bool focused: running && modelData.wins.some(w => w.activated)
                    readonly property int minCount: running ? Hypr.minimized.filter(c => cell.modelData.wins.some(w => w.appId === c)).length : 0
                    readonly property real dist: Math.abs(row.mouseX - dk.restLeft(index) - (sep ? 13 : dk.iconSize) / 2)
                    readonly property real f: Math.max(0, 1 - dist / 150)
                    readonly property real zoom: sep ? 1 : 1 + 0.5 * row.amount * f * f * (3 - 2 * f)
                    width: sep ? 13 : dk.iconSize * (1 + (zoom - 1) * 0.55)
                    height: dk.iconSize
                    z: zoom

                    property real bounce: 0
                    SequentialAnimation {
                        id: bounceAnim
                        loops: 2
                        NumberAnimation { target: cell; property: "bounce"; to: 18; duration: 260; easing.type: Easing.OutQuad }
                        NumberAnimation { target: cell; property: "bounce"; to: 0; duration: 300; easing.type: Easing.OutBounce }
                    }
                    onRunningChanged: if (running) bounceAnim.stop()

                    Rectangle {
                        visible: cell.sep
                        anchors.centerIn: parent
                        width: 1; height: dk.iconSize * 0.7
                        color: "#33ffffff"
                    }
                    Depth {
                        id: ic
                        visible: !cell.sep
                        width: dk.iconSize; height: dk.iconSize
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: cell.bounce
                        thickness: dk.thickness
                        turn: cell.sep ? 0 : dk.turnOf((row.leanX - dk.restLeft(cell.index) - dk.iconSize / 2) / (dk.iconSize / 2), cell.f)
                        tilt: cell.sep ? 0 : dk.tiltOf(cell.f)
                        scale: cell.zoom * (cma.pressed ? 0.9 : 1)
                        transformOrigin: Item.Bottom
                        Behavior on scale { enabled: cma.pressed || !hover.containsMouse; SpringAnimation { spring: 5; damping: 0.3 } }
                        Image {
                            anchors.fill: parent
                            source: cell.sep ? "" : Quickshell.iconPath(cell.modelData.icon || "", "application-x-executable")
                            sourceSize: Qt.size(138, 138)
                            smooth: true; mipmap: true; asynchronous: true
                        }
                    }
                    Row {
                        visible: cell.running
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.bottom; anchors.topMargin: 2
                        spacing: 3
                        Repeater {
                            model: cell.running ? Math.min(3, cell.modelData.wins.length) : 0
                            Rectangle {
                                required property int index
                                readonly property bool mini: index >= cell.modelData.wins.length - cell.minCount
                                width: cell.focused && !mini ? 10 : 4; height: 4; radius: 2
                                color: mini ? "transparent" : cell.focused ? "#ffffff" : "#b3ffffff"
                                border.width: mini ? 1 : 0; border.color: "#99ffffff"
                                Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                            }
                        }
                    }
                    Rectangle {
                        visible: !cell.sep
                        opacity: hover.over === cell && !menu.open ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: -ic.height * (cell.zoom - 1) - height - 14
                        width: tip.implicitWidth + 18; height: 26; radius: 9
                        color: "#ee141417"; border.width: 1; border.color: "#2effffff"
                        Text { id: tip; anchors.centerIn: parent; text: cell.sep ? "" : cell.modelData.name; color: "#f2f2f2"; font.family: dk.cap.sans; font.pixelSize: 12; font.weight: Font.DemiBold }
                    }
                    MouseArea {
                        id: cma
                        anchors.fill: parent
                        enabled: !cell.sep
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        onClicked: e => {
                            if (e.button === Qt.RightButton) { menu.openFor(cell, cell.modelData); return }
                            menu.close()
                            if (dk.openItem(cell.modelData, e.button === Qt.MiddleButton)) bounceAnim.restart()
                        }
                    }
                }
            }

            Item {
                width: 13; height: dk.iconSize
                Rectangle { anchors.centerIn: parent; width: 1; height: dk.iconSize * 0.7; color: "#33ffffff" }
            }
            Item {
                id: appsBtn
                readonly property real dist: Math.abs(row.mouseX - dk.restTotal + dk.iconSize / 2)
                readonly property real f: Math.max(0, 1 - dist / 150)
                readonly property real zoom: 1 + 0.5 * row.amount * f * f * (3 - 2 * f)
                width: dk.iconSize * (1 + (zoom - 1) * 0.55); height: dk.iconSize
                Depth {
                    width: dk.iconSize; height: dk.iconSize
                    anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom
                    scale: appsBtn.zoom * (ama.pressed ? 0.9 : 1)
                    transformOrigin: Item.Bottom
                    thickness: 0
                    turn: dk.turnOf((row.leanX - dk.restTotal + dk.iconSize / 2) / (dk.iconSize / 2), appsBtn.f)
                    tilt: dk.tiltOf(appsBtn.f)
                    Rectangle {
                        anchors.fill: parent; radius: 13
                        color: hover.over === appsBtn ? "#33ffffff" : "#1fffffff"
                        border.width: 1; border.color: "#26ffffff"
                        Grid {
                            anchors.centerIn: parent
                            columns: 3; spacing: 4
                            Repeater { model: 9; Rectangle { width: 5; height: 5; radius: 2.5; color: "#f2f2f2" } }
                        }
                    }
                }
                MouseArea {
                    id: ama
                    anchors.fill: parent
                    onClicked: { menu.close(); Quickshell.execDetached(["qs", "ipc", "call", "launcher", "toggle"]) }
                }
            }
        }

        MouseArea {
            id: hover
            property var over: null
            x: plate.x; width: plate.width
            y: plate.y - 20; height: plate.height + 20
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            cursorShape: over ? Qt.PointingHandCursor : Qt.ArrowCursor
            function track() {
                const rx = mapToItem(row, mouseX, 0).x
                row.mouseX = mapToItem(slide, mouseX, 0).x - dk.width / 2 + dk.restTotal / 2
                const c = mouseY >= 20 ? row.childAt(rx, row.height / 2) : null
                row.leanY = mouseY - 20 - plate.height / 2
                over = c && (c === appsBtn || c.sep === false) ? c : null
            }
            onEntered: track()
            onPositionChanged: track()
            onExited: over = null
        }

        Rectangle {
            id: menu
            property var it: null
            function openFor(cellItem, item) {
                it = item
                const p = cellItem.mapToItem(slide, cellItem.width / 2, 0)
                x = Math.max(8, Math.min(slide.width - width - 8, p.x - width / 2))
                open = true
            }
            function close() { open = false }
            property bool open: false
            property real t: 0
            onOpenChanged: { mrun.stop(); mrun.to = open ? 1 : 0; mrun.duration = open ? 340 : 180; mrun.easing.type = open ? Easing.OutQuint : Easing.InOutCubic; mrun.start() }
            NumberAnimation { id: mrun; target: menu; property: "t" }
            visible: t > 0.001
            enabled: open
            opacity: t
            transformOrigin: Item.Bottom
            transform: Translate { y: 10 * (1 - menu.t) }
            y: plate.y - height - 10
            width: 200; height: col.implicitHeight + 12; radius: 12
            color: "#f2141417"; border.width: 1; border.color: "#33ffffff"
            scale: 0.94 + 0.06 * t
            HoverHandler { id: menuHover }
            Column {
                id: col
                anchors.fill: parent; anchors.margins: 6
                spacing: 2
                Text {
                    width: parent.width; leftPadding: 8; topPadding: 4; bottomPadding: 4
                    text: menu.it ? menu.it.name : ""; elide: Text.ElideRight
                    color: dk.cap.dim; font.family: dk.cap.sans; font.pixelSize: 11; font.weight: Font.DemiBold
                }
                Repeater {
                    model: !menu.it ? [] : [
                        { t: "New window", a: "new", on: !!menu.it.entry },
                        { t: menu.it.pinned ? "Remove from dock" : "Keep in dock", a: "pin", on: !!menu.it.entry },
                        { t: menu.it.wins.length > 1 ? "Close the " + menu.it.wins.length + " windows" : "Close", a: "close", on: menu.it.wins.length > 0 }
                    ].filter(o => o.on)
                    Rectangle {
                        required property var modelData
                        width: col.width; height: 30; radius: 8
                        color: mma.containsMouse ? "#22ffffff" : "#00ffffff"
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.t; color: parent.modelData.a === "close" ? "#ff8a80" : "#f2f2f2"; font.family: dk.cap.sans; font.pixelSize: 13 }
                        MouseArea {
                            id: mma
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const it = menu.it, a = parent.modelData.a
                                menu.close()
                                if (a === "new") dk.openItem(it, true)
                                else if (a === "pin") it.pinned ? dk.unpin(it.id) : dk.pin(it.id)
                                else if (a === "close") it.wins.forEach(w => w.close())
                            }
                        }
                    }
                }
            }
        }
    }
    Timer { id: menuOut; interval: 900; onTriggered: if (!hover.containsMouse && !menuHover.hovered) menu.close() }
    Connections { target: hover; function onContainsMouseChanged() { if (!hover.containsMouse && menu.open) menuOut.restart() } }
    Connections { target: menuHover; function onHoveredChanged() { if (!menuHover.hovered && menu.open) menuOut.restart() } }
}
