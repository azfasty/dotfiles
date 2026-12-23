import QtQuick
import qs.core.ui

Rectangle {
    id: t
    property var cap
    property string icon: "wifi"
    property string title: ""
    property string sub: ""
    property bool on: false
    property bool compact: false
    signal clicked()

    radius: 16
    color: ma.containsMouse ? "#22ffffff" : cap.tileBg
    border.width: 1
    border.color: "#14ffffff"
    Behavior on color { ColorAnimation { duration: 180 } }
    scale: ma.pressed ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    Rectangle {
        id: bubble
        width: t.compact ? 34 : 36; height: width; radius: width / 2
        x: t.compact ? (t.width - width) / 2 : 12
        y: t.compact ? 10 : (t.height - height) / 2
        color: t.on ? t.cap.tileOn : "#22ffffff"
        Behavior on color { ColorAnimation { duration: 240 } }
        Icon { anchors.centerIn: parent; name: t.icon; size: 17; color: t.on ? "#111111" : t.cap.fg }
    }
    Column {
        visible: !t.compact
        anchors.left: bubble.right; anchors.leftMargin: 10
        anchors.right: parent.right; anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Text { width: parent.width; text: t.title; elide: Text.ElideRight; color: t.cap.fg; font.family: t.cap.sans; font.pixelSize: 13; font.weight: Font.DemiBold }
        Text { width: parent.width; text: t.sub; visible: t.sub !== ""; elide: Text.ElideRight; color: t.cap.dim; font.family: t.cap.sans; font.pixelSize: 11 }
    }
    Text {
        visible: t.compact
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 8
        width: parent.width - 6; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
        text: t.title; color: t.cap.fg; font.family: t.cap.sans; font.pixelSize: 11
    }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.clicked() }
}
