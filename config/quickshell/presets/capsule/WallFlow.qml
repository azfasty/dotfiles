import QtQuick
import Quickshell.Widgets
import qs.core.services
import qs.core.ui

Item {
    id: flow
    property var items: []
    property int cur: 0
    property real t: 1
    property real midY: height / 2
    signal step(int d)
    signal picked(int i)
    signal away()

    property real pos: cur
    Behavior on pos { enabled: flow.t > 0.3; SpringAnimation { spring: 4; damping: 0.45; epsilon: 0.002 } }

    readonly property real cardH: Math.min(410, height * 0.38)
    readonly property real cardW: cardH * 16 / 9
    function move(x, y, z) { return Qt.matrix4x4(1, 0, 0, x, 0, 1, 0, y, 0, 0, 1, z, 0, 0, 0, 1) }
    function turnY(deg) { const a = deg * Math.PI / 180, c = Math.cos(a), s = Math.sin(a); return Qt.matrix4x4(c, 0, s, 0, 0, 1, 0, 0, -s, 0, c, 0, 0, 0, 0, 1) }
    function turnX(deg) { const a = deg * Math.PI / 180, c = Math.cos(a), s = Math.sin(a); return Qt.matrix4x4(1, 0, 0, 0, 0, c, -s, 0, 0, s, c, 0, 0, 0, 0, 1) }
    readonly property matrix4x4 seen: move(width / 2, midY, 0).times(Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, -1 / 1400, 1))

    MouseArea {
        anchors.fill: parent
        property real turned: 0
        onClicked: flow.away()
        onWheel: w => {
            turned += w.angleDelta.y + w.angleDelta.x
            if (Math.abs(turned) >= 120) { flow.step(turned < 0 ? 1 : -1); turned = 0 }
        }
    }

    Repeater {
        model: flow.items
        Item {
            id: card
            required property var modelData
            required property int index
            readonly property real d: index - flow.pos
            readonly property real near: Math.max(-1, Math.min(1, d))
            readonly property real far: Math.abs(d) - Math.abs(near)
            readonly property bool front: index === flow.cur
            readonly property bool isCurrent: modelData.path === Walls.current
            property real leanX: front && ma.containsMouse ? ma.mouseX / width * 2 - 1 : 0
            property real leanY: front && ma.containsMouse ? ma.mouseY / height * 2 - 1 : 0
            Behavior on leanX { SmoothedAnimation { velocity: -1; duration: 180 } }
            Behavior on leanY { SmoothedAnimation { velocity: -1; duration: 180 } }

            width: flow.cardW; height: flow.cardH
            z: -Math.abs(d)
            opacity: Math.max(0, Math.min(1, 5.5 - Math.abs(d)))
            visible: opacity > 0.01
            transform: Matrix4x4 {
                matrix: flow.seen
                    .times(flow.move((card.near * flow.width * 0.31 + (card.d < 0 ? -1 : 1) * card.far * flow.width * 0.115) * (0.3 + 0.7 * flow.t), 0, -Math.abs(card.near) * 260 - card.far * 80 - 600 * (1 - flow.t)))
                    .times(flow.turnX(-7 * card.leanY))
                    .times(flow.turnY(-58 * card.near + 10 * card.leanX + 50 * (1 - flow.t)))
                    .times(flow.move(-card.width / 2, -card.height / 2, 0))
            }

            ClippingRectangle {
                anchors.fill: parent
                radius: 18; color: "#1c1c1f"
                Image {
                    anchors.fill: parent
                    source: Math.abs(card.index - flow.cur) > 7 ? "" : "file://" + (card.modelData.thumb !== "" ? card.modelData.thumb : card.modelData.path)
                    sourceSize.width: 760
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 260 } }
                }
                Rectangle { anchors.fill: parent; color: "black"; opacity: Math.min(0.65, (ma.containsMouse ? 0.1 : 0.28) * Math.abs(card.near) + 0.1 * card.far) }
                Rectangle {
                    width: parent.width * 0.4; height: parent.height * 2
                    anchors.verticalCenter: parent.verticalCenter
                    x: parent.width * (0.3 - 0.8 * card.leanX); rotation: 24
                    opacity: 0.13 * Math.min(1, Math.abs(card.leanX) + Math.abs(card.leanY))
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#00ffffff" }
                        GradientStop { position: 0.5; color: "#ffffffff" }
                        GradientStop { position: 1; color: "#00ffffff" }
                    }
                }
            }
            Rectangle {
                anchors.fill: parent; radius: 18; color: "transparent"; antialiasing: true
                border.width: card.front ? 2 : 1
                border.color: card.front ? "#e6ffffff" : ma.containsMouse ? "#99ffffff" : "#40ffffff"
                Behavior on border.color { ColorAnimation { duration: 180 } }
            }
            Row {
                anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 14
                spacing: 6
                layer.enabled: card.isCurrent || card.modelData.anim; layer.smooth: true
                Rectangle {
                    visible: card.modelData.anim
                    width: 24; height: 24; radius: 12; color: "#99000000"
                    Icon { anchors.centerIn: parent; name: "play"; size: 14; color: "white" }
                }
                Rectangle {
                    visible: card.isCurrent
                    width: 24; height: 24; radius: 12; color: "#f2f2f2"
                    Icon { anchors.centerIn: parent; name: "check"; size: 15; color: "black" }
                }
            }
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: flow.picked(card.index) }
        }
    }
}
