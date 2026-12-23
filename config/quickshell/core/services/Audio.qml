pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: a
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property real micVolume: source && source.audio ? source.audio.volume : 0
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false
    readonly property string sinkName: sink ? (sink.description || sink.nickname || sink.name || "") : ""

    signal volumeTouched()
    signal micTouched()
    property bool ready: false
    Timer { interval: 1500; running: true; onTriggered: a.ready = true }

    function setVolume(v) { if (sink && sink.audio) { sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(1, v)) } }
    function nudge(d) { setVolume(volume + d) }
    function toggleMute() { if (sink && sink.audio) sink.audio.muted = !sink.audio.muted }
    function setMic(v) { if (source && source.audio) source.audio.volume = Math.max(0, Math.min(1, v)) }
    function toggleMic() { if (source && source.audio) source.audio.muted = !source.audio.muted }

    function icon() { return muted || volume <= 0.001 ? "mute" : volume < 0.34 ? "volume_low" : "volume" }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
    Connections {
        target: a.sink ? a.sink.audio : null
        function onVolumeChanged() { if (a.ready) a.volumeTouched() }
        function onMutedChanged() { if (a.ready) a.volumeTouched() }
    }
    Connections {
        target: a.source ? a.source.audio : null
        function onMutedChanged() { if (a.ready) a.micTouched() }
    }
}
