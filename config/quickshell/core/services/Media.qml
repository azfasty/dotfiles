pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: m
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, ""))

    property var pinned: null
    readonly property var players: Mpris.players.values
    readonly property var player: {
        const ps = players
        if (pinned) for (const p of ps) if (p === pinned) return pinned
        for (const p of ps) if (p.isPlaying) return p
        return ps.length > 0 ? ps[0] : null
    }
    readonly property bool has: player !== null && (player.trackTitle || "") !== ""
    readonly property bool playing: player !== null && player.isPlaying
    readonly property string title: player ? (player.trackTitle || "") : ""
    readonly property string artist: player ? (player.trackArtist || "") : ""
    readonly property string album: player ? (player.trackAlbum || "") : ""
    readonly property string art: player ? (player.trackArtUrl || "") : ""
    readonly property real length: player ? (player.length || 0) : 0
    readonly property string appName: player ? (player.identity || "") : ""
    property real position: 0

    function toggle() { if (player && player.canTogglePlaying) player.togglePlaying() }
    function next() { if (player && player.canGoNext) player.next() }
    function prev() { if (player && player.canGoPrevious) player.previous() }
    function seek(frac) { if (player && player.canSeek && length > 0) { player.position = frac * length; position = player.position } }
    function cycle() {
        const ps = players; if (ps.length < 2) return
        const i = ps.indexOf(player); pinned = ps[(i + 1) % ps.length]
    }
    function fmt(sec) { const s = Math.max(0, Math.floor(sec || 0)); return Math.floor(s / 60) + ":" + ("0" + (s % 60)).slice(-2) }

    property int watchers: 0
    Timer {
        interval: 500; repeat: true; triggeredOnStart: true
        running: m.watchers > 0 && m.playing
        onTriggered: if (m.player) { m.player.positionChanged(); m.position = m.player.position }
    }
    onPlayerChanged: position = player ? player.position : 0

    property int barUsers: 0
    property var bars: []
    readonly property real bass: bars.length > 21 ? (bars[18] + bars[19] + bars[20] + bars[21]) / 4 : 0
    readonly property bool wantBars: barUsers > 0 && playing
    onWantBarsChanged: { cava.running = wantBars; if (!wantBars) bars = [] }
    Process {
        id: cava
        command: ["cava", "-p", m.dir + "/cava.conf"]
        stdout: SplitParser {
            onRead: data => {
                const out = []
                for (const v of data.split(";")) if (v !== "") out.push(Math.min(1, (parseInt(v) || 0) / 100))
                if (out.length > 0) m.bars = out
            }
        }
    }

    property int lyricsUsers: 0
    readonly property string trackKey: artist + "|" + title
    property var lyrics: []
    property bool synced: false
    property string lyricsState: "idle"
    property string _key: ""
    property string _asked: ""
    property bool _rerun: false
    readonly property int lyricIndex: lyricIdx(position)

    onTrackKeyChanged: { lyrics = []; lyricsState = "idle"; _key = ""; ensureLyrics() }
    onLyricsUsersChanged: ensureLyrics()
    function ensureLyrics() {
        if (lyricsUsers <= 0 || !has || _key === trackKey) return
        _key = trackKey; lyricsState = "loading"; lyrics = []
        if (lyricsProc.running) { _rerun = true; return }
        startLyrics()
    }
    function startLyrics() {
        _rerun = false
        if (!player) return
        _asked = trackKey
        lyricsProc.command = ["bash", dir + "/lyrics.sh", artist, title, album, String(Math.round(length))]
        lyricsProc.running = true
    }
    function parseLrc(lrc) {
        const out = []
        for (const line of lrc.split("\n")) {
            const re = /\[(\d+):(\d+(?:\.\d+)?)\]/g
            let mm, last = 0; const times = []
            while ((mm = re.exec(line)) !== null) { times.push(parseInt(mm[1]) * 60 + parseFloat(mm[2])); last = re.lastIndex }
            const txt = line.slice(last).trim()
            for (const t of times) out.push({ t: t, text: txt })
        }
        out.sort((a, b) => a.t - b.t)
        return out
    }
    function applyLyrics(txt) {
        if (_asked !== trackKey) return
        txt = (txt || "").trim()
        if (txt === "") { lyricsState = "none"; return }
        let data
        try { data = JSON.parse(txt) } catch (e) { lyricsState = "none"; return }
        let item = null
        if (Array.isArray(data)) {
            let best = 1e9
            for (const d of data) {
                if (!(d.syncedLyrics || d.plainLyrics)) continue
                const sc = (d.syncedLyrics ? 0 : 1000) + Math.abs((d.duration || 0) - length)
                if (sc < best) { best = sc; item = d }
            }
        } else item = data
        if (!item) { lyricsState = "none"; return }
        if (item.instrumental) { lyricsState = "instrumental"; return }
        if (item.syncedLyrics) { lyrics = parseLrc(item.syncedLyrics); synced = true; lyricsState = lyrics.length ? "ok" : "none" }
        else if (item.plainLyrics) { lyrics = item.plainLyrics.split("\n").map(l => ({ t: -1, text: l.trim() })); synced = false; lyricsState = "ok" }
        else lyricsState = "none"
    }
    function lyricIdx(pos) {
        const l = lyrics
        if (!synced || l.length === 0) return -1
        const p = pos + 0.25
        let lo = 0, hi = l.length - 1, r = -1
        while (lo <= hi) { const mid = (lo + hi) >> 1; if (l[mid].t <= p) { r = mid; lo = mid + 1 } else hi = mid - 1 }
        return r
    }
    Process {
        id: lyricsProc
        stdout: StdioCollector { onStreamFinished: m.applyLyrics(text) }
        onExited: if (m._rerun) m.startLyrics()
    }
}
