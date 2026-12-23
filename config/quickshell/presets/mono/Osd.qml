import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services

PanelWindow {
    id: o
    property var t
    property string kind: "vol"
    property bool on: false
    screen: Quickshell.screens[0]
    anchors { bottom: true }
    margins { bottom: 80 }
    implicitWidth: 380; implicitHeight: 54
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: on
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mono-osd"
    mask: Region {}

    Connections { target: Audio; function onVolumeTouched() { o.kind = "vol"; o.on = true; hide.restart() } function onMicTouched() { o.kind = "mic"; o.on = true; hide.restart() } }
    Timer { id: hide; interval: 1500; onTriggered: o.on = false }

    Box {
        id: box
        t: o.t
        readonly property bool mic: o.kind === "mic"
        readonly property bool off: mic ? Audio.micMuted : Audio.muted
        x: 0; y: 8; width: parent.width; height: 44
        title: mic ? "mic" : "vol"
        tag: off ? "muted" : ""

        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -2
            spacing: 12
            Meter {
                t: o.t; width: 290; height: 12; cells: 32
                anchors.verticalCenter: parent.verticalCenter
                on: box.off ? o.t.dim : o.t.fg
                value: box.off ? 0 : (box.mic ? Audio.micVolume : Math.min(1, Audio.volume))
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: box.off ? "off" : Math.round((box.mic ? Audio.micVolume : Audio.volume) * 100) + "%"
                color: o.t.fg; font.family: o.t.mono; font.pixelSize: 12
            }
        }
    }
}
