import QtQuick

Item {
    id: ch

    property var options: []
    property string value: ""
    property int itemWidth: 62
    signal picked(string v)

    readonly property int idx: {
        for (var i = 0; i < options.length; i++)
            if (String(options[i].v) === value) return i
        return -1
    }

    width: options.length * itemWidth + 4
    height: 30
    opacity: enabled ? 1.0 : 0.4
    Behavior on opacity { NumberAnimation { duration: 160 } }

    Rectangle { anchors.fill: parent; radius: 15; color: "#14ffffff" }

    Rectangle {
        y: 2; width: ch.itemWidth; height: 26; radius: 13
        x: 2 + Math.max(0, ch.idx) * ch.itemWidth
        opacity: ch.idx >= 0 ? 1 : 0
        color: "#33ffffff"
        Behavior on x { SpringAnimation { spring: 6; damping: 0.5; epsilon: 0.1 } }
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    Row {
        x: 2
        Repeater {
            model: ch.options
            delegate: Item {
                id: opt
                required property var modelData
                required property int index
                width: ch.itemWidth; height: 30
                Text {
                    anchors.centerIn: parent
                    text: opt.modelData.t
                    color: opt.index === ch.idx ? "white" : optMa.containsMouse ? "#ccffffff" : "#88ffffff"
                    font.pixelSize: 12; font.weight: Font.Medium
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                MouseArea {
                    id: optMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (String(opt.modelData.v) !== ch.value) ch.picked(String(opt.modelData.v))
                }
            }
        }
    }
}
