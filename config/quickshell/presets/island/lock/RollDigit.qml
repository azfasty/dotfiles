import QtQuick

Item {
    id: rd

    property string value: "0"
    property font font
    property color color: "white"

    property string cur: ""
    property string old: ""
    property real p: 1

    onValueChanged: {
        if (cur === "") { cur = value; return }
        if (value === cur) return
        old = cur
        cur = value
        roll.restart()
    }
    Component.onCompleted: cur = value

    TextMetrics { id: tm; font: rd.font; text: "0" }
    width: tm.advanceWidth
    height: tm.height
    clip: true

    NumberAnimation {
        id: roll
        target: rd; property: "p"
        from: 0; to: 1
        duration: 620
        easing.type: Easing.OutCubic
    }

    Text {
        y: -rd.p * rd.height * 0.55
        width: rd.width
        horizontalAlignment: Text.AlignHCenter
        text: rd.old
        font: rd.font
        color: rd.color
        opacity: 1 - rd.p
        visible: rd.p < 1
    }
    Text {
        y: (1 - rd.p) * rd.height * 0.55
        width: rd.width
        horizontalAlignment: Text.AlignHCenter
        text: rd.cur
        font: rd.font
        color: rd.color
        opacity: rd.p
    }
}
