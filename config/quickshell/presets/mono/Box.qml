import QtQuick

Rectangle {
    id: b
    property var t
    property string title: ""
    property string tag: ""
    property bool hot: false
    property real pad: 12
    default property alias body: inner.data
    signal tagClicked()

    property bool autoBoot: false
    property int delay: 0
    property real typed: title.length
    property real reveal: 1
    readonly property bool booting: bootAnim.running
    function boot() { bootAnim.restart() }
    Component.onCompleted: if (autoBoot) boot()
    SequentialAnimation {
        id: bootAnim
        PropertyAction { target: b; property: "opacity"; value: 0 }
        PropertyAction { target: b; property: "typed"; value: 0 }
        PropertyAction { target: b; property: "reveal"; value: 0 }
        PauseAnimation { duration: b.delay }
        PropertyAction { target: b; property: "opacity"; value: 1 }
        PauseAnimation { duration: 45 }
        PropertyAction { target: b; property: "opacity"; value: 0.3 }
        PauseAnimation { duration: 45 }
        PropertyAction { target: b; property: "opacity"; value: 1 }
        ParallelAnimation {
            NumberAnimation { target: b; property: "typed"; from: 0; to: b.title.length; duration: Math.max(60, b.title.length * 22) }
            NumberAnimation { target: b; property: "reveal"; from: 0; to: 1; duration: 220; easing.type: Easing.Linear }
        }
    }

    color: t.bg
    border.width: 1
    border.color: hot ? t.fg : t.line

    Rectangle {
        x: 10; y: -height / 2
        visible: b.title !== ""
        width: tt.implicitWidth + 10; height: tm0.implicitHeight
        Text { id: tm0; visible: false; text: "X"; font: tt.font }
        color: b.t.bgSolid
        Text { id: tt; anchors.centerIn: parent; text: b.title.slice(0, Math.round(b.typed)) + (b.typed < b.title.length ? "▌" : ""); color: b.t.fg; font.family: b.t.mono; font.pixelSize: 12; font.bold: true }
    }
    Rectangle {
        anchors.right: parent.right; anchors.rightMargin: 10; y: -height / 2
        visible: b.tag !== ""
        width: tg.implicitWidth + 10; height: tg.implicitHeight
        color: b.t.bgSolid
        Text { id: tg; anchors.centerIn: parent; text: b.tag; color: tm.containsMouse ? b.t.fg : b.t.dim; font.family: b.t.mono; font.pixelSize: 11 }
        MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.tagClicked() }
    }
    Item {
        id: clipper
        anchors.fill: parent; anchors.margins: b.pad; anchors.topMargin: b.pad + 4
        clip: b.reveal < 1
        Item {
            width: parent.width
            height: b.reveal >= 1 ? parent.height : Math.ceil(parent.height * b.reveal / 16) * 16
            clip: b.reveal < 1
            Item { id: inner; width: clipper.width; height: clipper.height }
        }
    }
}
