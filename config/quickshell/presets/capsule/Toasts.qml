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
    margins { top: cap.barH + 6; right: 14 }
    implicitWidth: 360
    implicitHeight: 340
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: toastModel.count > 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "blur-capsule-toast"
    mask: Region { item: col }

    ListModel { id: toastModel }
    Connections {
        target: Notifs
        function onToast(it) { if (tw.cap.panel !== "calendar") toastModel.insert(0, it) }
    }

    Column {
        id: col
        width: parent.width
        Repeater {
            model: toastModel
            Item {
                id: slot
                required property var model
                required property int index
                property bool leaving: false
                property real room: 0
                property real v: 0
                width: col.width; height: 82 * room
                function leave() { if (!leaving) { leaving = true; enter.stop(); exit.start() } }
                onIndexChanged: if (index > 3) leave()
                Component.onCompleted: enter.start()
                ParallelAnimation {
                    id: enter
                    NumberAnimation { target: slot; property: "room"; to: 1; duration: 380; easing.type: Easing.OutQuint }
                    NumberAnimation { target: slot; property: "v"; to: 1; duration: 520; easing.type: Easing.OutQuint }
                }
                SequentialAnimation {
                    id: exit
                    ParallelAnimation {
                        NumberAnimation { target: slot; property: "v"; to: 0; duration: 260; easing.type: Easing.InOutCubic }
                        SequentialAnimation { PauseAnimation { duration: 130 } NumberAnimation { target: slot; property: "room"; to: 0; duration: 300; easing.type: Easing.InOutCubic } }
                    }
                    ScriptAction { script: toastModel.remove(slot.index) }
                }
                Timer { running: !hov.containsMouse && !slot.leaving; interval: slot.model.critical ? 10000 : 5000; onTriggered: slot.leave() }

                Rectangle {
                    width: parent.width; height: 74; radius: 18
                    color: tw.cap.panelBg
                    border.width: 1; border.color: slot.model.critical ? "#ff6b6b" : hov.containsMouse ? "#66ffffff" : "#33ffffff"
                    Behavior on border.color { ColorAnimation { duration: 160 } }
                    opacity: slot.v
                    transform: Translate { x: 70 * (1 - slot.v) }
                    Image { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 38; height: 38; source: slot.model.icon; sourceSize: Qt.size(76, 76); fillMode: Image.PreserveAspectFit; asynchronous: true }
                    Column {
                        anchors.left: ic.right; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter; spacing: 2
                        Text { text: slot.model.app; color: tw.cap.dim; font.family: tw.cap.mono; font.pixelSize: 10 }
                        Text { width: parent.width; text: slot.model.title; elide: Text.ElideRight; color: tw.cap.fg; font.family: tw.cap.sans; font.pixelSize: 13; font.weight: Font.DemiBold }
                        Text { width: parent.width; text: slot.model.body; elide: Text.ElideRight; textFormat: Text.PlainText; color: "#b3ffffff"; font.family: tw.cap.sans; font.pixelSize: 12 }
                    }
                    MouseArea {
                        id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        enabled: !slot.leaving
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: m => { if (m.button === Qt.LeftButton) Notifs.open(slot.model.nid); slot.leave() }
                    }
                }
            }
        }
    }
}
