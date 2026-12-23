import QtQuick
import Quickshell
import qs.core.services
import qs.core.ui

Card {
    id: pp
    width: 250
    height: col.implicitHeight + 2 * pad
    property string armed: ""
    onShownChanged: armed = ""
    Timer { id: disarm; interval: 2500; onTriggered: pp.armed = "" }

    Column {
        id: col
        width: parent.width
        spacing: 4
        Repeater {
            model: Power.actions
            Rectangle {
                id: act
                required property var modelData
                required property int index
                Component.onCompleted: pp.stagger([act], index, 1)
                readonly property bool isArmed: pp.armed === modelData.id
                width: col.width; height: 42; radius: 12
                color: isArmed ? "#ff6b6b" : pa.containsMouse ? "#20ffffff" : "#00ffffff"
                Behavior on color { ColorAnimation { duration: 140 } }
                Row {
                    anchors.left: parent.left; anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    Icon { name: parent.parent.modelData.icon; size: 18; color: parent.parent.isArmed ? "#111111" : pp.cap.fg; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        text: parent.parent.isArmed ? "Confirm: " + parent.parent.modelData.label.toLowerCase() : parent.parent.modelData.label
                        color: parent.parent.isArmed ? "#111111" : pp.cap.fg
                        font.family: pp.cap.sans; font.pixelSize: 14; font.weight: parent.parent.isArmed ? Font.Bold : Font.Normal
                    }
                }
                MouseArea {
                    id: pa
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const a = parent.modelData
                        if (a.fade && pp.armed !== a.id) { pp.armed = a.id; disarm.restart(); return }
                        pp.cap.panel = ""
                        if (a.fade) pp.cap.leave(a.id); else Power.run(a.id)
                    }
                }
            }
        }
    }
}
