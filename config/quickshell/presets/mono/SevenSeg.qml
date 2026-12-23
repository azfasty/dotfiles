import QtQuick

Item {
    id: d
    property string value: "0"
    property real th: 8
    property color on: "#e6e6e6"
    property color off: "#1a1a1a"
    implicitWidth: value === ":" ? th * 2 : th * 6
    implicitHeight: th * 11

    readonly property var map: ({ "0": "abcdef", "1": "bc", "2": "abged", "3": "abgcd", "4": "fgbc",
                                 "5": "afgcd", "6": "afgedc", "7": "abc", "8": "abcdefg", "9": "abcdfg", " ": "", "-": "g" })
    readonly property string lit: map[value] !== undefined ? map[value] : ""
    readonly property real half: (height - 3 * th) / 2

    readonly property var segs: [
        ["a", th, 0, width - 2 * th, th],
        ["b", width - th, th, th, half],
        ["c", width - th, 2 * th + half, th, half],
        ["d", th, height - th, width - 2 * th, th],
        ["e", 0, 2 * th + half, th, half],
        ["f", 0, th, th, half],
        ["g", th, th + half, width - 2 * th, th]
    ]
    Repeater {
        model: d.value === ":" ? [] : d.segs
        Rectangle {
            required property var modelData
            x: modelData[1]; y: modelData[2]; width: modelData[3]; height: modelData[4]
            color: d.lit.indexOf(modelData[0]) >= 0 ? d.on : d.off
        }
    }
    Repeater {
        model: d.value === ":" ? [0.3, 0.62] : []
        Rectangle { required property var modelData; x: d.th / 2; y: d.height * modelData; width: d.th; height: d.th; color: d.on }
    }
}
