import QtQuick
import QtMultimedia

Item {
    property url source: "file:///home/TONUSER/Videos/wall.mp4"

    MediaPlayer {
        id: player
        source: parent.source
        loops: MediaPlayer.Infinite
        videoOutput: out
        audioOutput: AudioOutput { muted: true }
        Component.onCompleted: play()
    }
    VideoOutput {
        id: out
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
}
