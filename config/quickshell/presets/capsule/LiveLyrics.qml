import QtQuick
import qs.core.services

Item {
    id: ly
    property var cap
    property bool shown: true
    property int size: 20
    property int gap: 16
    property bool flush: false
    property bool solo: false
    property color tint: "white"
    readonly property bool timed: Media.synced && Media.lyricsState === "ok"
    clip: true

    property real clock: 0
    readonly property int line: timed ? Media.lyricIdx(clock) : -1
    FrameAnimation {
        running: ly.shown && ly.timed && Media.player !== null
        property real wait: 0
        onTriggered: { wait += frameTime; if (wait < (ly.solo ? 0.032 : 0.016)) return; wait = 0; ly.clock = Media.player.position }
    }
    readonly property bool intro: timed && line < 0

    Text {
        anchors.centerIn: parent
        visible: Media.lyricsState !== "ok"
        text: Media.lyricsState === "loading" ? "Looking for lyrics…" : Media.lyricsState === "instrumental" ? "♪ Instrumental" : Media.has ? "No lyrics found" : ""
        color: "#99ffffff"; font.family: ly.cap.sans; font.pixelSize: 17
    }

    ListView {
        id: list
        anchors.fill: parent
        visible: Media.lyricsState === "ok"
        model: ly.shown ? Media.lyrics : []
        spacing: ly.gap
        interactive: !Media.synced
        preferredHighlightBegin: ly.solo ? ly.size * 0.4 : height / 2 - ly.size * 1.2
        preferredHighlightEnd: ly.solo ? ly.size * 2 : height / 2 + ly.size * 1.2
        highlightRangeMode: ly.timed ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
        highlightMoveDuration: 560
        cacheBuffer: 200
        function place() {
            if (!ly.timed || count === 0) return
            if (Media.player) ly.clock = Media.player.position
            currentIndex = Math.max(0, Math.min(count - 1, ly.line))
            positionViewAtIndex(currentIndex, ListView.Center)
        }
        onCountChanged: Qt.callLater(place)
        onHeightChanged: if (ly.shown) Qt.callLater(place)
        Connections { target: ly; function onLineChanged() { if (ly.timed) list.currentIndex = Math.max(0, ly.line) } }

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool cur: ly.timed && index === ly.line
            readonly property bool past: ly.timed && index < ly.line
            readonly property int away: Math.abs(index - Math.max(0, ly.line))
            readonly property bool pause: modelData.text === ""
            readonly property var words: pause ? ["●", "●", "●"] : modelData.text.split(/\s+/)
            readonly property int letters: words.reduce((n, w) => n + w.length + 1, 0)
            readonly property real gap: {
                const next = Media.lyrics[index + 1]
                return Math.max(0.3, (next ? next.t : Media.length || modelData.t + 5) - modelData.t)
            }
            readonly property real sung: pause ? gap : Math.min(gap * 0.94, Math.max(1, letters * 0.13))

            width: list.width
            height: flow.high
            opacity: ly.solo ? (cur ? 1 : index === Math.max(0, ly.line + 1) ? 0.6 : 0) : !ly.timed ? 0.85 : cur ? 1 : away === 1 ? 0.6 : away === 2 ? 0.38 : 0.2
            Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }

            Item {
                id: flow
                property real high: ly.size * 1.3
                width: parent.width * 0.86; height: high
                x: ly.flush ? 0 : (parent.width - width) / 2
                transformOrigin: ly.flush ? Item.Left : Item.Center
                scale: row.cur ? 1.14 : 0.94
                Behavior on scale { NumberAnimation { duration: 520; easing.type: Easing.OutBack; easing.overshoot: 1.4 } }

                function arrange() {
                    const space = ly.size * 0.28, all = []
                    for (let i = 0; i < reps.count; i++) if (reps.itemAt(i)) all.push(reps.itemAt(i))
                    let y = 0, from = 0, w = 0
                    const close = to => {
                        let x = ly.flush ? 0 : (width - w) / 2
                        for (let k = from; k < to; k++) { all[k].x = x; all[k].rowY = y; x += all[k].implicitWidth + space }
                        y += ly.size * 1.3; from = to; w = 0
                    }
                    for (let i = 0; i < all.length; i++) {
                        const more = (i > from ? space : 0) + all[i].implicitWidth
                        if (i > from && w + more > width) { close(i); w = all[i].implicitWidth } else w += more
                    }
                    close(all.length)
                    high = Math.max(ly.size * 1.3, y)
                }
                onWidthChanged: arrange()
                Component.onCompleted: arrange()

                Repeater {
                    id: reps
                    model: row.words
                    Text {
                        id: word
                        required property string modelData
                        required property int index
                        property real rowY: 0
                        readonly property int before: { let n = 0; for (let i = 0; i < index; i++) n += row.words[i].length + 1; return n }
                        readonly property real start: row.modelData.t + row.sung * before / row.letters
                        readonly property real lasts: row.sung * (modelData.length + 1) / row.letters
                        readonly property real p: row.cur ? Math.max(0, Math.min(1, (ly.clock + 0.12 - start) / Math.max(0.18, lasts))) : row.past ? 1 : 0
                        readonly property real bump: row.cur ? Math.sin(Math.PI * p) : 0
                        y: rowY - (row.cur ? 2 * p + 3 * bump : 0)
                        scale: 1 + (row.pause ? 0.35 : 0.07) * bump
                        text: modelData; textFormat: Text.PlainText
                        color: ly.tint
                        opacity: row.cur ? (ly.solo ? 0.6 + 0.4 * p : 0.38 + 0.62 * p) : 1
                        style: Text.Raised; styleColor: Qt.rgba(0, 0, 0, 0.35)
                        font.family: ly.cap.sans; font.pixelSize: row.pause ? ly.size * 0.7 : ly.size; font.weight: Font.Bold
                        onImplicitWidthChanged: flow.arrange()
                    }
                }
            }
        }
    }
}
