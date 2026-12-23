import QtQuick

Rectangle {
    id: c
    property var cap
    property bool shown: false
    default property alias body: inner.data
    property real pad: 16

    color: cap.panelBg
    radius: 20
    border.width: 1
    border.color: "#26ffffff"
    opacity: shown ? 1 : 0
    visible: opacity > 0.01
    scale: shown ? 1 : 0.92
    transformOrigin: Item.Top
    Behavior on opacity { NumberAnimation { duration: c.shown ? 220 : 130; easing.type: c.shown ? Easing.OutCubic : Easing.InCubic } }
    Behavior on scale { NumberAnimation { duration: c.shown ? 420 : 160; easing.type: c.shown ? Easing.OutBack : Easing.InCubic; easing.overshoot: 1.3 } }
    transform: Translate { y: c.shown ? 0 : -16; Behavior on y { NumberAnimation { duration: c.shown ? 460 : 160; easing.type: c.shown ? Easing.OutQuint : Easing.InCubic } } }

    MouseArea { anchors.fill: parent }
    Item { id: inner; anchors.fill: parent; anchors.margins: c.pad }
}
