import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services

PanelWindow {
    id: wp
    property var t
    readonly property bool shown: t.wallsOpen
    property string filter: ""
    property string query: ""
    readonly property var filters: [""].concat(["recent"]).concat(Walls.colorNames)

    readonly property var items: {
        let l = Walls.list
        if (filter === "recent") {
            const idx = {}
            Walls.list.forEach(e => idx[e.path] = e)
            l = Walls.history.map(p => idx[p]).filter(e => !!e)
        } else if (filter !== "") {
            l = l.filter(e => Walls.colors[e.path] === filter)
        }
        const q = query.trim().toLowerCase()
        if (q !== "") l = l.filter(e => e.name.toLowerCase().indexOf(q) >= 0)
        return l
    }
    readonly property var focused: list.currentIndex >= 0 && list.currentIndex < items.length ? items[list.currentIndex] : null

    function syncIndex() { list.currentIndex = Math.max(0, items.findIndex(e => e.path === Walls.current)); centerLater.restart() }
    Timer { id: centerLater; interval: 40; onTriggered: list.positionViewAtIndex(list.currentIndex, ListView.Center) }
    function move(d) { if (items.length > 0) list.currentIndex = Math.max(0, Math.min(items.length - 1, list.currentIndex + d)) }
    function apply() { if (focused) { Walls.set(focused.path); t.wallsOpen = false } }
    function cycle(d) { const i = filters.indexOf(filter); filter = filters[(i + d + filters.length) % filters.length] }
    function fname(f) { return f === "" ? "all" : f === "recent" ? "recent" : f }
    onItemsChanged: Qt.callLater(syncIndex)
    onShownChanged: if (shown) {
        filter = ""; field.text = ""
        Walls.refresh()
        syncIndex()
        card.boot(); rows.restart()
        keys.forceActiveFocus()
    }

    screen: Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: shown
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mono-walls"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle { anchors.fill: parent; color: "black"; opacity: 0.55 }
    MouseArea { anchors.fill: parent; onClicked: wp.t.wallsOpen = false }

    property int shownRows: 99
    Timer { id: rows; interval: 16; repeat: true; onTriggered: if (++wp.shownRows > 30) stop(); onRunningChanged: if (running) wp.shownRows = 0 }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) wp.t.wallsOpen = false
            else if (e.key === Qt.Key_Up || e.key === Qt.Key_K) wp.move(-1)
            else if (e.key === Qt.Key_Down || e.key === Qt.Key_J) wp.move(1)
            else if (e.key === Qt.Key_PageUp) wp.move(-10)
            else if (e.key === Qt.Key_PageDown) wp.move(10)
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) wp.apply()
            else if (e.key === Qt.Key_Tab) wp.cycle(1)
            else if (e.key === Qt.Key_Backtab) wp.cycle(-1)
            else if (e.key === Qt.Key_R) { Walls.random(); Qt.callLater(wp.syncIndex) }
            else if (e.key === Qt.Key_Slash) field.forceActiveFocus()
            else return
            e.accepted = true
        }

        Box {
            id: card
            t: wp.t
            title: "wallpapers"
            tag: wp.items.length + " files · " + wp.fname(wp.filter)
            width: 1160; height: 600
            anchors.centerIn: parent
            MouseArea { anchors.fill: parent }

            Row {
                id: head
                width: parent.width; height: 22
                Text { id: ps; text: "$ ls ~/wallpapers | grep "; color: wp.t.dim; font.family: wp.t.mono; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
                TextInput {
                    id: field
                    width: parent.width - ps.width
                    anchors.verticalCenter: parent.verticalCenter
                    color: wp.t.fg; selectionColor: "#55ffffff"
                    font.family: wp.t.mono; font.pixelSize: 14
                    cursorVisible: false
                    onTextChanged: wp.query = text
                    Keys.onEscapePressed: { if (text !== "") text = ""; else keys.forceActiveFocus() }
                    Keys.onReturnPressed: wp.apply()
                    Keys.onEnterPressed: wp.apply()
                    Keys.onUpPressed: wp.move(-1)
                    Keys.onDownPressed: wp.move(1)
                    Rectangle {
                        x: field.cursorRectangle.x; y: field.cursorRectangle.y
                        width: 8; height: field.cursorRectangle.height
                        color: wp.t.fg
                        visible: field.activeFocus && blink.on
                        Timer { id: blink; property bool on: true; interval: 530; repeat: true; running: field.activeFocus; onTriggered: on = !on }
                    }
                }
            }

            ListView {
                id: list
                y: head.height + 10
                width: 470; height: parent.height - y - 34
                clip: true
                model: wp.items
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool sel: ListView.isCurrentItem
                    readonly property bool cur: modelData.path === Walls.current
                    width: list.width; height: 22
                    visible: y - list.contentY < wp.shownRows * 22
                    color: sel ? wp.t.fg : rma.containsMouse ? wp.t.faint : "transparent"
                    Text {
                        x: 6; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 150; elide: Text.ElideMiddle
                        text: (row.sel ? "> " : "  ") + row.modelData.name
                        color: row.sel ? "#000000" : row.cur ? wp.t.fg : "#b0b0b0"
                        font.family: wp.t.mono; font.pixelSize: 13; font.bold: row.cur
                    }
                    Text {
                        anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
                        text: (row.cur ? "* " : "") + (Walls.colors[row.modelData.path] || "?").padEnd(7) + (row.modelData.anim ? " anim" : "  img")
                        color: row.sel ? "#000000" : wp.t.dim
                        font.family: wp.t.mono; font.pixelSize: 12
                    }
                    MouseArea {
                        id: rma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (row.sel) wp.apply(); else list.currentIndex = row.index
                    }
                }
                Text {
                    visible: wp.items.length === 0
                    text: "ls: no matching files"
                    color: wp.t.red; font.family: wp.t.mono; font.pixelSize: 13
                }
            }
            Rectangle {
                x: list.x + list.width + 6; y: list.y
                width: 1; height: list.height; color: wp.t.faint
                Rectangle {
                    visible: list.contentHeight > list.height
                    x: -1; width: 3; color: wp.t.line
                    height: Math.max(20, list.height * list.height / Math.max(1, list.contentHeight))
                    y: (list.height - height) * (list.contentY / Math.max(1, list.contentHeight - list.height))
                }
            }

            Rectangle {
                id: pv
                x: list.width + 24; y: list.y
                width: parent.width - x; height: width * 9 / 16
                color: "#000000"
                border.width: 1; border.color: wp.t.line
                property real scan: 1
                readonly property string src: !wp.focused ? "" : "file://" + (wp.focused.thumb !== "" ? wp.focused.thumb : wp.focused.path)
                onSrcChanged: sweep.restart()
                SequentialAnimation {
                    id: sweep
                    PropertyAction { target: pv; property: "scan"; value: 0 }
                    PauseAnimation { duration: 90 }
                    NumberAnimation { target: pv; property: "scan"; to: 1; duration: 260 }
                }
                Item {
                    x: 1; y: 1; width: parent.width - 2
                    height: Math.ceil((parent.height - 2) * pv.scan / 24) * 24
                    clip: true
                    Image {
                        width: pv.width - 2; height: pv.height - 2
                        source: pv.src
                        sourceSize: Qt.size(width, height)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }
                Rectangle {
                    visible: pv.scan < 1
                    x: 1; width: parent.width - 2; height: 2; color: wp.t.fg
                    y: Math.min(parent.height - 3, Math.ceil((parent.height - 2) * pv.scan / 24) * 24)
                }
            }
            Column {
                x: pv.x; y: pv.y + pv.height + 12
                width: pv.width
                spacing: 3
                Text {
                    width: parent.width; elide: Text.ElideMiddle
                    text: wp.focused ? wp.focused.path.replace(Quickshell.env("HOME"), "~") : ""
                    color: wp.t.fg; font.family: wp.t.mono; font.pixelSize: 13
                }
                Text {
                    text: !wp.focused ? "" : "color " + (Walls.colors[wp.focused.path] || "?") + "   type " + (wp.focused.anim ? "animated" : "image")
                          + (wp.focused.path === Walls.current ? "   [ current ]" : "")
                    color: wp.t.dim; font.family: wp.t.mono; font.pixelSize: 12
                }
                Item { width: 1; height: 8 }
                Row {
                    spacing: 6
                    Seg { t: wp.t; text: "[ apply ]"; onClicked: wp.apply() }
                    Seg { t: wp.t; text: "[ random ]"; onClicked: { Walls.random(); Qt.callLater(wp.syncIndex) } }
                }
            }

            Row {
                anchors.bottom: parent.bottom
                width: parent.width
                spacing: 2
                Repeater {
                    model: wp.filters
                    Seg {
                        required property string modelData
                        t: wp.t
                        text: "[" + wp.fname(modelData) + "]"
                        active: wp.filter === modelData
                        size: 12
                        onClicked: wp.filter = modelData
                    }
                }
            }
            Text {
                anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.bottomMargin: 2
                text: "↑↓ ⏎ r / tab esc"
                color: wp.t.dim; font.family: wp.t.mono; font.pixelSize: 12
            }
        }
    }
}
