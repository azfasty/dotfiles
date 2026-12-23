import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.ui

PanelWindow {
    id: o
    property var cap
    property string kind: "vol"
    property bool on: false
    screen: Quickshell.screens[0]
    anchors { bottom: true }
    margins { bottom: 90 }
    implicitWidth: 300; implicitHeight: 52
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: on || stage.t > 0.001
    Stage { id: stage; view: o; want: o.on; inMs: 440; outMs: 280 }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "blur-capsule-osd"
    mask: Region {}

    Connections { target: Audio; function onVolumeTouched() { o.kind = "vol"; o.on = true; hide.restart() } function onMicTouched() { o.kind = "mic"; o.on = true; hide.restart() } }
    Timer { id: hide; interval: 1500; onTriggered: o.on = false }

    Rectangle {
        id: box
        anchors.fill: parent; radius: 26
        color: o.cap.panelBg; border.width: 1; border.color: "#33ffffff"
        opacity: Math.min(1, stage.t * 1.5)
        scale: 0.88 + 0.12 * stage.t
        transform: Translate { y: 24 * (1 - stage.t) }
        readonly property bool mic: o.kind === "mic"
        Icon { id: oi; x: 18; anchors.verticalCenter: parent.verticalCenter; size: 20; color: o.cap.fg
               name: box.mic ? (Audio.micMuted ? "mic_off" : "mic") : Audio.icon() }
        Rectangle {
            anchors.left: oi.right; anchors.leftMargin: 14; anchors.right: pct.left; anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter; height: 6; radius: 3; color: "#26ffffff"
            Rectangle {
                height: parent.height; radius: 3; color: o.cap.fg
                width: parent.width * (box.mic ? (Audio.micMuted ? 0 : Audio.micVolume) : (Audio.muted ? 0 : Math.min(1, Audio.volume)))
                Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            }
        }
        Text { id: pct; width: 40; anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignRight
               text: box.mic ? (Audio.micMuted ? "off" : Math.round(Audio.micVolume * 100) + "%") : (Audio.muted ? "muted" : Math.round(Audio.volume * 100) + "%")
               color: o.cap.fg; font.family: o.cap.mono; font.pixelSize: 12 }
    }
}
