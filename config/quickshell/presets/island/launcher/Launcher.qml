import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root

    readonly property string font: "Inter"
    readonly property string home: Quickshell.env("HOME")

    property color accent: "#c4b5fd"
    FileView {
        path: root.home + "/.cache/rice/palette"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const c = text().trim().split(/\s+/)[0] || ""
            if (/^[0-9a-f]{6}$/i.test(c)) root.accent = "#" + c
        }
    }

    property var usage: ({})
    FileView {
        id: usageFile
        path: root.home + "/.cache/quickshell/launcher-usage.json"
        printErrors: false
        onLoaded: { try { root.usage = JSON.parse(text()) || {} } catch (e) { root.usage = {} } }
    }
    function bump(id) {
        const u = Object.assign({}, usage)
        const e = u[id] || { n: 0, t: 0 }
        u[id] = { n: e.n + 1, t: Date.now() }
        usage = u
        usageFile.setText(JSON.stringify(u))
    }
    function freq(id) {
        const e = usage[id]
        if (!e) return 0
        const days = (Date.now() - e.t) / 86400000
        return e.n * Math.pow(0.5, days / 14)
    }

    function norm(s) { return (s || "").toLocaleLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "") }
    function fuzzy(h, q) {
        for (let st = 0; st < h.length; st++) {
            if (h[st] !== q[0] || (st > 0 && h[st - 1] !== " " && h[st - 1] !== "-")) continue
            let j = 1, i = st + 1
            for (; i < h.length && j < q.length; i++) if (h[i] === q[j]) j++
            if (j === q.length && (i - st) <= q.length * 2) return true
        }
        return false
    }
    function score(e, q) {
        const name = norm(e.name)
        if (name.startsWith(q)) return 100
        if ((" " + name).includes(" " + q)) return 85
        if (name.includes(q)) return 70
        const extra = norm([e.genericName, e.comment].concat(e.keywords || []).join(" "))
        if (extra.includes(q)) return 45
        if (q.length >= 2 && fuzzy(name, q)) return 30
        return 0
    }

    function calc(q) {
        const t = q.replace(/\s+/g, "")
        if (!/^[-+*/%^().,\d]+$/.test(t) || !/\d/.test(t) || !/[-+*/%^]/.test(t.replace(/^-/, ""))) return null
        try {
            const v = Function('"use strict"; return (' + t.replace(/,/g, ".").replace(/\^/g, "**") + ")")()
            if (typeof v !== "number" || !isFinite(v)) return null
            return Math.round(v * 1e10) / 1e10
        } catch (e) { return null }
    }

    PanelWindow {
        id: win

        property bool shown: false
        property real p: 0
        property string query: ""
        property int sel: 0
        signal opened()

        readonly property string q: root.norm(query.trim())
        readonly property var apps: DesktopEntries.applications.values

        readonly property var gridApps: {
            const u = root.usage
            return apps.slice().sort((a, b) => (root.freq(b.id) - root.freq(a.id)) || a.name.localeCompare(b.name))
        }
        readonly property var results: {
            if (q === "") return []
            const out = []
            const c = root.calc(query)
            if (c !== null) out.push({ kind: "calc", title: c.toLocaleString(Qt.locale("en_US"), "f", c % 1 === 0 ? 0 : 6).replace(/,?0+$/, ""), raw: String(c), sub: query.trim() + " =" })
            const u = root.usage
            const scored = []
            for (const e of apps) {
                const s = root.score(e, q)
                if (s > 0) scored.push({ e: e, s: s + Math.min(25, root.freq(e.id) * 3) })
            }
            scored.sort((a, b) => (b.s - a.s) || a.e.name.localeCompare(b.e.name))
            for (const r of scored.slice(0, 40))
                out.push({ kind: "app", entry: r.e, title: r.e.name, sub: r.e.genericName || r.e.comment || "", icon: r.e.icon })
            out.push({ kind: "web", title: "Search “" + query.trim() + "” on the web", sub: "Brave Search" })
            return out
        }
        readonly property int count: q === "" ? gridApps.length : results.length

        onQueryChanged: sel = 0

        anchors { top: true; bottom: true; left: true; right: true }
        screen: Quickshell.screens[0]
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        visible: shown || p > 0.001
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "rice-launcher"
        WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Behavior on p {
            NumberAnimation {
                duration: win.shown ? 420 : 170
                easing.type: win.shown ? Easing.OutBack : Easing.InCubic
                easing.overshoot: 0.9
            }
        }

        function open() {
            query = ""
            search.text = ""
            sel = 0
            grid.positionViewAtBeginning()
            shown = true
            p = 1
            opened()
            Qt.callLater(() => search.forceActiveFocus())
        }
        function close() { shown = false; p = 0 }
        function toggle() { shown ? close() : open() }

        function activate(i) {
            if (q === "") {
                const e = gridApps[i]
                if (!e) return
                root.bump(e.id); e.execute(); close()
                return
            }
            const r = results[i]
            if (!r) return
            if (r.kind === "app") { root.bump(r.entry.id); r.entry.execute() }
            else if (r.kind === "calc") Quickshell.execDetached(["wl-copy", r.raw])
            else if (r.kind === "web") Qt.openUrlExternally("https://search.brave.com/search?q=" + encodeURIComponent(query.trim()))
            close()
        }

        function move(d) {
            const n = count
            if (n === 0) return
            sel = Math.max(0, Math.min(n - 1, sel + d))
            if (q === "") grid.positionViewAtIndex(sel, GridView.Contain)
            else list.positionViewAtIndex(sel, ListView.Contain)
        }

        Component.onCompleted: if (Quickshell.env("QUICKSHELL_LAUNCHER_OPEN") === "1") open()

        IpcHandler {
            target: "launcher"
            function toggle(): void { win.toggle() }
            function open(): void { win.open() }
            function close(): void { win.close() }
            function search(text: string): void { win.open(); search.text = text }
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 0.38 * Math.min(1, win.p)
            MouseArea { anchors.fill: parent; enabled: win.shown; onClicked: win.close() }
        }

        Item {
            id: card
            width: 760
            height: 600
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.17 + (1 - win.p) * 26
            opacity: Math.min(1, win.p * 1.4)
            scale: 0.94 + 0.06 * win.p
            transformOrigin: Item.Top

            MouseArea { anchors.fill: parent }

            Rectangle {
                anchors.fill: parent
                radius: 30
                color: "#d916161b"
                border.width: 1
                border.color: "#1fffffff"
            }
            Rectangle {
                anchors.fill: parent; radius: 30
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.10) }
                    GradientStop { position: 0.35; color: "#00000000" }
                }
            }

            Item {
                id: head
                x: 22; y: 20
                width: parent.width - 44; height: 56

                Rectangle {
                    anchors.fill: parent; radius: 18
                    color: "#12ffffff"
                    border.width: 1
                    border.color: search.activeFocus ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.55) : "#14ffffff"
                    Behavior on border.color { ColorAnimation { duration: 200 } }
                }

                Shape {
                    x: 18; anchors.verticalCenter: parent.verticalCenter
                    width: 22; height: 22
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: root.accent; strokeWidth: 2.4
                        fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathSvg { path: "M9.5 3 A6.5 6.5 0 1 1 9.49 3 Z M14.5 14.5 L20 20" }
                    }
                }

                TextInput {
                    id: search
                    x: 54; width: parent.width - 54 - 110
                    anchors.verticalCenter: parent.verticalCenter
                    color: "white"
                    selectionColor: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.4)
                    font.family: root.font; font.pixelSize: 20
                    clip: true
                    onTextChanged: win.query = text

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Search apps, calculate…"
                        color: "#59ffffff"
                        font: search.font
                        opacity: search.text.length === 0 ? 1 : 0
                        x: search.text.length === 0 ? 0 : 12
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                        Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    }

                    Keys.onPressed: ev => {
                        const gridMode = win.q === ""
                        if (ev.key === Qt.Key_Escape) { win.close(); ev.accepted = true }
                        else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) { win.activate(win.sel); ev.accepted = true }
                        else if (ev.key === Qt.Key_Down || ev.key === Qt.Key_Tab) { win.move(gridMode ? grid.cols : 1); ev.accepted = true }
                        else if (ev.key === Qt.Key_Up || ev.key === Qt.Key_Backtab) { win.move(gridMode ? -grid.cols : -1); ev.accepted = true }
                        else if (gridMode && ev.key === Qt.Key_Right) { win.move(1); ev.accepted = true }
                        else if (gridMode && ev.key === Qt.Key_Left) { win.move(-1); ev.accepted = true }
                    }
                }

                Rectangle {
                    anchors.right: parent.right; anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: countText.implicitWidth + 20; height: 28; radius: 14
                    color: "#14ffffff"
                    Text {
                        id: countText
                        anchors.centerIn: parent
                        readonly property int n: win.results.filter(r => r.kind === "app").length
                        text: win.q === "" ? win.count + " apps"
                            : n === 0 ? "no apps" : n + (n > 1 ? " apps" : " app")
                        color: "#99ffffff"
                        font.family: root.font; font.pixelSize: 12; font.weight: Font.Medium
                    }
                }
            }

            Item {
                id: body
                x: 14; y: head.y + head.height + 14
                width: parent.width - 28
                height: parent.height - y - 46
                clip: true

                GridView {
                    id: grid
                    readonly property int cols: 6
                    anchors.fill: parent
                    anchors.topMargin: 4
                    opacity: win.q === "" ? 1 : 0
                    visible: opacity > 0.01
                    scale: win.q === "" ? 1 : 0.97
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                    Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                    cellWidth: width / cols
                    cellHeight: 118
                    model: win.gridApps
                    currentIndex: win.q === "" ? win.sel : -1
                    boundsBehavior: Flickable.StopAtBounds
                    flickDeceleration: 2400
                    highlightFollowsCurrentItem: true
                    highlightMoveDuration: 170
                    highlight: Rectangle {
                        radius: 22
                        color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.16)
                        border.width: 1
                        border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.35)
                    }

                    delegate: Item {
                        id: tile
                        required property var modelData
                        required property int index
                        width: grid.cellWidth; height: grid.cellHeight

                        property real appear: 1
                        Connections {
                            target: win
                            function onOpened() { if (tile.index < 36) { tile.appear = 0; tileIn.restart() } }
                        }
                        SequentialAnimation {
                            id: tileIn
                            PauseAnimation { duration: 60 + Math.min(tile.index, 36) * 11 }
                            NumberAnimation { target: tile; property: "appear"; to: 1; duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.3 }
                        }

                        Item {
                            anchors.fill: parent
                            opacity: tile.appear
                            scale: 0.8 + 0.2 * tile.appear * (tMa.pressed ? 0.94 : 1)
                            Behavior on scale { NumberAnimation { duration: 120 } }

                            Image {
                                id: ico
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 18
                                width: 54; height: 54
                                source: Quickshell.iconPath(tile.modelData.icon, "application-x-executable")
                                sourceSize.width: 128; sourceSize.height: 128
                                asynchronous: true; smooth: true; mipmap: true
                                scale: tMa.containsMouse || tile.index === win.sel ? 1.08 : 1
                                Behavior on scale { SpringAnimation { spring: 5; damping: 0.35; epsilon: 0.003 } }
                            }
                            Text {
                                anchors.top: ico.bottom; anchors.topMargin: 10
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width - 16
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: tile.modelData.name
                                color: tile.index === win.sel ? "white" : "#d9ffffff"
                                font.family: root.font; font.pixelSize: 13; font.weight: Font.Medium
                            }
                        }
                        MouseArea {
                            id: tMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: win.sel = tile.index
                            onClicked: win.activate(tile.index)
                        }
                    }
                }

                ListView {
                    id: list
                    anchors.fill: parent
                    opacity: win.q !== "" ? 1 : 0
                    visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                    model: win.results
                    currentIndex: win.q !== "" ? win.sel : -1
                    spacing: 4
                    boundsBehavior: Flickable.StopAtBounds
                    highlightFollowsCurrentItem: true
                    highlightMoveDuration: 150
                    highlightMoveVelocity: -1
                    highlight: Rectangle {
                        radius: 18
                        color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.16)
                        border.width: 1
                        border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.35)
                    }

                    add: Transition {
                        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
                        NumberAnimation { property: "x"; from: 14; to: 0; duration: 260; easing.type: Easing.OutCubic }
                    }
                    displaced: Transition { NumberAnimation { properties: "y"; duration: 200; easing.type: Easing.OutCubic } }

                    delegate: Item {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool cur: index === win.sel
                        width: list.width
                        height: modelData.kind === "calc" ? 84 : 62

                        Item {
                            x: 14; width: 44; height: 44
                            anchors.verticalCenter: parent.verticalCenter
                            Image {
                                anchors.fill: parent
                                visible: row.modelData.kind === "app"
                                source: row.modelData.kind === "app" ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
                                sourceSize.width: 96; sourceSize.height: 96
                                asynchronous: true; smooth: true; mipmap: true
                            }
                            Rectangle {
                                anchors.fill: parent
                                visible: row.modelData.kind !== "app"
                                radius: 13
                                color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.2)
                                Text {
                                    anchors.centerIn: parent
                                    text: row.modelData.kind === "calc" ? "=" : "↗"
                                    color: root.accent
                                    font.family: root.font; font.pixelSize: 22; font.weight: Font.Bold
                                }
                            }
                        }

                        Column {
                            x: 74
                            width: parent.width - 74 - 120
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Text {
                                visible: row.modelData.kind === "calc"
                                text: row.modelData.sub
                                color: "#80ffffff"
                                font.family: root.font; font.pixelSize: 13
                            }
                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: row.modelData.title
                                color: "white"
                                font.family: root.font
                                font.pixelSize: row.modelData.kind === "calc" ? 30 : 15
                                font.weight: row.modelData.kind === "calc" ? Font.DemiBold : Font.Medium
                            }
                            Text {
                                visible: row.modelData.kind !== "calc" && row.modelData.sub !== ""
                                width: parent.width
                                elide: Text.ElideRight
                                text: row.modelData.sub
                                color: "#80ffffff"
                                font.family: root.font; font.pixelSize: 12
                            }
                        }

                        Text {
                            anchors.right: parent.right; anchors.rightMargin: 18
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.kind === "calc" ? "Copy ↵" : row.modelData.kind === "web" ? "Search ↵" : "Open ↵"
                            color: root.accent
                            font.family: root.font; font.pixelSize: 12; font.weight: Font.DemiBold
                            opacity: row.cur ? 1 : 0
                            x: row.cur ? 0 : 8
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: win.sel = row.index
                            onClicked: win.activate(row.index)
                        }
                    }
                }
            }

            Row {
                anchors.left: parent.left; anchors.leftMargin: 26
                anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                spacing: 18
                Repeater {
                    model: [["↵", "Open"], ["↑↓←→", "Browse"], ["Esc", "Close"]]
                    Row {
                        required property var modelData
                        spacing: 7
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: kc.implicitWidth + 12; height: 20; radius: 6
                            color: "#1affffff"
                            Text { id: kc; anchors.centerIn: parent; text: modelData[0]; color: "#ccffffff"; font.family: root.font; font.pixelSize: 11; font.weight: Font.DemiBold }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData[1]; color: "#73ffffff"
                            font.family: root.font; font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }
}
