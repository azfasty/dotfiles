import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services

PanelWindow {
    id: dw
    property var t
    screen: Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "mono-desk"
    mask: Region {}

    readonly property bool live: Hypr.activeWindows === 0 && !Sys.fullscreen
    Component.onCompleted: Sys.users++
    Component.onDestruction: Sys.users--
    SystemClock { id: clock; precision: dw.live ? SystemClock.Seconds : SystemClock.Minutes }
    readonly property string hhmm: Qt.formatDateTime(clock.date, "HHmm")
    readonly property string ss: Qt.formatDateTime(clock.date, "ss")
    readonly property int top: t.barH + 30

    Box {
        t: dw.t; title: "fetch"; autoBoot: true; delay: 150; tag: Sys.user
        x: 30; y: dw.top
        width: 600; height: 262
        Text {
            id: logo
            text: "        /\\\n       /  \\\n      /\\   \\\n     /      \\\n    /   ,,   \\\n   /   |  |  -\\\n  /_-''    ''-_\\"
            color: dw.t.fg; font.family: dw.t.mono; font.pixelSize: 14; lineHeight: 1.15
            y: 18
        }
        Column {
            anchors.left: logo.right; anchors.leftMargin: 26; anchors.right: parent.right
            spacing: 3
            Text { text: Sys.user + "@" + Sys.host; color: dw.t.fg; font.family: dw.t.mono; font.pixelSize: 13; font.bold: true }
            Text { text: "─".repeat(Math.max(8, (Sys.user + "@" + Sys.host).length)); color: dw.t.dim; font.family: dw.t.mono; font.pixelSize: 13 }
            Repeater {
                model: [
                    ["os", Sys.distro + " x86_64"],
                    ["kernel", Sys.kernel],
                    ["wm", "Hyprland"],
                    ["shell", (Quickshell.env("SHELL") || "sh").split("/").pop()],
                    ["pkgs", Sys.packages + " (pacman)"],
                    ["cpu", Sys.cpuModel],
                    ["gpu", Sys.gpuModel],
                    ["mem", Sys.memUsed.toFixed(1) + " / " + Sys.memTotal.toFixed(1) + " GiB"],
                    ["up", Sys.fmtUptime(Sys.uptime)]
                ]
                Row {
                    required property var modelData
                    Text { width: 64; text: parent.modelData[0]; color: dw.t.dim; font.family: dw.t.mono; font.pixelSize: 12 }
                    Text { width: 250; elide: Text.ElideRight; text: parent.modelData[1]; color: dw.t.fg; font.family: dw.t.mono; font.pixelSize: 12 }
                }
            }
            Item { width: 1; height: 6 }
            Row {
                spacing: 0
                Repeater {
                    model: ["#000000", "#262626", "#444444", "#636363", "#828282", "#a3a3a3", "#c4c4c4", "#ffffff"]
                    Rectangle { required property var modelData; width: 26; height: 12; color: modelData; border.width: modelData === "#000000" ? 1 : 0; border.color: dw.t.faint }
                }
            }
        }
    }

    Box {
        id: clk
        t: dw.t; title: "clock"; autoBoot: true; delay: 330; tag: "week " + dw.t.week(clock.date)
        anchors.right: parent.right; anchors.rightMargin: 30
        y: dw.top
        width: 520; height: 262
        Row {
            id: segs
            anchors.horizontalCenter: parent.horizontalCenter
            y: 18
            spacing: 14
            SevenSeg { value: dw.hhmm[0]; th: 13; on: dw.t.fg; off: "#0e0e0e" }
            SevenSeg { value: dw.hhmm[1]; th: 13; on: dw.t.fg; off: "#0e0e0e" }
            SevenSeg { value: ":"; th: 13; on: dw.t.fg; opacity: !dw.live || parseInt(dw.ss) % 2 === 0 ? 1 : 0.15 }
            SevenSeg { value: dw.hhmm[2]; th: 13; on: dw.t.fg; off: "#0e0e0e" }
            SevenSeg { value: dw.hhmm[3]; th: 13; on: dw.t.fg; off: "#0e0e0e" }
            Row {
                anchors.bottom: parent.bottom
                spacing: 5
                visible: dw.live
                SevenSeg { value: dw.ss[0]; th: 4; on: dw.t.dim; off: "#0e0e0e" }
                SevenSeg { value: dw.ss[1]; th: 4; on: dw.t.dim; off: "#0e0e0e" }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: segs.bottom; anchors.topMargin: 22
            text: Qt.locale("en_US").toString(clock.date, "dddd d MMMM yyyy").toLowerCase()
            color: dw.t.dim; font.family: dw.t.mono; font.pixelSize: 15; font.letterSpacing: 2
        }
    }

    Box {
        t: dw.t; title: "rain"; autoBoot: true; delay: 510; tag: dw.live ? "live" : "pause"
        x: 30
        anchors.bottom: parent.bottom; anchors.bottomMargin: 30
        width: 600; height: 300
        pad: 1
        Matrix { anchors.fill: parent; anchors.topMargin: 6; t: dw.t; running: dw.live }
    }

    Box {
        t: dw.t; title: "sys"; autoBoot: true; delay: 690; tag: "cpu " + Math.round(Sys.cpu * 100) + "%"
        anchors.right: parent.right; anchors.rightMargin: 30
        anchors.bottom: parent.bottom; anchors.bottomMargin: 30
        width: 520; height: 300
        Graph {
            id: g
            t: dw.t
            width: parent.width; height: 150
            values: Sys.cpuHist
            slots: 40
        }
        Column {
            anchors.top: g.bottom; anchors.topMargin: 18
            width: parent.width
            spacing: 12
            Repeater {
                model: [
                    ["ram", Sys.memTotal > 0 ? Sys.memUsed / Sys.memTotal : 0, Sys.memUsed.toFixed(1) + "G"],
                    ["disk", Sys.diskTotal > 0 ? Sys.diskUsed / Sys.diskTotal : 0, Math.round(Sys.diskTotal > 0 ? 100 * Sys.diskUsed / Sys.diskTotal : 0) + "%"],
                    ["cpu", Sys.cpu, Math.round(Sys.cpu * 100) + "%"]
                ]
                Row {
                    required property var modelData
                    spacing: 10
                    Text { width: 40; text: parent.modelData[0]; color: dw.t.dim; font.family: dw.t.mono; font.pixelSize: 12 }
                    Meter { t: dw.t; width: 380; height: 10; cells: 38; value: parent.modelData[1]; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: parent.modelData[2]; color: dw.t.fg; font.family: dw.t.mono; font.pixelSize: 12 }
                }
            }
        }
    }
}
