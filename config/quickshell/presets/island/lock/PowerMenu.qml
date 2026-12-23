import QtQuick

Item {
    id: pm

    property bool open: false
    property Item backdrop: null
    property string fontFamily: "monospace"
    property real s: 1
    property bool live: true

    signal toggled()
    signal closed()
    signal requested(var cmd, bool fade)

    width: 48 * s
    height: width

    readonly property var actions: [
        { icon: "moon",    label: "Sleep",     confirm: false, fade: false, cmd: ["systemctl", "suspend"]  },
        { icon: "restart", label: "Restart", confirm: true,  fade: true,  cmd: ["systemctl", "reboot"]   },
        { icon: "power",   label: "Shut down",   confirm: true,  fade: true,  cmd: ["systemctl", "poweroff"] }
    ]

    GlassPanel {
        id: menu
        anchors.right: parent.right
        anchors.bottom: toggle.top
        anchors.bottomMargin: 12 * pm.s
        width: actionRow.width + 24 * pm.s
        height: actionRow.height + 22 * pm.s
        radius: 26 * pm.s
        backdrop: pm.backdrop
        live: pm.live && pm.open
        blurAmount: 0.8
        tint: "#26ffffff"

        opacity: pm.open ? 1.0 : 0.0
        scale: pm.open ? 1.0 : 0.92
        transformOrigin: Item.BottomRight
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }

        Row {
            id: actionRow
            anchors.centerIn: parent
            spacing: 6 * pm.s

            Repeater {
                model: pm.actions
                delegate: PowerAction {
                    required property var modelData
                    s: pm.s
                    fontFamily: pm.fontFamily
                    shown: pm.open
                    icon: modelData.icon
                    label: modelData.label
                    confirm: modelData.confirm
                    onTriggered: {
                        pm.closed();
                        pm.requested(modelData.cmd, modelData.fade);
                    }
                }
            }
        }
    }

    Item {
        id: toggle
        anchors.fill: parent
        scale: ma.pressed ? 0.9 : (ma.containsMouse ? 1.07 : 1.0)
        Behavior on scale { SpringAnimation { spring: 6; damping: 0.4; epsilon: 0.005 } }

        GlassPanel {
            anchors.fill: parent
            radius: width / 2
            backdrop: pm.backdrop
            live: pm.live
            blurAmount: 0.8
            tint: pm.open ? "#47ffffff" : (ma.containsMouse ? "#33ffffff" : "#24ffffff")
        }

        UiIcon {
            anchors.centerIn: parent
            name: "power"
            size: 22 * pm.s
            color: "white"
            opacity: pm.open ? 1.0 : 0.9
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pm.toggled()
        }
    }
}
