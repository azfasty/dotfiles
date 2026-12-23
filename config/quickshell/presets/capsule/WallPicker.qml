import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.ui

PanelWindow {
    id: wp
    property var cap
    readonly property bool shown: cap.wallsOpen
    property string filter: ""
    property string query: ""
    property bool grid: false
    property bool searching: false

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
    readonly property var counts: {
        const c = {}
        Walls.list.forEach(e => { const k = Walls.colors[e.path]; if (k) c[k] = (c[k] || 0) + 1 })
        return c
    }
    property int cur: 0
    readonly property int sel: cur
    readonly property var focused: sel >= 0 && sel < items.length ? items[sel] : null
    readonly property string filterLabel: filter === "" ? "All" : filter === "recent" ? "Recent"
        : filter.charAt(0).toUpperCase() + filter.slice(1)

    function imgOf(e) { return !e ? "" : e.thumb !== "" ? "file://" + e.thumb : "file://" + e.path }
    function syncIndex() {
        const i = Math.max(0, items.findIndex(e => e.path === Walls.current))
        cur = i
        view.currentIndex = i
        gview.currentIndex = i
    }
    function step(d) {
        if (items.length === 0) return
        if (grid) gview.currentIndex = Math.max(0, Math.min(items.length - 1, gview.currentIndex + d))
        else d > 0 ? view.incrementCurrentIndex() : view.decrementCurrentIndex()
    }
    function apply() { if (focused) { Walls.set(focused.path); cap.wallsOpen = false } }
    function setFilter(f) { filter = filter === f ? "" : f }
    onItemsChanged: Qt.callLater(syncIndex)
    onGridChanged: { const i = cur; Qt.callLater(() => { gview.currentIndex = i; view.currentIndex = i }) }
    onShownChanged: {
        if (shown) {
            filter = ""; query = ""; searching = false; field.text = ""
            Walls.refresh()
            Qt.callLater(syncIndex)
            keys.forceActiveFocus()
        } else closing.restart()
    }

    screen: Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: shown || closing.running
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "capsule-walls"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    Timer { id: closing; interval: 280 }

    component WallCard: Item {
        id: wc
        property var entry
        property real cw: 300
        property real ch: 200
        property real shade: 0
        property bool hot: false
        property color fgc: "#f2f2f2"
        readonly property real k: 0.2
        readonly property bool isCurrent: entry && entry.path === Walls.current
        width: cw + k * ch
        height: ch
        layer.enabled: true
        layer.samples: 4
        layer.smooth: true

        Item {
            id: sk
            x: wc.k * wc.ch / 2
            width: wc.cw; height: wc.ch
            clip: true
            transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -wc.k, 0, wc.k * sk.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }

            Rectangle { anchors.fill: parent; color: "#1c1c1f" }
            Image {
                id: im
                width: sk.width + wc.k * sk.height; height: sk.height
                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, wc.k, 0, -wc.k * sk.height, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                source: !wc.entry ? "" : "file://" + (wc.entry.thumb !== "" ? wc.entry.thumb : wc.entry.path)
                sourceSize.width: 760
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 260 } }
            }
            Rectangle {
                anchors.fill: parent; color: "black"
                opacity: wc.hot ? wc.shade * 0.4 : wc.shade
                Behavior on opacity { NumberAnimation { duration: 180 } }
            }
            Rectangle {
                anchors.fill: parent; color: "transparent"
                border.width: wc.isCurrent ? 2 : 1
                border.color: wc.isCurrent ? wc.fgc : wc.hot ? "#80ffffff" : "#33ffffff"
            }
            Row {
                anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 10
                anchors.leftMargin: 10 + wc.k * 20
                spacing: 6
                Rectangle {
                    visible: wc.entry && wc.entry.anim
                    width: 22; height: 22; radius: 11; color: "#99000000"
                    Icon { anchors.centerIn: parent; name: "play"; size: 13; color: "white" }
                }
                Rectangle {
                    visible: wc.isCurrent
                    width: 22; height: 22; radius: 11; color: wc.fgc
                    Icon { anchors.centerIn: parent; name: "check"; size: 14; color: "black" }
                }
            }
        }
    }

    component IconBtn: Rectangle {
        id: ib
        property string icon
        property bool on: false
        property color fgc: "#f2f2f2"
        signal clicked()
        width: 30; height: 30; radius: 8
        color: on ? fgc : ma.containsMouse ? "#24ffffff" : "transparent"
        scale: ma.pressed ? 0.9 : 1
        Behavior on scale { SpringAnimation { spring: 5; damping: 0.3 } }
        Behavior on color { ColorAnimation { duration: 140 } }
        Icon { anchors.centerIn: parent; name: ib.icon; size: 17; color: ib.on ? "black" : ib.fgc }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ib.clicked() }
    }

    Item {
        id: back
        anchors.fill: parent
        opacity: wp.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        Rectangle { anchors.fill: parent; color: "black" }
        property bool flip: false
        property string a: ""
        property string b: ""
        readonly property string want: wp.focused ? (wp.focused.thumb !== "" ? "file://" + wp.focused.thumb : "file://" + wp.focused.path) : ""
        onWantChanged: prev.restart()
        Timer {
            id: prev; interval: 160
            onTriggered: { if (back.flip) back.b = back.want; else back.a = back.want; back.flip = !back.flip }
        }
        Image {
            anchors.fill: parent; source: back.a; sourceSize: Qt.size(parent.width, parent.height)
            fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false
            opacity: back.flip && status === Image.Ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.InOutQuad } }
        }
        Image {
            anchors.fill: parent; source: back.b; sourceSize: Qt.size(parent.width, parent.height)
            fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false
            opacity: !back.flip && status === Image.Ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.InOutQuad } }
        }
        Rectangle { anchors.fill: parent; color: "black"; opacity: 0.5 }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: "#99000000" }
                GradientStop { position: 0.35; color: "#00000000" }
                GradientStop { position: 0.7; color: "#00000000" }
                GradientStop { position: 1; color: "#b3000000" }
            }
        }
    }
    MouseArea { anchors.fill: parent; enabled: wp.shown; onClicked: wp.cap.wallsOpen = false }

    SystemClock { id: clock; precision: SystemClock.Seconds; enabled: wp.shown }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.1
        text: Qt.formatTime(clock.date, "hh:mm:ss")
        color: "white"; opacity: wp.shown ? 0.32 : 0
        font.family: wp.cap.sans; font.pixelSize: 64; font.weight: Font.Light; font.letterSpacing: 4
        Behavior on opacity { NumberAnimation { duration: 300 } }
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) {
                if (wp.searching) { field.text = ""; wp.searching = false } else wp.cap.wallsOpen = false
            } else if (e.key === Qt.Key_Left) wp.step(-1)
            else if (e.key === Qt.Key_Right) wp.step(1)
            else if (e.key === Qt.Key_Up && wp.grid) gview.moveCurrentIndexUp()
            else if (e.key === Qt.Key_Down && wp.grid) gview.moveCurrentIndexDown()
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) wp.apply()
            else if (e.key === Qt.Key_Tab) wp.grid = !wp.grid
            else if (e.text !== "" && /\S/.test(e.text)) { wp.searching = true; field.text += e.text; field.forceActiveFocus() }
            else return
            e.accepted = true
        }

        Rectangle {
            id: bar
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.25
            width: tools.implicitWidth + 16; height: 46; radius: 13
            color: "#eb121214"
            border.width: 1; border.color: wp.cap.line
            opacity: wp.shown ? 1 : 0
            transform: Translate { y: wp.shown ? 0 : -22; Behavior on y { NumberAnimation { duration: 460; easing.type: Easing.OutBack; easing.overshoot: 1.4 } } }
            Behavior on opacity { NumberAnimation { duration: 220 } }
            Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutQuint } }
            MouseArea { anchors.fill: parent }

            Row {
                id: tools
                anchors.centerIn: parent
                spacing: 6
                Rectangle {
                    height: 30; width: lab.implicitWidth + 22; radius: 8
                    color: lma.containsMouse ? "#2affffff" : "#1affffff"
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        id: lab
                        anchors.centerIn: parent
                        text: wp.filterLabel + "  <font color='#8c8c8c'>" + wp.items.length + "</font>"
                        textFormat: Text.StyledText
                        color: wp.cap.fg; font.family: wp.cap.mono; font.pixelSize: 12
                    }
                    MouseArea { id: lma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { wp.filter = ""; field.text = ""; wp.searching = false } }
                }
                IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: wp.grid ? "carousel" : "grid"; on: wp.grid; onClicked: wp.grid = !wp.grid }
                IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "history"; on: wp.filter === "recent"; onClicked: wp.setFilter("recent") }
                IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "shuffle"; onClicked: { Walls.random(); Qt.callLater(wp.syncIndex) } }
                Rectangle { width: 1; height: 22; color: "#33ffffff"; anchors.verticalCenter: parent.verticalCenter }
                Repeater {
                    model: Walls.colorNames
                    Item {
                        id: dot
                        required property string modelData
                        readonly property bool on: wp.filter === modelData
                        readonly property int n: wp.counts[modelData] || 0
                        width: 30; height: 30
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: n > 0 ? 1 : 0.3
                        Rectangle {
                            anchors.centerIn: parent
                            width: 30; height: 30; radius: 15
                            color: "transparent"; border.width: 2; border.color: wp.cap.fg
                            opacity: dot.on ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 160 } }
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: 22; height: 22; radius: 11
                            color: Walls.colorHex[dot.modelData]
                            scale: dma.pressed ? 0.85 : dma.containsMouse ? 1.15 : dot.on ? 0.82 : 1
                            Behavior on scale { SpringAnimation { spring: 5; damping: 0.28 } }
                        }
                        MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: dot.n > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: if (dot.n > 0) wp.setFilter(dot.modelData) }
                    }
                }
                Rectangle { width: 1; height: 22; color: "#33ffffff"; anchors.verticalCenter: parent.verticalCenter }
                Item {
                    width: wp.searching ? 200 : 0; height: 30
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    Behavior on width { NumberAnimation { duration: 280; easing.type: Easing.OutQuint } }
                    TextInput {
                        id: field
                        anchors.fill: parent; anchors.leftMargin: 6
                        verticalAlignment: TextInput.AlignVCenter
                        color: wp.cap.fg; selectionColor: "#55ffffff"
                        font.family: wp.cap.sans; font.pixelSize: 14
                        onTextChanged: wp.query = text
                        Keys.onEscapePressed: { text = ""; wp.searching = false; keys.forceActiveFocus() }
                        Keys.onReturnPressed: wp.apply()
                        Keys.onEnterPressed: wp.apply()
                        Keys.onLeftPressed: e => { if (text === "") wp.step(-1); else e.accepted = false }
                        Keys.onRightPressed: e => { if (text === "") wp.step(1); else e.accepted = false }
                        Text { visible: field.text === ""; text: "Search…"; color: wp.cap.dim; font: field.font; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
                IconBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "search"; on: wp.searching
                    onClicked: {
                        wp.searching = !wp.searching
                        if (wp.searching) field.forceActiveFocus(); else { field.text = ""; keys.forceActiveFocus() }
                    }
                }
            }
        }

        Item {
            id: stage
            width: parent.width; height: 440
            y: parent.height * 0.56 - height / 2
            visible: !wp.grid || opacity > 0
            opacity: wp.shown && !wp.grid ? 1 : 0
            scale: wp.shown && !wp.grid ? 1 : 0.9
            Behavior on opacity { NumberAnimation { duration: 240 } }
            Behavior on scale { NumberAnimation { duration: 480; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }

            MouseArea {
                anchors.fill: parent
                onWheel: e => wp.step((e.angleDelta.y || e.angleDelta.x) > 0 ? -1 : 1)
                onClicked: wp.cap.wallsOpen = false
            }
            PathView {
                id: view
                anchors.fill: parent
                model: wp.items
                pathItemCount: Math.max(1, Math.min(9, count))
                preferredHighlightBegin: 0.5
                preferredHighlightEnd: 0.5
                highlightRangeMode: PathView.StrictlyEnforceRange
                highlightMoveDuration: 420
                snapMode: PathView.SnapToItem
                maximumFlickVelocity: 2600
                onCurrentIndexChanged: if (!wp.grid) wp.cur = currentIndex
                path: Path {
                    startX: -180; startY: stage.height / 2
                    PathAttribute { name: "cw"; value: 210 }
                    PathAttribute { name: "ch"; value: 280 }
                    PathAttribute { name: "zz"; value: 0 }
                    PathAttribute { name: "shade"; value: 0.6 }
                    PathLine { x: stage.width * 0.33; y: stage.height / 2 }
                    PathPercent { value: 0.4 }
                    PathAttribute { name: "cw"; value: 270 }
                    PathAttribute { name: "ch"; value: 340 }
                    PathAttribute { name: "zz"; value: 5 }
                    PathAttribute { name: "shade"; value: 0.3 }
                    PathLine { x: stage.width / 2; y: stage.height / 2 }
                    PathPercent { value: 0.5 }
                    PathAttribute { name: "cw"; value: 560 }
                    PathAttribute { name: "ch"; value: 400 }
                    PathAttribute { name: "zz"; value: 10 }
                    PathAttribute { name: "shade"; value: 0 }
                    PathLine { x: stage.width * 0.67; y: stage.height / 2 }
                    PathPercent { value: 0.6 }
                    PathAttribute { name: "cw"; value: 270 }
                    PathAttribute { name: "ch"; value: 340 }
                    PathAttribute { name: "zz"; value: 5 }
                    PathAttribute { name: "shade"; value: 0.3 }
                    PathLine { x: stage.width + 180; y: stage.height / 2 }
                    PathPercent { value: 1 }
                    PathAttribute { name: "cw"; value: 210 }
                    PathAttribute { name: "ch"; value: 280 }
                    PathAttribute { name: "zz"; value: 0 }
                    PathAttribute { name: "shade"; value: 0.6 }
                }
                delegate: Item {
                    id: slot
                    required property var modelData
                    required property int index
                    readonly property bool isCur: PathView.isCurrentItem
                    width: card.width; height: card.height
                    z: PathView.zz
                    WallCard {
                        id: card
                        entry: slot.modelData
                        cw: slot.PathView.cw
                        ch: slot.PathView.ch
                        shade: slot.PathView.shade
                        hot: cma.containsMouse
                        y: cma.containsMouse && !slot.isCur ? -8 : 0
                        Behavior on y { SpringAnimation { spring: 4; damping: 0.3 } }
                    }
                    MouseArea {
                        id: cma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (slot.isCur) wp.apply(); else view.currentIndex = slot.index
                    }
                }
            }
        }

        Item {
            id: gridBox
            width: Math.min(parent.width - 120, 1560); height: parent.height * 0.6
            anchors.horizontalCenter: parent.horizontalCenter
            y: bar.y + bar.height + 30
            visible: wp.grid || opacity > 0
            opacity: wp.shown && wp.grid ? 1 : 0
            scale: wp.shown && wp.grid ? 1 : 0.94
            Behavior on opacity { NumberAnimation { duration: 240 } }
            Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
            GridView {
                id: gview
                anchors.fill: parent
                readonly property int cols: Math.max(1, Math.floor(width / 300))
                cellWidth: width / cols; cellHeight: 196
                clip: true
                model: wp.grid ? wp.items : []
                boundsBehavior: Flickable.StopAtBounds
                highlightFollowsCurrentItem: false
                onCurrentIndexChanged: { if (wp.grid && currentIndex >= 0) wp.cur = currentIndex; positionViewAtIndex(currentIndex, GridView.Contain) }
                delegate: Item {
                    id: gslot
                    required property var modelData
                    required property int index
                    readonly property bool isCur: GridView.isCurrentItem
                    width: gview.cellWidth; height: gview.cellHeight
                    WallCard {
                        anchors.centerIn: parent
                        entry: gslot.modelData
                        cw: 240; ch: 160
                        shade: gslot.isCur || gma.containsMouse ? 0 : 0.25
                        hot: gma.containsMouse || gslot.isCur
                        scale: gslot.isCur ? 1.06 : gma.containsMouse ? 1.03 : 1
                        Behavior on scale { SpringAnimation { spring: 5; damping: 0.3 } }
                    }
                    MouseArea {
                        id: gma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (gslot.isCur) wp.apply(); else gview.currentIndex = gslot.index
                        onDoubleClicked: { gview.currentIndex = gslot.index; wp.apply() }
                    }
                }
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: wp.grid ? parent.height - 70 : stage.y + stage.height + 28
            spacing: 6
            opacity: wp.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 300 } }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: wp.items.length === 0 ? "No wallpapers for this filter"
                    : wp.focused ? wp.focused.name + (Walls.colors[wp.focused.path] ? "  ·  " + Walls.colors[wp.focused.path] : "") + (wp.focused.anim ? "  ·  animated" : "") : ""
                color: wp.cap.fg; font.family: wp.cap.sans; font.pixelSize: 14; font.weight: Font.DemiBold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "← →  browse     Enter  apply     Tab  grid     type to search     Esc  close"
                color: wp.cap.dim; font.family: wp.cap.sans; font.pixelSize: 12
            }
        }
    }
}
