import QtQuick
import QtQuick.Effects
import QtMultimedia
import Quickshell
import Quickshell.Io

Item {
    id: root

    property real blur: 0
    property real brightness: 0
    property string fallback: Quickshell.env("HOME") + "/Pictures/Wallpapers/wall.mp4"

    readonly property string stateFile: Quickshell.env("HOME") + "/.config/quickshell/shared/wallpaper.txt"
    property string path: ""
    readonly property bool isVideo: /\.(mp4|webm|mkv|mov|avi)$/i.test(path)
    readonly property bool isGif: /\.gif$/i.test(path)

    FileView {
        path: root.stateFile
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const p = text().trim()
            root.path = p !== "" ? p : root.fallback
        }
        onLoadFailed: root.path = root.fallback
    }

    Rectangle { anchors.fill: parent; color: "#05070f" }

    Item {
        anchors.fill: parent
        layer.enabled: root.blur > 0
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: root.blur
            blurMax: 64
            brightness: root.brightness
        }

        AnimatedImage {
            anchors.fill: parent
            visible: root.isGif
            source: root.isGif ? "file://" + root.path : ""
            fillMode: Image.PreserveAspectCrop
            playing: visible
        }

        Image {
            anchors.fill: parent
            visible: !root.isVideo && !root.isGif && root.path !== ""
            source: visible ? "file://" + root.path : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Loader {
            anchors.fill: parent
            active: root.isVideo && root.path !== ""
            sourceComponent: Item {
                MediaPlayer {
                    id: player
                    source: "file://" + root.path
                    loops: MediaPlayer.Infinite
                    videoOutput: out
                    audioOutput: AudioOutput { muted: true }
                    onSourceChanged: play()
                    Component.onCompleted: play()
                }
                VideoOutput {
                    id: out
                    anchors.fill: parent
                    fillMode: VideoOutput.PreserveAspectCrop
                }
            }
        }
    }
}
