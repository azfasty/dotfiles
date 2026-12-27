import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.ui

PanelWindow {
    id: w
    property var cap
    readonly property bool on: Shelf.open && cap.barVisible
    screen: Quickshell.screens[0]
    anchors { top: true }
    margins { top: cap.barH - 2 }
    implicitWidth: 600; implicitHeight: 220
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: on || stage.t > 0.001
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "blur-capsule-shelf"
    mask: Region { item: box }
    Stage { id: stage; view: w; want: w.on; inMs: 480; outMs: 260 }

    Rectangle {
        id: box
        readonly property real t: stage.t
        width: view.implicitWidth * (0.55 + 0.45 * t)
        height: view.implicitHeight * (0.35 + 0.65 * t)
        anchors.horizontalCenter: parent.horizontalCenter
        y: 4 - 14 * (1 - t)
        radius: 22; color: w.cap.panelBg
        border.width: 1; border.color: Shelf.over > 0 ? "#99ffffff" : "#26ffffff"
        Behavior on border.color { ColorAnimation { duration: 180 } }
        opacity: Math.min(1, t * 2.2)
        clip: true
        ShelfView {
            id: view
            anchors.horizontalCenter: parent.horizontalCenter
            width: implicitWidth; height: implicitHeight
            opacity: Math.max(0, box.t * 2 - 1)
            fg: w.cap.fg; dim: w.cap.dim; sans: w.cap.sans
        }
    }
}
