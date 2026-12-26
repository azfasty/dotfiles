import QtQuick
import QtMultimedia
import Quickshell
import qs.core.services

Item {
    id: root
    property string fallback: ""
    property real dim: 0
    readonly property string path: Walls.current !== "" ? Walls.current : fallback
    readonly property bool isVideo: /\.(mp4|webm|mkv|mov|avi)$/i.test(path)
    readonly property bool isGif: /\.gif$/i.test(path)

    Rectangle { anchors.fill: parent; color: "#000000" }

    property bool flip: false
    property string srcA: ""
    property string srcB: ""
    onPathChanged: {
        if (path === "" || /\.(mp4|webm|mkv|mov|avi|gif)$/i.test(path)) return
        if (flip) srcB = "file://" + path; else srcA = "file://" + path
        flip = !flip
    }
    Component.onCompleted: if (!isVideo && !isGif && path !== "") { srcA = "file://" + path; flip = true }

    Image {
        id: imgA
        anchors.fill: parent
        source: root.srcA
        sourceSize: Qt.size(root.width, root.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        opacity: root.flip && status === Image.Ready && !root.isVideo && !root.isGif ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
    }
    Image {
        id: imgB
        anchors.fill: parent
        source: root.srcB
        sourceSize: Qt.size(root.width, root.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        opacity: !root.flip && status === Image.Ready && !root.isVideo && !root.isGif ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
    }
    AnimatedImage {
        anchors.fill: parent
        visible: root.isGif
        source: root.isGif ? "file://" + root.path : ""
        fillMode: Image.PreserveAspectCrop
        playing: visible
    }
    Loader {
        anchors.fill: parent
        active: root.isVideo
        sourceComponent: Item {
            MediaPlayer {
                source: "file://" + root.path
                loops: MediaPlayer.Infinite
                videoOutput: out
                audioOutput: AudioOutput { muted: true }
                Component.onCompleted: play()
                onSourceChanged: play()
            }
            VideoOutput { id: out; anchors.fill: parent; fillMode: VideoOutput.PreserveAspectCrop }
        }
    }
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: root.dim }
}
