import QtQuick

Item {
    id: s
    property var view
    property bool want: false
    property int inMs: 540
    property int outMs: 270
    property int inEase: Easing.OutQuint
    property int outEase: Easing.InOutCubic
    property bool drawn: false
    readonly property bool up: want && drawn
    property real t: 0

    onUpChanged: { run.stop(); run.to = up ? 1 : 0; run.duration = up ? inMs : outMs; run.easing.type = up ? inEase : outEase; run.start() }
    NumberAnimation { id: run; target: s; property: "t" }

    Connections { target: s.Window.window; enabled: !s.drawn; function onFrameSwapped() { if (s.view.visible) s.drawn = true } }
    Connections { target: s.view; function onVisibleChanged() { if (!s.view.visible) s.drawn = false } }
    Timer { running: s.want && !s.drawn; interval: 150; onTriggered: s.drawn = true }
}
