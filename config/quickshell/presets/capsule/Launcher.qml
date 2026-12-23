import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core.services
import qs.core.ui

PanelWindow {
    id: lw
    property var cap
    property bool shown: false
    property string query: ""
    property int sel: 0
    property var results: []
    Binding {
        target: lw; property: "results"; when: lw.shown; restoreMode: Binding.RestoreNone
        value: (lw.query.trim() === ""
            ? Apps.sorted.slice(0, 8).map(e => ({ kind: "app", title: e.name, sub: e.genericName || e.comment || "", icon: e.icon, entry: e }))
            : Apps.search(lw.query, 30)).map(r => Object.assign(r, { key: r.kind === "app" ? r.entry.id : r.kind }))
    }

    Stage { id: stage; view: lw; want: lw.shown; inMs: 640; outMs: 230; inEase: Easing.Linear; outEase: Easing.Linear }
    readonly property real t: stage.t
    readonly property real e: stage.up ? 1 - Math.pow(1 - t, 5) : t * t * (3 - 2 * t)
    readonly property bool settled: stage.up && t > 0.75
    function k(i) { const v = Math.max(0, Math.min(1, (t * 640 - 70 - Math.min(i, 8) * 30) / 330)); return 1 - Math.pow(1 - v, 4) }

    property point at: Qt.point(-1, -1)
    function hover(p, i) {
        if (at.x >= 0 && Math.abs(p.x - at.x) + Math.abs(p.y - at.y) < 6) return
        if (at.x >= 0) sel = i
        at = p
    }

    function open() { query = ""; field.text = ""; sel = 0; at = Qt.point(-1, -1); shown = true; Qt.callLater(() => field.forceActiveFocus()) }
    function close() { shown = false }
    function run(i) { const r = results[i]; if (!r) return; Apps.launch(r); close() }
    function move(d) { if (results.length === 0) return; sel = Math.max(0, Math.min(results.length - 1, sel + d)); list.positionViewAtIndex(sel, ListView.Contain) }
    onQueryChanged: sel = 0
    Component.onCompleted: if (Quickshell.env("QUICKSHELL_LAUNCHER_OPEN") === "1") open()

    IpcHandler {
        target: "launcher"
        function toggle(): void { lw.shown ? lw.close() : lw.open() }
        function open(): void { lw.open() }
        function close(): void { lw.close() }
        function search(text: string): void { lw.open(); field.text = text }
    }

    screen: Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: shown || t > 0.001
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "capsule-launcher"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle { anchors.fill: parent; color: "black"; opacity: 0.35 * Math.min(1, lw.t * 2) }
    MouseArea { anchors.fill: parent; enabled: lw.shown; onClicked: lw.close() }

    Rectangle {
        id: card
        width: 640
        property real rows: lw.results.length > 0 ? Math.min(lw.results.length, 8) * 56 + 40 : 0
        Behavior on rows { enabled: lw.settled; NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }
        height: 68 + rows * lw.e
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.2 + 18 * (1 - lw.e)
        radius: 26
        color: lw.cap.panelBg
        border.width: 1; border.color: "#33ffffff"
        clip: true
        opacity: Math.min(1, lw.e * 2.4)
        scale: 0.96 + 0.04 * lw.e
        transformOrigin: Item.Top
        MouseArea { anchors.fill: parent }

        Item {
            id: head
            width: parent.width; height: 68
            Icon { id: si; x: 24; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 22; color: lw.cap.dim }
            TextInput {
                id: field
                anchors.left: si.right; anchors.leftMargin: 14; anchors.right: parent.right; anchors.rightMargin: 24
                anchors.verticalCenter: parent.verticalCenter
                color: lw.cap.fg; selectionColor: "#55ffffff"
                font.family: lw.cap.sans; font.pixelSize: 22
                clip: true
                onTextChanged: lw.query = text
                Text { visible: field.text === ""; text: "Search, calculate…"; color: "#59ffffff"; font: field.font; anchors.verticalCenter: parent.verticalCenter }
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Escape) lw.close()
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) lw.run(lw.sel)
                    else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) lw.move(1)
                    else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) lw.move(-1)
                    else return
                    e.accepted = true
                }
            }
        }
        Rectangle { anchors.top: head.bottom; width: parent.width; height: 1; color: "#1fffffff"; visible: lw.results.length > 0 }
        Text {
            id: sect
            anchors.top: head.bottom; anchors.topMargin: 12; x: 24
            visible: lw.results.length > 0
            text: lw.query.trim() === "" ? "RECENT" : "RESULTS"
            color: lw.cap.dim; font.family: lw.cap.mono; font.pixelSize: 10; font.letterSpacing: 1.5
        }
        ListView {
            id: list
            anchors.top: sect.bottom; anchors.topMargin: 6; anchors.bottom: parent.bottom; anchors.bottomMargin: 8
            x: 10; width: parent.width - 20
            clip: true
            model: ScriptModel { values: lw.results.map((r, i) => i) }
            function sync() { if (currentIndex !== lw.sel) currentIndex = lw.sel }
            onCurrentIndexChanged: Qt.callLater(sync)
            onCountChanged: Qt.callLater(sync)
            Connections { target: lw; function onSelChanged() { list.sync() } function onResultsChanged() { Qt.callLater(list.sync) } }
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 180
            highlightMoveVelocity: -1
            highlight: Rectangle { radius: 14; color: "#1fffffff"; border.width: 1; border.color: "#26ffffff" }
            delegate: Item {
                id: row
                required property int index
                width: list.width; height: 56
                readonly property var d: lw.results[index] || last
                property var last: ({})
                readonly property string key: d.key || ""
                property real fresh: 1
                onKeyChanged: { last = d; if (lw.settled) swap.restart() }
                NumberAnimation { id: swap; target: row; property: "fresh"; from: 0; to: 1; duration: 240; easing.type: Easing.OutCubic }
                readonly property real k: lw.k(index)
                Item {
                    anchors.fill: parent
                    opacity: row.k * (0.15 + 0.85 * row.fresh)
                    transform: Translate { y: 16 * (1 - row.k) + 5 * (1 - row.fresh) }
                    Item {
                        id: icb; x: 14; width: 34; height: 34; anchors.verticalCenter: parent.verticalCenter
                        Image { anchors.fill: parent; visible: row.d.kind === "app"; source: row.d.kind === "app" && row.d.entry ? Apps.iconPath(row.d.entry) : ""; sourceSize: Qt.size(68, 68); asynchronous: true }
                        Rectangle { anchors.fill: parent; radius: 10; visible: row.d.kind !== "app"; color: "#22ffffff"
                            Text { anchors.centerIn: parent; text: row.d.kind === "calc" ? "=" : "↗"; color: lw.cap.fg; font.pixelSize: 18; font.weight: Font.Bold } }
                    }
                    Column {
                        anchors.left: icb.right; anchors.leftMargin: 14; anchors.right: hint.left; anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter; spacing: 1
                        Text { width: parent.width; text: row.d.title; elide: Text.ElideRight; color: lw.cap.fg; font.family: lw.cap.sans; font.pixelSize: row.d.kind === "calc" ? 20 : 14; font.weight: Font.Medium }
                        Text { width: parent.width; visible: text !== ""; text: row.d.sub; elide: Text.ElideRight; color: lw.cap.dim; font.family: lw.cap.sans; font.pixelSize: 11 }
                    }
                    Text {
                        id: hint
                        anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
                        text: row.d.kind === "calc" ? "copy ↵" : row.d.kind === "web" ? "search ↵" : "open ↵"
                        opacity: row.index === lw.sel ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                        color: lw.cap.dim; font.family: lw.cap.mono; font.pixelSize: 11
                    }
                    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: lw.hover(mapToItem(card, mouseX, mouseY), row.index); onPositionChanged: m => lw.hover(mapToItem(card, m.x, m.y), row.index); onClicked: lw.run(row.index) }
                }
            }
        }
    }
}
