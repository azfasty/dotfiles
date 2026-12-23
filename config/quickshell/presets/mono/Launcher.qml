import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core.services

PanelWindow {
    id: lw
    property var t
    property bool shown: false
    property string query: ""
    property int sel: 0
    readonly property var results: query.trim() === ""
        ? Apps.sorted.slice(0, 10).map(e => ({ kind: "app", title: e.name, sub: e.genericName || e.comment || "", icon: e.icon, entry: e }))
        : Apps.search(query, 30)
    readonly property string prompt: Sys.user + "@" + (Sys.host !== "" ? Sys.host : "arch") + ":~$ "

    function open() { query = ""; field.text = ""; sel = 0; shown = true; Qt.callLater(() => field.forceActiveFocus()) }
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
    visible: shown
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mono-launcher"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle { anchors.fill: parent; color: "black"; opacity: 0.45 }
    MouseArea { anchors.fill: parent; enabled: lw.shown; onClicked: lw.close() }

    Box {
        id: card
        t: lw.t
        title: "run"
        tag: lw.results.length + (lw.query.trim() === "" ? " recent" : " results")
        width: 700
        height: 64 + Math.min(lw.results.length, 10) * 26 + (lw.results.length > 0 ? 18 : 0)
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.2
        Connections { target: lw; function onShownChanged() { if (lw.shown) card.boot() } }
        MouseArea { anchors.fill: parent }

        Row {
            id: head
            width: parent.width; height: 22
            Text { id: ps; text: lw.prompt; color: lw.t.dim; font.family: lw.t.mono; font.pixelSize: 15; anchors.verticalCenter: parent.verticalCenter }
            TextInput {
                id: field
                width: parent.width - ps.width
                anchors.verticalCenter: parent.verticalCenter
                color: lw.t.fg; selectionColor: "#55ffffff"
                font.family: lw.t.mono; font.pixelSize: 15
                cursorVisible: false
                clip: true
                onTextChanged: lw.query = text
                Rectangle {
                    x: field.cursorRectangle.x; y: field.cursorRectangle.y
                    width: 9; height: field.cursorRectangle.height
                    color: lw.t.fg
                    visible: lw.shown && blink.on
                    Timer { id: blink; property bool on: true; interval: 530; repeat: true; running: lw.shown; onTriggered: on = !on }
                }
                Keys.onPressed: e => {
                    blink.on = true
                    if (e.key === Qt.Key_Escape) lw.close()
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) lw.run(lw.sel)
                    else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) lw.move(1)
                    else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) lw.move(-1)
                    else return
                    e.accepted = true
                }
            }
        }
        Rectangle { id: sep; anchors.top: head.bottom; anchors.topMargin: 8; width: parent.width; height: 1; color: lw.t.faint; visible: lw.results.length > 0 }
        ListView {
            id: list
            anchors.top: sep.bottom; anchors.topMargin: 6; anchors.bottom: parent.bottom
            width: parent.width
            clip: true
            model: lw.results
            currentIndex: lw.sel
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            highlight: Rectangle { color: lw.t.fg }
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool cur: index === lw.sel
                width: list.width; height: 26
                visible: false
                Timer { running: true; interval: 12 + Math.min(row.index, 12) * 16; onTriggered: row.visible = true }
                Text {
                    id: kind
                    x: 6; width: 44; anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.kind === "calc" ? "=" : row.modelData.kind === "web" ? "web" : "app"
                    color: row.cur ? "#000000" : lw.t.dim; font.family: lw.t.mono; font.pixelSize: 12
                }
                Text {
                    id: ttl
                    anchors.left: kind.right; anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, 300); elide: Text.ElideRight
                    text: row.modelData.title
                    color: row.cur ? "#000000" : lw.t.fg; font.family: lw.t.mono; font.pixelSize: 13; font.bold: row.cur
                }
                Text {
                    anchors.left: ttl.right; anchors.leftMargin: 14; anchors.right: parent.right; anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: row.modelData.sub
                    color: row.cur ? "#333333" : lw.t.dim; font.family: lw.t.mono; font.pixelSize: 11
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: lw.sel = row.index; onClicked: lw.run(row.index) }
            }
        }
    }
}
