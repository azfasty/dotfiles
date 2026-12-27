import QtQuick
import qs.core.services

Item {
    id: ly
    property var cap
    property int size: 14
    property int gap: 6
    property bool shown: true
    clip: true
    Text {
        anchors.centerIn: parent
        visible: Media.lyricsState !== "ok"
        text: Media.lyricsState === "loading" ? "Looking for lyrics…" : Media.lyricsState === "instrumental" ? "♪ Instrumental" : Media.has ? "No lyrics found" : ""
        color: "#80ffffff"; font.family: ly.cap.sans; font.pixelSize: ly.size
    }
    ListView {
        id: list
        anchors.fill: parent
        visible: ly.shown && Media.lyricsState === "ok"
        model: visible ? Media.lyrics : []
        spacing: ly.gap
        interactive: !Media.synced
        preferredHighlightBegin: height / 2 - ly.size
        preferredHighlightEnd: height / 2 + ly.size
        highlightRangeMode: Media.synced ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
        highlightMoveDuration: 380
        function place() {
            if (!Media.synced || count === 0) return
            const i = Math.max(0, Math.min(count - 1, Media.lyricIndex))
            currentIndex = i
            positionViewAtIndex(i, ListView.Center)
        }
        onCountChanged: Qt.callLater(place)
        onHeightChanged: if (ly.shown) Qt.callLater(place)
        Connections { target: Media; function onLyricIndexChanged() { list.currentIndex = Math.max(0, Media.lyricIndex) } }
        delegate: Text {
            required property var modelData
            required property int index
            readonly property bool cur: Media.synced && index === Media.lyricIndex
            width: list.width; wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.PlainText
            text: modelData.text === "" ? "♪" : modelData.text
            color: cur ? "#ffffff" : Media.synced && index < Media.lyricIndex ? "#59ffffff" : "#8cffffff"
            font.family: ly.cap.sans; font.pixelSize: cur ? ly.size + 2 : ly.size; font.weight: cur ? Font.Bold : Font.Normal
            Behavior on color { ColorAnimation { duration: 250 } }
        }
    }
}
