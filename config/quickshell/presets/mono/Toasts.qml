import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services

PanelWindow {
    id: tw
    property var t
    screen: Quickshell.screens[0]
    anchors { top: true; right: true }
    margins { top: t.barH + 14; right: 14 }
    implicitWidth: 380
    implicitHeight: Math.max(1, col.implicitHeight + 8)
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: toastModel.count > 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mono-toast"
    mask: Region { item: col }

    ListModel { id: toastModel }
    Connections {
        target: Notifs
        function onToast(it) {
            if (tw.t.panel === "dash" && tw.t.focus === "notifs") return
            toastModel.insert(0, it)
            while (toastModel.count > 4) toastModel.remove(toastModel.count - 1)
        }
    }

    Column {
        id: col
        y: 8
        width: parent.width
        spacing: 14
        Repeater {
            model: toastModel
            Box {
                id: b
                required property var model
                required property int index
                t: tw.t
                width: col.width; height: 66
                title: (b.model.app !== "" ? b.model.app.toLowerCase() : "notif")
                tag: b.model.critical ? "!! critical" : "×"
                hot: hov.containsMouse
                border.color: b.model.critical ? tw.t.red : hot ? tw.t.fg : tw.t.line
                onTagClicked: toastModel.remove(b.index)
                autoBoot: true
                Timer { running: !hov.containsMouse; interval: b.model.critical ? 10000 : 5000; onTriggered: toastModel.remove(b.index) }
                Column {
                    width: parent.width; spacing: 3
                    Text { width: parent.width; text: b.model.title; elide: Text.ElideRight; color: tw.t.fg; font.family: tw.t.mono; font.pixelSize: 12; font.bold: true }
                    Text { width: parent.width; text: b.model.body.replace(/\s+/g, " "); elide: Text.ElideRight; textFormat: Text.PlainText; color: "#b0b0b0"; font.family: tw.t.mono; font.pixelSize: 11 }
                }
                MouseArea {
                    id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; z: -1
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: m => { if (m.button === Qt.LeftButton) Notifs.open(b.model.nid); toastModel.remove(b.index) }
                }
            }
        }
    }
}
