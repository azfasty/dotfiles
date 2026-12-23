import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.ui
import qs.core.settings

Scope {
    id: ps
    property var cap

    PanelWindow {
        id: win
        screen: Quickshell.screens[0]
        visible: ps.cap.panel !== "" || hold.running
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "blur-capsule-panels"
        WlrLayershell.keyboardFocus: ps.cap.panel !== "" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        mask: Region { item: below }
        Item { id: below; y: ps.cap.barH; width: parent.width; height: parent.height - ps.cap.barH }

        Timer { id: hold; interval: 220 }
        Connections { target: ps.cap; function onPanelChanged() { if (ps.cap.panel === "") hold.restart(); else keys.forceActiveFocus() } }

        Item {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: ps.cap.panel = ""
            MouseArea { anchors.fill: parent; onClicked: ps.cap.panel = "" }

            ControlCenter {
                cap: ps.cap
                shown: ps.cap.panel === "control"
                anchors.right: parent.right; anchors.rightMargin: 14
                y: ps.cap.barH + 4
            }
            CalendarPanel {
                cap: ps.cap
                shown: ps.cap.panel === "calendar"
                x: 60; y: ps.cap.barH + 4
            }
            MediaPanel {
                cap: ps.cap
                shown: ps.cap.panel === "media"
                anchors.right: parent.right; anchors.rightMargin: 180
                y: ps.cap.barH + 4
            }
            PowerPanel {
                cap: ps.cap
                shown: ps.cap.panel === "power"
                anchors.right: parent.right; anchors.rightMargin: 14
                y: ps.cap.barH + 4
            }
            Card {
                id: setCard
                cap: ps.cap
                shown: ps.cap.panel === "settings"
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
