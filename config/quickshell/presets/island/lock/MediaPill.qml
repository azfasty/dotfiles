import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Widgets

Item {
    id: mp

    property real s: 1
    property Item backdrop: null
    property bool live: true
    property color accent: "#c4b5fd"
    property string fontFamily: "Inter"

    readonly property var player: {
        var ps = Mpris.players.values
        for (var i = 0; i < ps.length; i++) if (ps[i].isPlaying) return ps[i]
        for (var j = 0; j < ps.length; j++) if ((ps[j].trackTitle || "") !== "") return ps[j]
        return null
    }
    readonly property bool has: player !== null && (player.trackTitle || "") !== ""

    width: 440 * s
    height: 84 * s
    opacity: has ? 1 : 0
    visible: opacity > 0.01
    Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

    Timer {
        interval: 1000; repeat: true
        running: mp.has && mp.player.isPlaying && mp.visible
        onTriggered: mp.player.positionChanged()
    }

    GlassPanel {
        anchors.fill: parent
        radius: 24 * mp.s
        backdrop: mp.backdrop
        live: mp.live
        blurAmount: 0.85
        tint: "#2a141418"
    }

    ClippingRectangle {
        id: art
        x: 12 * mp.s
        anchors.verticalCenter: parent.verticalCenter
        width: 60 * mp.s; height: width; radius: 14 * mp.s
        color: "#22ffffff"
        Image {
            anchors.fill: parent
            source: mp.has ? (mp.player.trackArtUrl || "") : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: 160; sourceSize.height: 160
            opacity: status === Image.Ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 300 } }
        }
    }

    Column {
        anchors.left: art.right; anchors.leftMargin: 14 * mp.s
        anchors.right: controls.left; anchors.rightMargin: 10 * mp.s
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3 * mp.s
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: mp.has ? mp.player.trackTitle : ""
            color: "white"
            font.family: mp.fontFamily; font.pixelSize: 15 * mp.s; font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: mp.has ? (mp.player.trackArtist || mp.player.identity || "") : ""
            color: "#a6ffffff"
            font.family: mp.fontFamily; font.pixelSize: 12.5 * mp.s
        }
        Rectangle {
            width: parent.width; height: 3 * mp.s; radius: height / 2
            color: "#26ffffff"
            visible: mp.has && mp.player.lengthSupported && mp.player.length > 0
            Rectangle {
                height: parent.height; radius: parent.radius
                width: parent.width * Math.max(0, Math.min(1, mp.has && mp.player.length > 0 ? mp.player.position / mp.player.length : 0))
                color: mp.accent
                Behavior on width { NumberAnimation { duration: 950; easing.type: Easing.Linear } }
            }
        }
    }

    component Ctl: Item {
        id: c
        property string icon: "play"
        property real box: 34
        signal clicked()
        width: box * mp.s; height: width
        Rectangle {
            anchors.fill: parent; radius: width / 2
            color: cMa.pressed ? "#33ffffff" : cMa.containsMouse ? "#1fffffff" : "transparent"
            scale: cMa.pressed ? 0.86 : 1
            Behavior on color { ColorAnimation { duration: 120 } }
            Behavior on scale { SpringAnimation { spring: 6; damping: 0.4; epsilon: 0.005 } }
        }
        UiIcon { anchors.centerIn: parent; name: c.icon; size: c.box * 0.58 * mp.s; color: "white" }
        MouseArea { id: cMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: c.clicked() }
    }

    Row {
        id: controls
        anchors.right: parent.right; anchors.rightMargin: 12 * mp.s
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2 * mp.s
        Ctl { icon: "prev"; onClicked: if (mp.player && mp.player.canGoPrevious) mp.player.previous() }
        Ctl { icon: mp.has && mp.player.isPlaying ? "pause" : "play"; box: 40; onClicked: if (mp.player) mp.player.togglePlaying() }
        Ctl { icon: "next"; onClicked: if (mp.player && mp.player.canGoNext) mp.player.next() }
    }
}
