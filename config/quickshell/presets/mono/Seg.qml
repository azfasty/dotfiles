import QtQuick

Rectangle {
    id: s
    property var t
    property string text: ""
    property bool active: false
    property bool danger: false
    property color ink: t.fg
    property int size: 12
    property real padX: 6
    signal clicked()
    signal rightClicked()
    signal wheel(int d)
    readonly property bool lit: active || ma.containsMouse
    implicitWidth: lbl.implicitWidth + 2 * padX
    implicitHeight: lbl.implicitHeight + 4
    color: lit ? (danger ? t.red : t.fg) : "transparent"
    Text {
        id: lbl
        anchors.centerIn: parent
        text: s.text
        color: s.lit ? "#000000" : s.ink
        font.family: s.t.mono; font.pixelSize: s.size
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? s.rightClicked() : s.clicked()
        onWheel: e => s.wheel(e.angleDelta.y > 0 ? 1 : -1)
    }
}
