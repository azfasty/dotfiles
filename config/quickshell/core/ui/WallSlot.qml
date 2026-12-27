import QtQuick
import QtMultimedia

Item {
    id: slot
    property string path: ""
    readonly property bool ready: view.item !== null && view.item.ready
    readonly property int kind: /\.(mp4|webm|mkv|mov|avi)$/i.test(path) ? 2 : /\.gif$/i.test(path) ? 1 : 0

    Loader {
        id: view
        anchors.fill: parent
        active: slot.path !== ""
        sourceComponent: slot.kind === 2 ? film : slot.kind === 1 ? gif : still
    }
    Component {
        id: still
        Image {
            readonly property bool ready: status === Image.Ready
            source: "file://" + slot.path
            sourceSize: Qt.size(slot.width, slot.height)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
        }
    }
    Component {
        id: gif
        AnimatedImage {
            readonly property bool ready: status === AnimatedImage.Ready
            source: "file://" + slot.path
            fillMode: Image.PreserveAspectCrop
        }
    }
    Component {
        id: film
        Item {
            readonly property bool ready: player.position > 0
            MediaPlayer {
                id: player
                source: "file://" + slot.path
                loops: MediaPlayer.Infinite
                videoOutput: out
                audioOutput: AudioOutput { muted: true }
                Component.onCompleted: play()
            }
            VideoOutput { id: out; anchors.fill: parent; fillMode: VideoOutput.PreserveAspectCrop }
        }
    }
}
