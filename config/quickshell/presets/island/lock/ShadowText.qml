import QtQuick

Text {
    id: t
    property real shadowOffset: 3
    font.weight: Font.Bold

    Text {
        anchors.fill: parent
        anchors.topMargin: t.shadowOffset
        anchors.bottomMargin: -t.shadowOffset
        font: t.font
        color: "#52000000"
        text: t.text
        z: -1
    }
}
