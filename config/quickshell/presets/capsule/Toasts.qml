import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.ui

PanelWindow {
    id: tw
    property var cap
    screen: Quickshell.screens[0]
    anchors { top: true; right: true }
    margins { top: cap.barH }
    implicitWidth: 460
    implicitHeight: 360
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: toastModel.count > 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "blur-capsule-toast"
    mask: Region { item: area }

    ListModel { id: toastModel }
    Connections {
        target: Notifs
        function onToast(it) { if (tw.cap.panel !== "calendar") toastModel.insert(0, it) }
    }

    readonly property bool open: over.hovered
    Item {
        id: area
        HoverHandler { id: over }
        anchors.right: parent.right; anchors.rightMargin: 14
        y: 6
        width: 360
        height: toastModel.count === 0 ? 0 : tw.open ? toastModel.count * 82 : 74 + 13 * Math.min(2, toastModel.count - 1)
        Repeater {
            model: toastModel
            Item {
                id: slot
                required property var model
                required property int index
                property bool leaving: false
                property real v: 0
                property real away: 0
                property real drag: 0
                property int side: 1
                readonly property bool front: index === 0
                z: -index
                width: area.width; height: 74
                y: tw.open ? index * 82 : Math.min(index, 3) * 13
                Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutQuint } }
                property real back: tw.open ? 0 : Math.min(index, 3)
                Behavior on back { NumberAnimation { duration: 420; easing.type: Easing.OutQuint } }

                function leave() { if (!leaving) { leaving = true; enter.stop(); exit.start() } }
                function fling(dir) { if (!leaving) { leaving = true; enter.stop(); side = dir; toss.start() } }
                onIndexChanged: if (index > 3) leave()
                Component.onCompleted: enter.start()
                NumberAnimation { id: enter; target: slot; property: "v"; to: 1; duration: 900; easing.type: Easing.OutBack; easing.overshoot: 1.1 }
                SequentialAnimation {
                    id: exit
                    NumberAnimation { target: slot; property: "v"; to: 0; duration: 380; easing.type: Easing.InCubic }
                    ScriptAction { script: toastModel.remove(slot.index) }
                }
                SequentialAnimation {
                    id: toss
                    NumberAnimation { target: slot; property: "away"; to: 1; duration: 320; easing.type: Easing.OutQuad }
                    ScriptAction { script: toastModel.remove(slot.index) }
                }
                NumberAnimation { id: home; target: slot; property: "drag"; to: 0; duration: 420; easing.type: Easing.OutBack }
                Timer { running: !tw.open && !slot.leaving; interval: slot.model.critical ? 10000 : 5000; onTriggered: slot.leave() }

                Rectangle {
                    id: card
                    width: parent.width; height: 74; radius: 18
                    color: Qt.darker(tw.cap.panelBg, 1 + 0.25 * slot.back)
                    border.width: 1; border.color: slot.model.critical ? "#ff6b6b" : hov.containsMouse ? "#66ffffff" : "#33ffffff"
                    Behavior on border.color { ColorAnimation { duration: 160 } }
                    opacity: Math.max(0, Math.min(1, slot.v * 2.5)) * (1 - slot.away) * (1 - Math.max(0, slot.back - 2))
                    antialiasing: true
                    property real leanX: hov.containsMouse && !hov.pressed ? hov.mouseX / width * 2 - 1 : 0
                    property real leanY: hov.containsMouse && !hov.pressed ? hov.mouseY / height * 2 - 1 : 0
                    Behavior on leanX { SmoothedAnimation { velocity: -1; duration: 160 } }
                    Behavior on leanY { SmoothedAnimation { velocity: -1; duration: 160 } }
                    readonly property real pull: slot.drag + slot.side * 420 * slot.away
                    transform: [
                        Rotation { origin.x: card.width / 2; origin.y: 37; axis { x: 1; y: 0; z: 0 } angle: -9 * card.leanY },
                        Rotation { origin.x: card.width / 2; origin.y: 37; axis { x: 0; y: 1; z: 0 } angle: 7 * card.leanX + Math.max(-70, Math.min(70, card.pull * 0.16)) },
                        Rotation { origin.x: card.width; origin.y: 37; axis { x: 0; y: 1; z: 0 } angle: -100 * (1 - slot.v) },
                        Scale { origin.x: card.width / 2; origin.y: 74; xScale: 1 - 0.055 * slot.back; yScale: xScale },
                        Translate { x: card.pull }
                    ]
                    Item {
                        anchors.fill: parent
                        opacity: 1 - Math.min(1, slot.back)
                        Image { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 38; height: 38; source: slot.model.icon; sourceSize: Qt.size(76, 76); fillMode: Image.PreserveAspectFit; asynchronous: true }
                        Column {
                            anchors.left: ic.right; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 14
                            anchors.verticalCenter: parent.verticalCenter; spacing: 2
                            Text { text: slot.model.app; color: tw.cap.dim; font.family: tw.cap.mono; font.pixelSize: 10 }
                            Text { width: parent.width; text: slot.model.title; elide: Text.ElideRight; textFormat: Text.PlainText; color: tw.cap.fg; font.family: tw.cap.sans; font.pixelSize: 13; font.weight: Font.DemiBold }
                            Text { width: parent.width; text: slot.model.body; elide: Text.ElideRight; textFormat: Text.PlainText; color: "#b3ffffff"; font.family: tw.cap.sans; font.pixelSize: 12 }
                        }
                    }
                }
                MouseArea {
                    id: hov
                    x: slot.drag; width: parent.width; height: 74
                    hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    enabled: !slot.leaving
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    property real from: 0
                    property real last: 0
                    property real speed: 0
                    property bool moved: false
                    onPressed: m => { home.stop(); from = mapToItem(area, m.x, 0).x - slot.drag; last = from; speed = 0; moved = false }
                    onPositionChanged: m => {
                        if (!(pressedButtons & Qt.LeftButton)) return
                        const px = mapToItem(area, m.x, 0).x
                        speed = 0.6 * (px - last) + 0.4 * speed; last = px
                        if (Math.abs(px - from) > 6) moved = true
                        if (moved) slot.drag = px - from
                    }
                    onReleased: if (moved) {
                        if (Math.abs(slot.drag) > 110 || Math.abs(speed) > 9) { const d = slot.drag > 0 ? 1 : -1; Notifs.dismiss(slot.model.nid); slot.fling(d) }
                        else home.start()
                    }
                    onClicked: m => {
                        if (moved) return
                        if (m.button === Qt.LeftButton) Notifs.open(slot.model.nid)
                        slot.leave()
                    }
                }
            }
        }
    }
}
