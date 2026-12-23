import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.ui
import qs.core.settings

Scope {
    id: ps
    property var cap
    readonly property var glide: [0.2, 0, 0, 1, 1, 1]

    PanelWindow {
        id: win
        screen: Quickshell.screens[0]
        visible: ps.cap.panel !== "" || shell.t > 0.001
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "blur-capsule-panels"
        WlrLayershell.keyboardFocus: ps.cap.panel !== "" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        mask: Region { item: below }
        Item { id: below; y: ps.cap.barH; width: parent.width; height: parent.height - ps.cap.barH }

        Stage { id: stage; view: win; want: ps.cap.panel !== "" }
        Connections {
            target: ps.cap
            function onPanelChanged() {
                const c = ({ control: control, calendar: calendar, media: media, power: power, settings: setCard })[ps.cap.panel]
                if (!c) return
                shell.cur = c
                keys.forceActiveFocus()
            }
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: ps.cap.panel = ""
            MouseArea { anchors.fill: parent; onClicked: ps.cap.panel = "" }

            Item {
                id: shell
                property Item cur: control
                readonly property bool morph: t > 0.05
                property real gx: cur.x
                property real gy: cur.y
                property real gw: cur.width
                property real gh: cur.height
                Behavior on gx { enabled: shell.morph; NumberAnimation { duration: shell.cur.glideMs; easing.type: Easing.BezierSpline; easing.bezierCurve: ps.glide } }
                Behavior on gy { enabled: shell.morph; NumberAnimation { duration: shell.cur.glideMs; easing.type: Easing.BezierSpline; easing.bezierCurve: ps.glide } }
                Behavior on gw { enabled: shell.morph; NumberAnimation { duration: shell.cur.glideMs; easing.type: Easing.BezierSpline; easing.bezierCurve: ps.glide } }
                Behavior on gh { enabled: shell.morph; NumberAnimation { duration: shell.cur.glideMs; easing.type: Easing.BezierSpline; easing.bezierCurve: ps.glide } }

                readonly property real t: stage.t
                width: gw * (0.9 + 0.1 * t)
                height: gh * (0.5 + 0.5 * t)
                x: gx + (gw - width) * cur.side
                y: gy - 10 * (1 - t)
                opacity: Math.min(1, t * 2.4)

                Rectangle {
                    anchors.fill: parent
                    radius: 20; color: ps.cap.panelBg
                    border.width: 1; border.color: "#26ffffff"
                    MouseArea { anchors.fill: parent }
                }
                Item {
                    anchors.fill: parent
                    clip: true
                    Item {
                        x: -shell.x; y: -shell.y
                        width: keys.width; height: keys.height
                        ControlCenter {
                            id: control
                            cap: ps.cap
                            shown: stage.up && ps.cap.panel === "control"
                            anchors.right: parent.right; anchors.rightMargin: 14
                            y: ps.cap.barH + 4
                        }
                        CalendarPanel {
                            id: calendar
                            cap: ps.cap; side: 0
                            shown: stage.up && ps.cap.panel === "calendar"
                            x: 60; y: ps.cap.barH + 4
                        }
                        MediaPanel {
                            id: media
                            cap: ps.cap; side: 0.5
                            shown: stage.up && ps.cap.panel === "media"
                            anchors.right: parent.right; anchors.rightMargin: 180
                            y: ps.cap.barH + 4
                        }
                        PowerPanel {
                            id: power
                            cap: ps.cap
                            shown: stage.up && ps.cap.panel === "power"
                            anchors.right: parent.right; anchors.rightMargin: 14
                            y: ps.cap.barH + 4
                        }
                        Card {
                            id: setCard
                            cap: ps.cap; side: 0.5
                            shown: stage.up && ps.cap.panel === "settings"
                            pad: 0
                            width: 600; height: 480
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: ps.cap.barH + 60
                            NetSettings {
                                id: net
                                width: 600; height: 480
                                shown: setCard.shown
                                onBack: ps.cap.panel = "control"
                                onCloseIsland: ps.cap.panel = ""
                            }
                            Connections {
                                target: ps.cap
                                function onPanelChanged() { if (ps.cap.panel === "settings") net.setTab(ps.cap.settingsTab) }
                                function onSettingsTabChanged() { if (ps.cap.panel === "settings") net.setTab(ps.cap.settingsTab) }
                            }
                        }
                    }
                }
            }
        }
    }

    property bool leaving: false
    property string leaveId: ""
    Connections { target: ps.cap; function onLeaveRequested(id) { ps.leaveId = id; ps.leaving = true; leaveRun.restart(); leaveReset.restart() } }
    Timer { id: leaveRun; interval: 900; onTriggered: Power.run(ps.leaveId) }
    Timer { id: leaveReset; interval: 7000; onTriggered: ps.leaving = false }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: ps.leaving || veil.opacity > 0.01
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "capsule-leave"
            Rectangle {
                id: veil
                anchors.fill: parent; color: "black"
                opacity: ps.leaving ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: ps.leaving ? 800 : 300; easing.type: Easing.InOutCubic } }
                MouseArea { anchors.fill: parent; enabled: ps.leaving }
            }
        }
    }
}
