import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

Scope {
    id: picker

    property string current: ""
    readonly property string home: Quickshell.env("HOME")
    readonly property string script: home + "/.config/quickshell/preset.sh"

    property bool shown: false
    property bool applying: false
    property var presets: []
    property int sel: 0

    property color accent: "#c4b5fd"
    FileView {
        path: picker.home + "/.cache/rice/palette"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const c = text().trim().split(/\s+/)[0] || ""
            if (/^[0-9a-f]{6}$/i.test(c)) picker.accent = "#" + c
        }
    }

    function open() { listProc.running = true; applying = false; shown = true }
    function close() { shown = false }
    function apply(id) {
        if (applying) return
        if (id === current) { close(); return }
        applying = true
        Quickshell.execDetached(["setsid", "-f", "bash", script, "switch", id])
    }

    Process {
        id: listProc
        command: ["bash", picker.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                text.split("\n").forEach(l => {
                    const p = l.split("\t")
                    if (p.length >= 4 && p[0] !== "") out.push({ id: p[0], name: p[1] || p[0], desc: p[2] || "", active: p[3] === "1" })
                })
                picker.presets = out
                const i = out.findIndex(p => p.active)
                picker.sel = i >= 0 ? i : 0
            }
        }
    }

    IpcHandler {
        target: "presets"
        function open(): void { picker.open() }
        function close(): void { picker.close() }
        function toggle(): void { picker.shown ? picker.close() : picker.open() }
        function apply(id: string): void { picker.apply(id) }
    }

    PanelWindow {
        id: win
        visible: picker.shown || root.opacity > 0.01
        screen: Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "blur-presets"
        WlrLayershell.keyboardFocus: picker.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Item {
            id: root
            anchors.fill: parent
            opacity: picker.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: picker.shown ? 220 : 150; easing.type: Easing.OutCubic } }

            focus: picker.shown
            Keys.onPressed: e => {
                const n = picker.presets.length
                if (e.key === Qt.Key_Escape) picker.close()
                else if (n === 0) return
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab || e.key === Qt.Key_Down) picker.sel = (picker.sel + 1) % n
                else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab || e.key === Qt.Key_Up) picker.sel = (picker.sel - 1 + n) % n
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) picker.apply(picker.presets[picker.sel].id)
                else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9 && e.key - Qt.Key_1 < n) picker.apply(picker.presets[e.key - Qt.Key_1].id)
                else return
                e.accepted = true
            }

            Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.55 }
            MouseArea { anchors.fill: parent; enabled: picker.shown && !picker.applying; onClicked: picker.close() }

            Column {
                anchors.centerIn: parent
                spacing: 30
                scale: picker.shown ? 1 : 0.96
                Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }

                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 6
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: picker.applying ? "Switching preset…" : "Presets"
                        color: "white"; font.family: "Inter"; font.pixelSize: 30; font.weight: Font.DemiBold
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Each preset keeps its wallpaper and settings · the current one is backed up before every switch"
                        color: "#99ffffff"; font.family: "Inter"; font.pixelSize: 14
                    }
                }

                Row {
                    id: cards
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 26
                    opacity: picker.applying ? 0.35 : 1
                    Behavior on opacity { NumberAnimation { duration: 200 } }

                    Repeater {
                        model: picker.presets
                        Item {
                            id: card
                            required property var modelData
                            required property int index
                            readonly property bool cur: index === picker.sel
                            width: Math.min(400, (win.width - 200) / Math.max(1, picker.presets.length) - 26)
                            height: width * 9 / 16 + 96
                            scale: cur ? 1.04 : (ma.containsMouse ? 1.015 : 1)
                            Behavior on scale { SpringAnimation { spring: 4; damping: 0.32; epsilon: 0.003 } }

                            Rectangle {
                                anchors.fill: parent
                                radius: 22
                                color: card.cur ? "#2a2a33" : "#1c1c22"
                                border.width: card.cur ? 2 : 1
                                border.color: card.cur ? picker.accent : "#22ffffff"
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            Item {
                                id: shot
                                x: 12; y: 12
                                width: parent.width - 24
                                height: width * 9 / 16
                                Rectangle { anchors.fill: parent; radius: 14; color: "#101014" }
                                ClippingRectangle {
                                    anchors.fill: parent
                                    radius: 14
                                    color: "transparent"
                                    Image {
                                        id: prev
                                        anchors.fill: parent
                                        source: "file://" + picker.home + "/.config/quickshell/presets/" + card.modelData.id + "/preview.jpg"
                                        sourceSize.width: 800
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        cache: false
                                    }
                                }
                                Text {
                                    anchors.centerIn: parent
                                    visible: prev.status !== Image.Ready
                                    text: card.modelData.name
                                    color: "#55ffffff"; font.family: "Inter"; font.pixelSize: 26; font.weight: Font.Bold
                                }
                                Rectangle {
                                    visible: card.modelData.active
                                    anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 10
                                    width: actTxt.implicitWidth + 18; height: 24; radius: 12
                                    color: picker.accent
                                    Text { id: actTxt; anchors.centerIn: parent; text: "Active"; color: "#141418"; font.family: "Inter"; font.pixelSize: 12; font.weight: Font.Bold }
                                }
                            }

                            Column {
                                anchors.left: parent.left; anchors.right: parent.right
                                anchors.top: shot.bottom
                                anchors.margins: 16
                                anchors.topMargin: 12
                                spacing: 4
                                Row {
                                    spacing: 8
                                    Text {
                                        text: (card.index + 1) + "."
                                        color: picker.accent; font.family: "Inter"; font.pixelSize: 18; font.weight: Font.Bold
                                    }
                                    Text {
                                        text: card.modelData.name
                                        color: "white"; font.family: "Inter"; font.pixelSize: 18; font.weight: Font.DemiBold
                                    }
                                }
                                Text {
                                    width: parent.width
                                    text: card.modelData.desc
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    color: "#a6ffffff"; font.family: "Inter"; font.pixelSize: 13
                                }
                            }

                            MouseArea {
                                id: ma
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                enabled: !picker.applying
                                onEntered: picker.sel = card.index
                                onClicked: picker.apply(card.modelData.id)
                            }
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "← →  choose   ·   Enter  apply   ·   1-9  direct   ·   Esc  close"
                    color: "#73ffffff"; font.family: "Inter"; font.pixelSize: 13
                }
            }
        }
    }
}
