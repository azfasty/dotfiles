import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import qs.core.ui

Scope {
    id: root
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, ""))


    readonly property string home: Quickshell.env("HOME")
    property color accent: "#c4b5fd"
    property string frame: home + "/.cache/rice/frame.png"

    FileView {
        path: root.home + "/.cache/rice/palette"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { var l = text().trim().split("\n"); if (l.length > 0 && l[0] !== "") root.accent = "#" + l[0].replace("#", "") }
    }

    property var clients: []
    property var monitors: []
    property int activeWs: 1
    property int frameStamp: 0

    property bool again: false
    Process {
        id: stateProc
        command: ["bash", root.dir + "/state.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var d = JSON.parse(text)
                    root.clients = d.c.filter(c => c.mapped && !c.hidden && c.workspace && c.workspace.id !== -99)
                    root.monitors = d.m
                    root.activeWs = d.a.id
                } catch (e) {}
                root.loaded()
            }
        }
        onExited: if (root.again) { root.again = false; stateProc.running = true }
    }
    signal loaded()
    function refresh() { if (stateProc.running) again = true; else stateProc.running = true }

    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (!root.ovOpen && !root.swOpen) return
            var n = e.name
            if (n === "openwindow" || n === "closewindow" || n === "movewindowv2" || n === "workspacev2"
                || n === "changefloatingmode" || n === "windowtitlev2" || n === "fullscreen")
                root.refresh()
        }
    }

    function norm(a) { return ("" + a).replace(/^0x/, "").toLowerCase() }
    function toplevel(addr) {
        var a = norm(addr), t = Hyprland.toplevels.values
        for (var i = 0; i < t.length; i++) if (norm(t[i].address) === a) return t[i]
        return null
    }
    function iconFor(cls) {
        var e = DesktopEntries.heuristicLookup(cls || "")
        return Quickshell.iconPath(e && e.icon ? e.icon : (cls || "").toLowerCase(), "application-x-executable")
    }
    function nameFor(c) {
        var e = DesktopEntries.heuristicLookup(c.class || "")
        return e && e.name ? e.name : (c.class || "Window")
    }
    function dsp(lua) { Quickshell.execDetached(["hyprctl", "dispatch", lua]) }
    property var pendingFocus: null
    Timer {
        id: focusTimer
        interval: 70
        onTriggered: {
            var c = root.pendingFocus
            root.pendingFocus = null
            if (!c) return
            var cmds = []
            if (c.workspace.name.startsWith("special:"))
                cmds.push("dispatch hl.dsp.window.move({ workspace = '" + root.activeWs + "', window = 'address:" + c.address + "' })")
            cmds.push("dispatch hl.dsp.focus({ window = 'address:" + c.address + "' })")
            Quickshell.execDetached(["hyprctl", "--batch", cmds.join(" ; ")])
        }
    }
    function focusWin(c) { pendingFocus = c; focusTimer.restart() }

    property bool ovOpen: false
    property var dragClient: null
    property int dropWs: -1
    property int sel: 1
    readonly property var mon: monitors.length > 0 ? monitors.find(m => m.focused) || monitors[0] : ({ x: 0, y: 0, width: 1920, height: 1080, scale: 1 })
    readonly property var wsIds: {
        var mx = Math.max(activeWs > 0 ? activeWs : 1, 1)
        for (var i = 0; i < clients.length; i++) if (clients[i].workspace.id > mx) mx = clients[i].workspace.id
        var n = Math.min(10, Math.max(mx + 1, 4))
        var out = []
        for (var k = 1; k <= n; k++) out.push(k)
        return out
    }
    readonly property var minimized: clients.filter(c => c.workspace.name === "special:minimized")

    function openOverview() { frameStamp++; sel = activeWs > 0 ? activeWs : 1; refresh(); ovOpen = true }
    function closeOverview() { ovOpen = false }
    function gotoWs(id) { dsp("hl.dsp.focus({ workspace = " + id + " })"); closeOverview() }

    property bool swOpen: false
    property int swIdx: 0
    property int swPending: 0
    property bool swWaiting: false
    property bool swEarly: false
    readonly property var swList: clients.filter(c => !c.workspace.name.startsWith("special:") || c.workspace.name === "special:minimized")
                                         .slice().sort((a, b) => a.focusHistoryID - b.focusHistoryID)
    onLoaded: if (swWaiting) {
        swWaiting = false
        if (swList.length < 2 && swPending === 1) { swOpen = false; return }
        swIdx = ((swPending % Math.max(1, swList.length)) + swList.length) % Math.max(1, swList.length)
        if (swEarly) swCommit()
    }
    function swStep(k) {
        if (!swOpen) {
            if (ovOpen) closeOverview()
            swOpen = true; swWaiting = true; swEarly = false; swPending = k > 0 ? 1 : -1; swIdx = 0
            refresh()
            return
        }
        if (swWaiting) { swPending += k; return }
        var n = swList.length
        if (n > 0) swIdx = (swIdx + k + n) % n
    }
    function swCommit() {
        if (!swOpen) return
        if (swWaiting) { swEarly = true; return }
        if (swList.length > 0) focusWin(swList[swIdx])
        swOpen = false
    }
    function swCancel() { swOpen = false; swWaiting = false }

    GlobalShortcut { appid: "rice"; name: "overview"; description: "Workspace overview"
        onPressed: root.ovOpen ? root.closeOverview() : root.openOverview() }
    GlobalShortcut { appid: "rice"; name: "switch-next"; description: "Next window"; onPressed: root.swStep(1) }
    GlobalShortcut { appid: "rice"; name: "switch-prev"; description: "Previous window"; onPressed: root.swStep(-1) }
    GlobalShortcut { appid: "rice"; name: "switch-commit"; description: "Confirm Alt+Tab"; onReleased: root.swCommit() }

    IpcHandler {
        target: "overview"
        function toggle(): void { root.ovOpen ? root.closeOverview() : root.openOverview() }
        function next(): void { root.swStep(1) }
        function prev(): void { root.swStep(-1) }
        function commit(): void { root.swCommit() }
        function cancel(): void { root.swCancel() }
    }

    component WinThumb: ClippingRectangle {
        id: wt
        property var client
        property bool live: false
        property real iconSize: 36
        radius: 10
        color: "#2a2a32"
        readonly property var tl: client ? root.toplevel(client.address) : null
        ScreencopyView {
            id: cap
            anchors.fill: parent
            captureSource: wt.live && wt.tl ? wt.tl.wayland : null
            live: wt.live
            visible: hasContent
        }
        IconImage {
            anchors.centerIn: parent
            visible: !cap.hasContent
            implicitSize: wt.iconSize
            source: wt.client ? root.iconFor(wt.client.class) : ""
        }
    }

    PanelWindow {
        id: ovWin
        visible: root.ovOpen || ovStage.t > 0.001
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "overview"
        WlrLayershell.keyboardFocus: root.ovOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Stage { id: ovStage; view: ovWin; want: root.ovOpen; outMs: 170 }
        Item {
            id: ovRoot
            anchors.fill: parent

            focus: root.ovOpen
            Keys.onPressed: e => {
                var ids = root.wsIds
                var i = ids.indexOf(root.sel), cols = grid.columns
                if (e.key === Qt.Key_Escape) root.closeOverview()
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) root.gotoWs(root.sel)
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) root.sel = ids[Math.min(ids.length - 1, i + 1)]
                else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) root.sel = ids[Math.max(0, i - 1)]
                else if (e.key === Qt.Key_Down) root.sel = ids[Math.min(ids.length - 1, i + cols)]
                else if (e.key === Qt.Key_Up) root.sel = ids[Math.max(0, i - cols)]
                else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) root.gotoWs(e.key - Qt.Key_0)
                else if (e.key === Qt.Key_0) root.gotoWs(10)
                else return
                e.accepted = true
            }

            Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.45 }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: root.closeOverview() }

            Column {
                anchors.centerIn: parent
                spacing: 28
                scale: 0.94 + 0.06 * ovStage.t
                opacity: Math.min(1, ovStage.t * 1.4)

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Workspaces"
                    color: "white"; font.family: "Inter"; font.pixelSize: 22; font.weight: Font.DemiBold
                }

                Grid {
                    id: grid
                    anchors.horizontalCenter: parent.horizontalCenter
                    columns: Math.min(5, root.wsIds.length)
                    spacing: 22
                    readonly property real tileW: Math.min(340, (ovWin.width - 160 - (columns - 1) * spacing) / columns)
                    readonly property real sc: tileW / (root.mon.width / (root.mon.scale || 1))
                    readonly property real tileH: (root.mon.height / (root.mon.scale || 1)) * sc

                    Repeater {
                        model: root.wsIds
                        delegate: Item {
                            id: tile
                            required property int modelData
                            required property int index
                            readonly property int wsId: modelData
                            readonly property bool current: wsId === root.activeWs
                            readonly property bool selected: wsId === root.sel
                            readonly property var wins: root.clients.filter(c => c.workspace.id === tile.wsId)
                                                                     .slice().sort((a, b) => (a.floating ? 1 : 0) - (b.floating ? 1 : 0))
                            readonly property bool dropHover: root.dropWs === wsId
                            width: grid.tileW; height: grid.tileH

                            opacity: 0; scale: 0.9
                            states: State { when: ovStage.up; PropertyChanges { target: tile; opacity: 1; scale: 1 } }
                            transitions: Transition {
                                SequentialAnimation {
                                    PauseAnimation { duration: root.ovOpen ? tile.index * 25 : 0 }
                                    ParallelAnimation {
                                        NumberAnimation { property: "opacity"; duration: 220 }
                                        NumberAnimation { property: "scale"; duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.3 }
                                    }
                                }
                            }

                            ClippingRectangle {
                                anchors.fill: parent
                                radius: 16
                                color: "#16161c"
                                Image {
                                    anchors.fill: parent
                                    source: "file://" + root.frame + "?" + root.frameStamp
                                    sourceSize.width: 400
                                    fillMode: Image.PreserveAspectCrop
                                    cache: false
                                    asynchronous: true
                                    opacity: 0.55
                                }
                                Rectangle { anchors.fill: parent; color: "#000000"; opacity: tileMa.containsMouse || tile.dropHover ? 0.05 : 0.25
                                    Behavior on opacity { NumberAnimation { duration: 150 } } }

                                Repeater {
                                    model: tile.wins
                                    delegate: WinThumb {
                                        id: wthumb
                                        required property var modelData
                                        client: modelData
                                        live: ovWin.visible
                                        iconSize: Math.max(18, Math.min(width, height) * 0.3)
                                        readonly property real hx: (modelData.at[0] - root.mon.x) * grid.sc
                                        readonly property real hy: (modelData.at[1] - root.mon.y) * grid.sc
                                        x: hx; y: hy
                                        width: Math.max(12, modelData.size[0] * grid.sc)
                                        height: Math.max(12, modelData.size[1] * grid.sc)
                                        radius: 7
                                        opacity: root.dragClient && root.dragClient.address === modelData.address ? 0.25 : 1
                                        border.width: dragMa.containsMouse ? 2 : 0
                                        border.color: root.accent

                                        MouseArea {
                                            id: dragMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: root.dragClient ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                                            property point start
                                            onPressed: m => start = Qt.point(m.x, m.y)
                                            onPositionChanged: m => {
                                                if (!pressed) return
                                                if (!root.dragClient && Math.hypot(m.x - start.x, m.y - start.y) > 6) {
                                                    root.dragClient = wthumb.modelData
                                                    ghost.width = wthumb.width; ghost.height = wthumb.height
                                                }
                                                if (!root.dragClient) return
                                                var g = dragMa.mapToItem(ovRoot, m.x, m.y)
                                                ghost.x = g.x - ghost.width / 2; ghost.y = g.y - ghost.height / 2
                                                var p = dragMa.mapToItem(grid, m.x, m.y)
                                                var t = grid.childAt(p.x, p.y)
                                                root.dropWs = t && t.wsId !== undefined && t.wsId !== tile.wsId ? t.wsId : -1
                                            }
                                            onReleased: {
                                                if (root.dragClient) {
                                                    if (root.dropWs > 0)
                                                        root.dsp("hl.dsp.window.move({ workspace = '" + root.dropWs + "', window = 'address:" + root.dragClient.address + "', follow = false })")
                                                    root.dragClient = null; root.dropWs = -1
                                                    root.refresh()
                                                } else { root.focusWin(wthumb.modelData); root.closeOverview() }
                                            }
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                anchors.fill: parent; anchors.margins: -3
                                radius: 19
                                color: "transparent"
                                border.width: tile.dropHover ? 3 : (tile.current || tile.selected ? 2 : 1)
                                border.color: tile.dropHover || tile.selected ? root.accent
                                            : tile.current ? Qt.rgba(1, 1, 1, 0.7) : Qt.rgba(1, 1, 1, 0.12)
                                Behavior on border.color { ColorAnimation { duration: 150 } }
                            }

                            Rectangle {
                                x: 10; y: 10; height: 22; width: Math.max(22, wsNum.implicitWidth + 12); radius: 11
                                color: tile.current ? root.accent : "#99000000"
                                Text {
                                    id: wsNum
                                    anchors.centerIn: parent
                                    text: tile.wsId
                                    color: tile.current ? "#101014" : "white"
                                    font.family: "Inter"; font.pixelSize: 12; font.weight: Font.Bold
                                }
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: tile.wins.length === 0
                                text: "Empty"
                                color: "#80ffffff"; font.family: "Inter"; font.pixelSize: 13
                            }

                            MouseArea {
                                id: tileMa
                                anchors.fill: parent
                                z: -1
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: root.sel = tile.wsId
                                onClicked: root.gotoWs(tile.wsId)
                            }
                        }
                    }
                }

                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.minimized.length > 0
                    spacing: 12
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Minimized"
                        color: "#b3ffffff"; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.Medium
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 14
                        Repeater {
                            model: root.minimized
                            delegate: Rectangle {
                                id: mini
                                required property var modelData
                                width: 200; height: 150; radius: 14
                                color: miniMa.containsMouse ? "#33ffffff" : "#1fffffff"
                                Behavior on color { ColorAnimation { duration: 130 } }
                                WinThumb {
                                    x: 8; y: 8; width: 184; height: 104
                                    client: mini.modelData
                                    live: ovWin.visible
                                }
                                Row {
                                    x: 10; y: 120; spacing: 8
                                    IconImage { implicitSize: 20; source: root.iconFor(mini.modelData.class) }
                                    Text {
                                        width: 150; anchors.verticalCenter: parent.verticalCenter
                                        text: mini.modelData.title || root.nameFor(mini.modelData)
                                        color: "white"; font.family: "Inter"; font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }
                                }
                                MouseArea {
                                    id: miniMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: { root.focusWin(mini.modelData); root.closeOverview() }
                                }
                            }
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Click: go   ·   Drag a window: move it   ·   Esc: close"
                    color: "#80ffffff"; font.family: "Inter"; font.pixelSize: 12
                }
            }

            WinThumb {
                id: ghost
                visible: root.dragClient !== null
                client: root.dragClient
                live: visible
                radius: 8
                scale: 1.06
                border.width: 2; border.color: root.accent
            }
        }
    }

    PanelWindow {
        id: swWin
        visible: root.swOpen || swStage.t > 0.001
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "switcher"
        WlrLayershell.keyboardFocus: root.swOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        mask: Region { item: root.swOpen ? swFull : null }

        Stage { id: swStage; view: swWin; want: root.swOpen && !root.swWaiting; inMs: 520; outMs: 190 }
        Item {
            id: swFull
            anchors.fill: parent
            focus: root.swOpen
            Keys.onReleased: e => { if (e.key === Qt.Key_Alt || e.key === Qt.Key_Meta || e.key === Qt.Key_Super_L) { root.swCommit(); e.accepted = true } }
            Keys.onPressed: e => {
                if (e.key === Qt.Key_Escape) root.swCancel()
                else if (e.key === Qt.Key_Right) root.swStep(1)
                else if (e.key === Qt.Key_Left) root.swStep(-1)
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.swCommit()
                else return
                e.accepted = true
            }
            MouseArea {
                anchors.fill: parent; enabled: root.swOpen
                property real turned: 0
                onClicked: root.swCancel()
                onWheel: w => {
                    turned += w.angleDelta.y + w.angleDelta.x
                    if (Math.abs(turned) >= 120) { root.swStep(turned < 0 ? 1 : -1); turned = 0 }
                }
            }
        }

        Item {
            id: flow
            anchors.fill: parent
            property real pos: root.swIdx
            Behavior on pos { enabled: swStage.t > 0.02; SpringAnimation { spring: 4.2; damping: 0.42; epsilon: 0.002 } }
            readonly property real eye: 1500
            readonly property real cardH: height * 0.46
            readonly property real maxW: width * 0.46
            readonly property var chosen: root.swList.length > 0 ? root.swList[Math.min(root.swIdx, root.swList.length - 1)] : null

            Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.62 * Math.min(1, swStage.t * 1.4) }

            function move(x, y, z) { return Qt.matrix4x4(1, 0, 0, x, 0, 1, 0, y, 0, 0, 1, z, 0, 0, 0, 1) }
            function turnY(deg) { const a = deg * Math.PI / 180, c = Math.cos(a), s = Math.sin(a); return Qt.matrix4x4(c, 0, s, 0, 0, 1, 0, 0, -s, 0, c, 0, 0, 0, 0, 1) }
            function turnX(deg) { const a = deg * Math.PI / 180, c = Math.cos(a), s = Math.sin(a); return Qt.matrix4x4(1, 0, 0, 0, 0, c, -s, 0, 0, s, c, 0, 0, 0, 0, 1) }
            readonly property matrix4x4 seen: move(width / 2, height * 0.46, 0).times(Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, -1 / eye, 1))

            Repeater {
                model: root.swList
                delegate: Item {
                    id: card
                    required property var modelData
                    required property int index
                    readonly property bool mini: modelData.workspace.name === "special:minimized"
                    readonly property real d: index - flow.pos
                    readonly property real near: Math.max(-1, Math.min(1, d))
                    readonly property real far: Math.abs(d) - Math.abs(near)
                    readonly property real ratio: Math.max(0.45, Math.min(2.4, modelData.size[0] / Math.max(1, modelData.size[1])))
                    readonly property bool front: index === root.swIdx
                    readonly property real mx: front && ma.containsMouse ? ma.mouseX / width * 2 - 1 : 0
                    readonly property real my: front && ma.containsMouse ? ma.mouseY / height * 2 - 1 : 0
                    property real leanX: mx
                    property real leanY: my
                    Behavior on leanX { SmoothedAnimation { velocity: -1; duration: 180 } }
                    Behavior on leanY { SmoothedAnimation { velocity: -1; duration: 180 } }

                    width: Math.min(flow.maxW, flow.cardH * ratio)
                    height: width / ratio
                    z: -Math.abs(d)
                    visible: opacity > 0.01
                    opacity: Math.min(1, swStage.t * 1.6) * Math.max(0, Math.min(1, 5.2 - Math.abs(d)))
                    transform: Matrix4x4 {
                        matrix: flow.seen
                            .times(flow.move((card.near * flow.width * 0.29 + (card.d < 0 ? -1 : 1) * card.far * flow.width * 0.095) * (0.35 + 0.65 * swStage.t), 40 * (1 - swStage.t), -Math.abs(card.near) * 330 - card.far * 90 - 500 * (1 - swStage.t)))
                            .times(flow.turnX(-6 * card.leanY))
                            .times(flow.turnY(-54 * card.near + 9 * card.leanX))
                            .times(flow.move(-card.width / 2, -card.height / 2, 0))
                    }

                    WinThumb {
                        id: shot
                        anchors.fill: parent
                        radius: 16
                        client: card.modelData
                        live: swWin.visible && Math.abs(card.d) < 2.5
                        iconSize: 72
                    }
                    Rectangle { anchors.fill: parent; radius: 16; color: "black"; opacity: Math.min(0.6, 0.2 * Math.abs(card.near) + 0.12 * card.far + (card.mini ? 0.2 : 0)) }
                    Rectangle {
                        anchors.fill: parent; radius: 16; color: "transparent"
                        border.width: 2
                        border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 1 - Math.abs(card.near))
                    }
                    Rectangle { anchors.fill: parent; radius: 16; color: "transparent"; border.width: 1; border.color: "#4dffffff"; opacity: Math.abs(card.near) }
                    ShaderEffectSource {
                        id: mirror
                        sourceItem: shot
                        width: parent.width; height: parent.height
                        textureMirroring: ShaderEffectSource.NoMirroring
                        visible: false
                    }
                    Rectangle {
                        id: fade
                        width: parent.width; height: parent.height
                        visible: false; layer.enabled: true
                        gradient: Gradient { GradientStop { position: 0; color: "white" } GradientStop { position: 0.32; color: "transparent" } }
                    }
                    MultiEffect {
                        y: parent.height + 10
                        width: parent.width; height: parent.height
                        source: mirror
                        maskEnabled: true; maskSource: fade
                        maskThresholdMin: 0.5; maskSpreadAtMin: 1
                        opacity: 0.22 * (1 - 0.5 * Math.abs(card.near))
                    }
                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { root.swIdx = card.index; root.swCommit() }
                    }
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.8
                width: label.width + 36; height: 60; radius: 20
                color: "#e6141417"; border.width: 1; border.color: "#2effffff"
                visible: flow.chosen !== null
                opacity: Math.min(1, swStage.t * 1.4)
                Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                Row {
                    id: label
                    anchors.centerIn: parent
                    spacing: 12
                    IconImage { implicitSize: 32; anchors.verticalCenter: parent.verticalCenter; source: flow.chosen ? root.iconFor(flow.chosen.class) : "" }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text { text: flow.chosen ? root.nameFor(flow.chosen) : ""; color: "white"; font.family: "Inter"; font.pixelSize: 15; font.weight: Font.DemiBold }
                        Text {
                            width: Math.min(implicitWidth, 460); elide: Text.ElideRight; textFormat: Text.PlainText
                            text: !flow.chosen ? "" : (flow.chosen.workspace.name === "special:minimized" ? "Minimized" : "Workspace " + flow.chosen.workspace.name) + "   ·   " + flow.chosen.title
                            color: "#99ffffff"; font.family: "Inter"; font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }
}
