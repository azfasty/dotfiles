import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.core.services

Item {
    id: v
    property color fg: "#f2f2f2"
    property color dim: "#8c8c8c"
    property string sans: "Inter"
    property real t: 1
    implicitWidth: 560
    implicitHeight: 178
    readonly property bool incoming: Shelf.over > 0

    ShelfDrop { anchors.fill: parent }
    HoverHandler { onHoveredChanged: Shelf.pointer = hovered }
    Component.onDestruction: Shelf.pointer = false
    onVisibleChanged: if (!visible) Shelf.pointer = false

    component Grab: MouseArea {
        id: g
        property var uris: []
        property Item picture
        property url shot
        signal tapped()
        hoverEnabled: true
        cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        drag.target: ghost
        drag.threshold: 6
        onPressed: { shot = ""; picture.grabToImage(r => g.shot = r.url) }
        onClicked: tapped()
        onReleased: ghost.x = ghost.y = 0
        Item {
            id: ghost
            width: 1; height: 1
            Drag.active: g.drag.active
            Drag.dragType: Drag.Automatic
            Drag.supportedActions: Qt.CopyAction | Qt.MoveAction
            Drag.proposedAction: Qt.CopyAction
            Drag.mimeData: ({ "text/uri-list": g.uris.join("\r\n") + "\r\n", "text/plain": g.uris.map(u => decodeURIComponent(u.replace(/^file:\/\//, ""))).join("\n") })
            Drag.imageSource: g.shot
            Drag.hotSpot.x: 40; Drag.hotSpot.y: 40
            Drag.onDragStarted: Shelf.dragging = true
            Drag.onDragFinished: { Shelf.dragging = false; Shelf.settle() }
        }
    }
    component Chip: Rectangle {
        id: ch
        property string label: ""
        signal clicked()
        width: ct.implicitWidth + 22; height: 26; radius: 13
        color: cm.pressed ? "#40ffffff" : cm.containsMouse ? "#2affffff" : "#16ffffff"
        Behavior on color { ColorAnimation { duration: 140 } }
        Text { id: ct; anchors.centerIn: parent; text: ch.label; color: v.fg; font.family: v.sans; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ch.clicked() }
    }

    Text {
        id: head
        x: 20; y: 14
        text: Shelf.count === 0 ? "Shelf" : Shelf.count === 1 ? "1 item" : Shelf.count + " items"
        color: v.fg; font.family: v.sans; font.pixelSize: 13; font.weight: Font.DemiBold
    }
    Row {
        anchors.right: parent.right; anchors.rightMargin: 16
        y: 9; spacing: 6
        visible: Shelf.count > 0
        Rectangle {
            id: all
            visible: Shelf.count > 1
            width: at.implicitWidth + 22; height: 26; radius: 13
            color: ag.containsMouse ? "#f2f2f2" : "#e0e0e0"
            Text { id: at; anchors.centerIn: parent; text: "Drag all"; color: "#111111"; font.family: v.sans; font.pixelSize: 11; font.weight: Font.DemiBold }
            Grab { id: ag; anchors.fill: parent; uris: Shelf.items.map(i => i.uri); picture: all }
        }
        Chip { label: copied.running ? "Copied" : "Copy"; onClicked: { Shelf.copy(); copied.restart() } Timer { id: copied; interval: 1400 } }
        Chip { label: "Clear"; onClicked: Shelf.clear() }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 12; anchors.topMargin: 44
        radius: 16
        color: v.incoming ? "#1effffff" : "#0affffff"
        border.width: v.incoming ? 2 : 1
        border.color: v.incoming ? "#d9ffffff" : "#1fffffff"
        opacity: Shelf.count === 0 || v.incoming ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on color { ColorAnimation { duration: 180 } }
        Behavior on border.color { ColorAnimation { duration: 180 } }
        Text {
            anchors.centerIn: parent
            visible: Shelf.count === 0
            text: v.incoming ? "Drop it here" : "Drag files up here to keep them at hand"
            color: v.incoming ? v.fg : v.dim; font.family: v.sans; font.pixelSize: 13
        }
    }

    ListView {
        id: list
        anchors.fill: parent
        anchors.margins: 12; anchors.topMargin: 44
        orientation: ListView.Horizontal
        spacing: 6; clip: true
        leftMargin: 6; rightMargin: 6
        boundsBehavior: Flickable.StopAtBounds
        interactive: false
        model: ScriptModel { values: Shelf.items; objectProp: "uri" }
        add: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 220 }
            NumberAnimation { property: "scale"; from: 0.6; to: 1; duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.6 }
        }
        remove: Transition { NumberAnimation { properties: "opacity,scale"; to: 0; duration: 180; easing.type: Easing.InCubic } }
        displaced: Transition { NumberAnimation { property: "x"; duration: 300; easing.type: Easing.OutCubic } NumberAnimation { properties: "opacity,scale"; to: 1; duration: 120 } }
        delegate: Item {
            id: cell
            required property var modelData
            width: 96; height: list.height
            readonly property bool hot: grab.containsMouse || xm.containsMouse
            Rectangle {
                anchors.fill: parent; radius: 14
                color: cell.hot ? "#1cffffff" : "#00ffffff"
                Behavior on color { ColorAnimation { duration: 140 } }
            }
            Item {
                id: pic
                width: 80; height: 64
                anchors.horizontalCenter: parent.horizontalCenter
                y: cell.hot ? 6 : 10
                Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                ClippingRectangle {
                    visible: cell.modelData.image
                    anchors.centerIn: parent
                    readonly property real r: im.status === Image.Ready ? im.implicitWidth / im.implicitHeight : 1.3
                    width: Math.min(80, 60 * r); height: Math.min(60, 80 / r); radius: 8
                    color: "#22ffffff"
                    Image { id: im; anchors.fill: parent; source: cell.modelData.image ? cell.modelData.uri : ""; sourceSize.height: 160; fillMode: Image.PreserveAspectCrop; asynchronous: true }
                }
                IconImage {
                    visible: !cell.modelData.image
                    anchors.centerIn: parent
                    implicitSize: 56
                    source: cell.modelData.image ? "" : Quickshell.iconPath(cell.modelData.icon, "text-x-generic")
                }
            }
            Text {
                y: 78; width: parent.width - 12; x: 6
                text: cell.modelData.name; elide: Text.ElideMiddle; horizontalAlignment: Text.AlignHCenter
                color: v.fg; font.family: v.sans; font.pixelSize: 11
            }
            Text {
                y: 94; width: parent.width - 12; x: 6; horizontalAlignment: Text.AlignHCenter
                text: cell.modelData.size; color: v.dim; font.family: v.sans; font.pixelSize: 10
            }
            Grab { id: grab; anchors.fill: parent; uris: [cell.modelData.uri]; picture: pic; onTapped: Shelf.show(cell.modelData.uri) }
            Rectangle {
                width: 20; height: 20; radius: 10
                anchors.right: parent.right; anchors.rightMargin: 4; y: 3
                color: xm.containsMouse ? "#ff6b6b" : "#cc2a2a2e"
                opacity: cell.hot ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 140 } }
                Icon { anchors.centerIn: parent; name: "close"; size: 12; color: xm.containsMouse ? "#111111" : "white" }
                MouseArea { id: xm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Shelf.drop([cell.modelData.uri]) }
            }
        }
        WheelHandler {
            acceptedDevices: PointerDevice.AllDevices
            onWheel: e => { const d = e.angleDelta.y !== 0 ? e.angleDelta.y : e.angleDelta.x; list.contentX = Math.max(-6, Math.min(Math.max(-6, list.contentWidth - list.width + 6), list.contentX - d * 0.8)) }
        }
        Behavior on contentX { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    }
}
