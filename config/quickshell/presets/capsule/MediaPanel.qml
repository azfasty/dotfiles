import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.core.services
import qs.core.ui

Card {
    id: mp
    width: 420
    height: 600

    onShownChanged: {
        Media.watchers += shown ? 1 : -1
        Media.barUsers += shown ? 1 : -1
        Media.lyricsUsers += shown ? 1 : -1
    }

    Item {
        id: head
        width: parent.width; height: 120
        ClippingRectangle {
            id: cover
            width: 120; height: 120; radius: 16; color: "#22ffffff"
            Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(260, 260); fillMode: Image.PreserveAspectCrop; asynchronous: true }
            Icon { anchors.centerIn: parent; visible: Media.art === ""; name: "music"; size: 40; color: "#59ffffff" }
        }
        Column {
            anchors.left: cover.right; anchors.leftMargin: 16; anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text { width: parent.width; text: Media.title || "Nothing playing"; elide: Text.ElideRight; color: mp.cap.fg; font.family: mp.cap.sans; font.pixelSize: 18; font.weight: Font.Bold; maximumLineCount: 2; wrapMode: Text.WordWrap }
            Text { width: parent.width; text: Media.artist; elide: Text.ElideRight; color: "#cfcfcf"; font.family: mp.cap.sans; font.pixelSize: 14 }
            Text { width: parent.width; text: Media.album; elide: Text.ElideRight; color: mp.cap.dim; font.family: mp.cap.sans; font.pixelSize: 12 }
            Rectangle {
                visible: Media.players.length > 1
                width: appT.implicitWidth + 20; height: 22; radius: 11; color: pm.containsMouse ? "#2affffff" : "#16ffffff"
                Text { id: appT; anchors.centerIn: parent; text: Media.appName + "  ⇄"; color: mp.cap.fg; font.family: mp.cap.sans; font.pixelSize: 11 }
                MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Media.cycle() }
            }
        }
    }

    Row {
        id: bars
        anchors.top: head.bottom; anchors.topMargin: 16
        width: parent.width; height: 40
        spacing: 2
        readonly property int n: 40
        Repeater {
            model: bars.n
            Rectangle {
                required property int index
                readonly property real v: Media.bars.length > index ? Media.bars[index] : 0
                width: (bars.width - (bars.n - 1) * 2) / bars.n
                height: Math.max(2, v * bars.height)
                anchors.bottom: parent.bottom
                radius: 1.5
                color: Qt.rgba(1, 1, 1, 0.25 + 0.6 * v)
                Behavior on height { NumberAnimation { duration: 70 } }
            }
        }
    }

    Column {
        id: prog
        anchors.top: bars.bottom; anchors.topMargin: 12
        width: parent.width; spacing: 4
        Slider {
            width: parent.width; thickness: 4
            value: Media.length > 0 ? Media.position / Media.length : 0
            onCommitted: v => Media.seek(v)
        }
        Item {
            width: parent.width; height: 14
            Text { text: Media.fmt(Media.position); color: mp.cap.dim; font.family: mp.cap.mono; font.pixelSize: 11 }
            Text { anchors.right: parent.right; text: Media.fmt(Media.length); color: mp.cap.dim; font.family: mp.cap.mono; font.pixelSize: 11 }
        }
    }

    Row {
        id: ctl
        anchors.top: prog.bottom; anchors.topMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 18
        Repeater {
            model: [{ i: "prev", a: () => Media.prev(), big: false }, { i: Media.playing ? "pause" : "play", a: () => Media.toggle(), big: true }, { i: "next", a: () => Media.next(), big: false }]
            Rectangle {
                required property var modelData
                width: modelData.big ? 54 : 42; height: width; radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                color: modelData.big ? mp.cap.fg : cb.containsMouse ? "#26ffffff" : "transparent"
                scale: cb.pressed ? 0.92 : 1
                Behavior on scale { NumberAnimation { duration: 90 } }
                Icon { anchors.centerIn: parent; name: parent.modelData.i; size: parent.modelData.big ? 28 : 24; color: parent.modelData.big ? "#111111" : mp.cap.fg }
                MouseArea { id: cb; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.modelData.a() }
            }
        }
    }

    Rectangle {
        anchors.top: ctl.bottom; anchors.topMargin: 14
        anchors.bottom: parent.bottom
        width: parent.width; radius: 16; color: mp.cap.tileBg
        clip: true
        Text {
            anchors.centerIn: parent
            visible: Media.lyricsState !== "ok"
            text: Media.lyricsState === "loading" ? "Looking for lyrics…" : Media.lyricsState === "instrumental" ? "♪ Instrumental" : Media.has ? "No lyrics found" : ""
            color: "#59ffffff"; font.family: mp.cap.sans; font.pixelSize: 13
        }
        ListView {
            id: lyr
            anchors.fill: parent; anchors.margins: 14
            visible: Media.lyricsState === "ok"
            model: Media.lyrics
            spacing: 6
            interactive: !Media.synced
            preferredHighlightBegin: height / 2 - 14
            preferredHighlightEnd: height / 2 + 14
            highlightRangeMode: Media.synced ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
            highlightMoveDuration: 380
            currentIndex: Math.max(0, Media.lyricIndex)
            delegate: Text {
                required property var modelData
                required property int index
                readonly property bool cur: Media.synced && index === Media.lyricIndex
                width: lyr.width; wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                text: modelData.text === "" ? "♪" : modelData.text
                color: cur ? "#ffffff" : Media.synced && index < Media.lyricIndex ? "#59ffffff" : "#8cffffff"
                font.family: mp.cap.sans; font.pixelSize: cur ? 16 : 14; font.weight: cur ? Font.Bold : Font.Normal
                Behavior on color { ColorAnimation { duration: 250 } }
            }
        }
    }
}
