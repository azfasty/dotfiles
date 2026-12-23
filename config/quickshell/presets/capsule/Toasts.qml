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
    implicitHeight: Math.max(1, col.implicitHeight)
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: toastModel.count > 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "blur-capsule-toast"
    mask: Region { item: col }

    ListModel { id: toastModel }
    Connections {
        target: Notifs
        function onToast(it) {
            if (tw.cap.panel === "calendar") return
            toastModel.insert(0, it)
            while (toastModel.count > 4) toastModel.remove(toastModel.count - 1)
        }
    }

    Column {
        id: col
        width: parent.width
        spacing: 8
        Repeater {
            model: toastModel
            Rectangle {
                id: t
                required property var model
                required property int index
                width: col.width; height: 74; radius: 18
                color: tw.cap.panelBg
                border.width: 1; border.color: t.model.critical ? "#ff6b6b" : "#33ffffff"
                opacity: 0
                transform: Translate { id: tx; x: 80; Behavior on x { NumberAnimation { duration: 520; easing.type: Easing.OutBack; easing.overshoot: 1.1 } } }
                Component.onCompleted: { opacity = 1; tx.x = 0 }
                Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                Timer { running: !hov.containsMouse; interval: t.model.critical ? 10000 : 5000; onTriggered: toastModel.remove(t.index) }
                Image { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 38; height: 38; source: t.model.icon; sourceSize: Qt.size(76, 76); fillMode: Image.PreserveAspectFit; asynchronous: true }
                Column {
                    anchors.left: ic.right; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter; spacing: 2
                    Text { text: t.model.app; color: tw.cap.dim; font.family: tw.cap.mono; font.pixelSize: 10 }
                    Text { width: parent.width; text: t.model.title; elide: Text.ElideRight; color: tw.cap.fg; font.family: tw.cap.sans; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Text { width: parent.width; text: t.model.body; elide: Text.ElideRight; textFormat: Text.PlainText; color: "#b3ffffff"; font.family: tw.cap.sans; font.pixelSize: 12 }
                }
                MouseArea {
                    id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: m => { if (m.button === Qt.LeftButton) Notifs.open(t.model.nid); toastModel.remove(t.index) }
                }
            }
        }
    }
}
