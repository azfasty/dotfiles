import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.ui

PanelWindow {
    id: bar
    property var cap

    anchors { top: true; left: true; right: true }
    implicitHeight: cap.barH
    exclusiveZone: cap.barVisible ? cap.barH : 0
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    visible: cap.barVisible || content.opacity > 0.01
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "capsule-bar"

    SystemClock { id: clock; precision: SystemClock.Minutes }
    Component.onCompleted: { Sys.users++; Net.users++ }
    Component.onDestruction: { Sys.users--; Net.users-- }

    ShelfDrop { anchors.fill: parent }

    Item {
        id: content
        anchors.fill: parent
        opacity: cap.barVisible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
        transform: Translate { y: cap.barVisible ? 0 : -12; Behavior on y { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } } }

        Row {
            anchors.left: parent.left; anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Pill {
                cap: bar.cap; round: true
                onClicked: Quickshell.execDetached(["qs", "ipc", "call", "launcher", "toggle"])
                Icon { name: "apps"; size: 15; color: parent.parent.ink }
            }
            Pill {
                cap: bar.cap; round: true
                active: bar.cap.panel === "control"
                onClicked: bar.cap.toggle("control")
                Icon { name: "tune"; size: 15; color: parent.parent.ink }
            }

            Row {
                Item {
                    id: clockSlot

                    readonly property bool needed: !bar.cap.deskOn || Hypr.activeWindows > 0 || bar.cap.panel === "calendar"
                    property real k: needed ? 1 : 0
                    Behavior on k { NumberAnimation { duration: 460; easing.type: Easing.InOutQuad } }
                    width: k * (clockPill.implicitWidth + 8); height: clockPill.height
                    Pill {
                        id: clockPill
                        cap: bar.cap
                        active: bar.cap.panel === "calendar"
                        opacity: Math.max(0, clockSlot.k * 6 - 5)
                        visible: opacity > 0
                        onClicked: bar.cap.toggle("calendar")
                        Text { text: Qt.formatDateTime(clock.date, "HH:mm"); color: clockPill.ink; font.family: bar.cap.mono; font.pixelSize: 12; font.weight: Font.Bold }
                        Rectangle { width: 1; height: 12; color: clockPill.active ? "#55000000" : bar.cap.line; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: Qt.locale("en_US").toString(clock.date, "ddd d MMM"); color: clockPill.ink; font.family: bar.cap.mono; font.pixelSize: 12 }
                    }
                }
                Row {
                    spacing: 8
                    Pill {
                        id: netPill
                        cap: bar.cap
                        onClicked: bar.cap.openSettings(0)
                        Icon { name: Net.type === "wifi" ? "wifi" : Net.type === "ethernet" ? "lan" : "close"; size: 14; color: netPill.ink; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: Net.online ? Net.name : "offline"; color: netPill.ink; font.family: bar.cap.mono; font.pixelSize: 12; elide: Text.ElideRight; width: Math.min(implicitWidth, 130) }
                    }
                    Pill {
                        id: cpuPill
                        cap: bar.cap
                        onClicked: bar.cap.toggle("control")
                        Icon { name: "memory"; size: 14; color: cpuPill.ink; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: Math.round(Sys.cpu * 100) + "%"; color: cpuPill.ink; font.family: bar.cap.mono; font.pixelSize: 12 }
                    }
                }
            }
        }

        Pill {
            id: wsPill
            cap: bar.cap
            anchors.centerIn: parent
            spacing: 2
            onWheel: d => Hypr.step(-d)
            Repeater {
                model: Hypr.shown(5)
                Rectangle {
                    required property var modelData
                    readonly property bool cur: modelData.id === Hypr.active
                    width: cur ? 30 : 22; height: 20; radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    color: cur ? "#e6e6e6" : wsMa.containsMouse ? "#26ffffff" : "transparent"
                    Behavior on width { SpringAnimation { spring: 4; damping: 0.32; epsilon: 0.2 } }
                    Behavior on color { ColorAnimation { duration: 160 } }
                    Text {
                        anchors.centerIn: parent
                        text: parent.modelData.id
                        color: parent.cur ? "#111111" : parent.modelData.windows > 0 ? bar.cap.fg : bar.cap.dim
                        font.family: bar.cap.mono; font.pixelSize: 12; font.weight: parent.cur ? Font.Bold : Font.Normal
                    }
                    MouseArea { id: wsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Hypr.focus(parent.modelData.id) }
                }
            }
        }

        Row {
            anchors.right: parent.right; anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Pill {
                id: shelfPill
                cap: bar.cap
                visible: Shelf.count > 0
                active: Shelf.open
                onClicked: Shelf.toggle()
                Icon { name: "tray"; size: 14; color: shelfPill.ink; anchors.verticalCenter: parent.verticalCenter }
                Text { text: Shelf.count; color: shelfPill.ink; font.family: bar.cap.mono; font.pixelSize: 12 }
            }
            Pill {
                id: mediaPill
                cap: bar.cap
                visible: Media.has
                active: bar.cap.panel === "media"
                onClicked: bar.cap.toggle("media")
                onWheel: d => d > 0 ? Media.prev() : Media.next()
                Icon { name: Media.playing ? "music" : "pause"; size: 13; color: mediaPill.ink; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    text: Media.title + (Media.artist !== "" ? " · " + Media.artist : "")
                    width: Math.min(implicitWidth, 220); elide: Text.ElideRight
                    color: mediaPill.ink; font.family: bar.cap.mono; font.pixelSize: 12
                }
            }
            Pill {
                id: volPill
                cap: bar.cap
                onClicked: bar.cap.toggle("control")
                onWheel: d => Audio.nudge(d * 0.05)
                Icon { name: Audio.icon(); size: 14; color: volPill.ink; anchors.verticalCenter: parent.verticalCenter }
                Text { text: Audio.muted ? "muted" : Math.round(Audio.volume * 100) + "%"; color: volPill.ink; font.family: bar.cap.mono; font.pixelSize: 12 }
            }
            Pill {
                id: memPill
                cap: bar.cap
                onClicked: bar.cap.toggle("control")
                Text { text: "RAM"; color: memPill.ink; font.family: bar.cap.mono; font.pixelSize: 10; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
                Text { text: Sys.memTotal > 0 ? Math.round(Sys.memUsed / Sys.memTotal * 100) + "%" : "…"; color: memPill.ink; font.family: bar.cap.mono; font.pixelSize: 12 }
            }
            Pill {
                id: micPill
                cap: bar.cap; round: true
                visible: Audio.micMuted
                onClicked: Audio.toggleMic()
                Icon { name: "mic_off"; size: 14; color: "#ff6b6b" }
            }
            Pill {
                id: bellPill
                cap: bar.cap; round: true
                active: bar.cap.panel === "calendar"
                onClicked: bar.cap.toggle("calendar")
                Item {
                    width: 15; height: 15
                    Icon { name: Notifs.dnd ? "bell_off" : "bell"; size: 15; color: bellPill.ink }
                    Rectangle {
                        visible: Notifs.unread > 0 && !Notifs.dnd
                        width: 7; height: 7; radius: 4; color: "#ff6b6b"
                        anchors.right: parent.right; anchors.top: parent.top; anchors.margins: -1
                    }
                }
            }
            Pill {
                id: powPill
                cap: bar.cap; round: true
                active: bar.cap.panel === "power"
                onClicked: bar.cap.toggle("power")
                Icon { name: "power"; size: 15; color: powPill.active ? "#111111" : "#ff6b6b"; Behavior on color { ColorAnimation { duration: 140 } } }
            }
        }
    }
}
