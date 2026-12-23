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
    readonly property var results: query.trim() === ""
        ? Apps.sorted.slice(0, 8).map(e => ({ kind: "app", title: e.name, sub: e.genericName || e.comment || "", icon: e.icon, entry: e }))
        : Apps.search(query, 30)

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
    visible: shown || card.opacity > 0.01
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "capsule-launcher"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle { anchors.fill: parent; color: "black"; opacity: lw.shown ? 0.35 : 0; Behavior on opacity { NumberAnimation { duration: 180 } } }
    MouseArea { anchors.fill: parent; enabled: lw.shown; onClicked: lw.close() }

    Rectangle {
        id: card
        width: 640
        height: 68 + (lw.results.length > 0 ? Math.min(lw.results.length, 8) * 56 + 40 : 0)
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.2
        radius: 26
        color: lw.cap.panelBg
        border.width: 1; border.color: "#33ffffff"
        clip: true
        opacity: lw.shown ? 1 : 0
        scale: lw.shown ? 1 : 0.9
        Behavior on opacity { NumberAnimation { duration: lw.shown ? 200 : 120 } }
        Behavior on scale { NumberAnimation { duration: lw.shown ? 420 : 140; easing.type: lw.shown ? Easing.OutBack : Easing.InCubic; easing.overshoot: 1.4 } }
        Behavior on height { NumberAnimation { duration: 260; easing.type: Easing.OutQuint } }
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
            model: lw.results
            currentIndex: lw.sel
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 120
            highlight: Rectangle { radius: 14; color: "#1fffffff"; border.width: 1; border.color: "#26ffffff" }
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                width: list.width; height: 56
                opacity: 0
                transform: Translate { id: slide; x: 18 }
                Component.onCompleted: appear.start()
                ParallelAnimation {
                    id: appear
                    SequentialAnimation { PauseAnimation { duration: Math.min(row.index, 8) * 28 } NumberAnimation { target: row; property: "opacity"; to: 1; duration: 220; easing.type: Easing.OutCubic } }
                    SequentialAnimation { PauseAnimation { duration: Math.min(row.index, 8) * 28 } NumberAnimation { target: slide; property: "x"; to: 0; duration: 380; easing.type: Easing.OutQuint } }
                }
                Item {
                    id: icb; x: 14; width: 34; height: 34; anchors.verticalCenter: parent.verticalCenter
                    Image { anchors.fill: parent; visible: row.modelData.kind === "app"; source: row.modelData.kind === "app" ? Apps.iconPath(row.modelData.entry) : ""; sourceSize: Qt.size(68, 68); asynchronous: true }
                    Rectangle { anchors.fill: parent; radius: 10; visible: row.modelData.kind !== "app"; color: "#22ffffff"
                        Text { anchors.centerIn: parent; text: row.modelData.kind === "calc" ? "=" : "↗"; color: lw.cap.fg; font.pixelSize: 18; font.weight: Font.Bold } }
                }
                Column {
                    anchors.left: icb.right; anchors.leftMargin: 14; anchors.right: hint.left; anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter; spacing: 1
                    Text { width: parent.width; text: row.modelData.title; elide: Text.ElideRight; color: lw.cap.fg; font.family: lw.cap.sans; font.pixelSize: row.modelData.kind === "calc" ? 20 : 14; font.weight: Font.Medium }
                    Text { width: parent.width; visible: text !== ""; text: row.modelData.sub; elide: Text.ElideRight; color: lw.cap.dim; font.family: lw.cap.sans; font.pixelSize: 11 }
                }
                Text {
                    id: hint
                    anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.kind === "calc" ? "copy ↵" : row.modelData.kind === "web" ? "search ↵" : "open ↵"
                    opacity: row.index === lw.sel ? 1 : 0
                    color: lw.cap.dim; font.family: lw.cap.mono; font.pixelSize: 11
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: lw.sel = row.index; onClicked: lw.run(row.index) }
            }
        }
    }
}
