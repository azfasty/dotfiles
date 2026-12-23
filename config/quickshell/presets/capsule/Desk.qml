import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services

Scope {
    id: desk
    property var cap
    readonly property string mono: cap ? cap.mono : "JetBrainsMono Nerd Font"

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: dw
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "capsule-desk"
            mask: Region {}

            Spectrum {
                s: dw.s
                look: desk.cap ? desk.cap.viz : "off"
                on: Hypr.activeWindows === 0 && !Sys.fullscreen
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: 96 * dw.s
            }

            SystemClock { id: clock; precision: SystemClock.Minutes }
            Component.onCompleted: Sys.users++
            Component.onDestruction: Sys.users--
            readonly property real s: Math.max(0.6, Math.min(width / 1920, height / 1080))
            readonly property string hhmm: Qt.formatDateTime(clock.date, "HHmm")

            Column {
                id: big
                anchors.right: parent.right; anchors.rightMargin: 90 * dw.s
                y: parent.height * 0.17
                spacing: 18 * dw.s
                Row {
                    spacing: 22 * dw.s
                    BlockDigit { value: dw.hhmm[0]; block: 30 * dw.s; gap: 5 * dw.s }
                    BlockDigit { value: dw.hhmm[1]; block: 30 * dw.s; gap: 5 * dw.s }
                    BlockDigit { value: ":"; block: 30 * dw.s; gap: 5 * dw.s; off: "transparent"
                        SequentialAnimation on opacity { loops: Animation.Infinite
                            NumberAnimation { to: 0.25; duration: 1000; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1; duration: 1000; easing.type: Easing.InOutSine } } }
                    BlockDigit { value: dw.hhmm[2]; block: 30 * dw.s; gap: 5 * dw.s }
                    BlockDigit { value: dw.hhmm[3]; block: 30 * dw.s; gap: 5 * dw.s }
                }
            }

            Column {
                anchors.left: parent.left; anchors.leftMargin: 70 * dw.s
                anchors.bottom: parent.bottom; anchors.bottomMargin: 70 * dw.s
                spacing: -14 * dw.s
                Text {
                    text: Qt.locale("en_US").toString(clock.date, "dddd").toLowerCase()
                    color: "#40ffffff"; font.family: "Inter Display"; font.weight: Font.Thin; font.pixelSize: 110 * dw.s
                }
                Text {
                    text: Qt.locale("en_US").toString(clock.date, "d MMMM")
                    color: "white"; font.family: "Inter Display"; font.weight: Font.Black; font.pixelSize: 64 * dw.s
                    style: Text.Raised; styleColor: "#80000000"
                }
                Text {
                    text: Qt.formatDateTime(clock.date, "yyyy")
                    color: "white"; font.family: "Inter Display"; font.weight: Font.Black; font.pixelSize: 64 * dw.s
                    style: Text.Raised; styleColor: "#80000000"
                }
            }

            Row {
                anchors.right: parent.right; anchors.rightMargin: 70 * dw.s
                anchors.bottom: parent.bottom; anchors.bottomMargin: 80 * dw.s
                spacing: 26 * dw.s
                Repeater {
                    model: [
                        { k: "cpu", v: () => Math.round(Sys.cpu * 100) + "%" },
                        { k: "ram", v: () => Sys.memUsed.toFixed(1) + "G" },
                        { k: "disk", v: () => Math.round(Sys.diskTotal > 0 ? Sys.diskUsed / Sys.diskTotal * 100 : 0) + "%" },
                        { k: "up", v: () => Sys.fmtUptime(Sys.uptime) }
                    ]
                    Column {
                        required property var modelData
                        spacing: 2
                        Text { text: parent.modelData.k; color: "#80ffffff"; font.family: desk.mono; font.pixelSize: 11; font.letterSpacing: 2 }
                        Text { text: parent.modelData.v(); color: "white"; font.family: desk.mono; font.pixelSize: 20; font.weight: Font.Bold; style: Text.Raised; styleColor: "#80000000" }
                    }
                }
            }
        }
    }
}
